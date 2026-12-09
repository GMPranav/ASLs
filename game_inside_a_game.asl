state("Game Inside a Game") { }

startup
{
    #region Boilerplate: hooking into the Mono runtime

        #region Mono memory layout
            // Struct offsets of the 32-bit Mono runtime (mono-2.0-bdwgc.dll) used by Unity 2019/2020.
            // The chain is: domain -> assemblies -> image -> classes -> fields and static data.

            // MonoDomain
            const int DomainAssembliesOffset = 0x6C;    // list of loaded assemblies (node: data @ 0, next @ 4)

            // MonoAssembly
            const int AssemblyNameOffset = 0x8;
            const int AssemblyImageOffset = 0x44;

            // MonoImage
            const int ImageClassCacheOffset = 0x354;    // class hash table (size @ 0xC, buckets @ 0x14)

            // MonoClass
            const int ClassNameOffset = 0x2C;
            const int ClassNextCacheOffset = 0xA8;      // next class in the same hash bucket
            const int ClassFieldsOffset = 0x60;         // field array (16 bytes each: name @ 4, offset @ 0xC)
            const int ClassFieldCountOffset = 0xA4;
            const int ClassVTableSizeOffset = 0x38;
            const int ClassRuntimeInfoOffset = 0x84;    // runtime info (vtable pointer @ 4)

            // MonoVTable
            const int VTableFirstMethodOffset = 0x28;   // the static data pointer sits right after the vtable methods

            // Hook implemented by the game-specific section
            Func<IntPtr, bool> ResolveGame = null;   // looks up the classes and fields in the game's assembly image

            // TryHook() must succeed before the game can be read. It is retried on every update until it does.
            bool ready = false;
            DateTime lastHookAttempt = DateTime.MinValue;
        #endregion

        #region Helpers
            Func<IntPtr, IntPtr> ReadPtr = addr =>
            {
                if (addr == IntPtr.Zero || game == null) return IntPtr.Zero;
                try {
                    IntPtr val;
                    return game.ReadPointer(addr, out val) ? val : IntPtr.Zero;
                } catch { return IntPtr.Zero; }
            };

            Func<IntPtr, int> ReadInt = addr =>
            {
                if (addr == IntPtr.Zero || game == null) return 0;
                try {
                    int val;
                    return game.ReadValue<int>(addr, out val) ? val : 0;
                } catch { return 0; }
            };

            Func<IntPtr, bool> ReadBool = addr =>
            {
                if (addr == IntPtr.Zero || game == null) return false;
                try {
                    bool val;
                    return game.ReadValue<bool>(addr, out val) ? val : false;
                } catch { return false; }
            };

            Func<IntPtr, int, string> ReadAscii = (addr, maxLen) =>
            {
                if (addr == IntPtr.Zero || game == null) return null;
                try {
                    byte[] bytes = game.ReadBytes(addr, maxLen);
                    if (bytes == null || bytes.Length == 0) return null;
                    int len = 0;
                    while (len < bytes.Length && bytes[len] != 0) len++;
                    return System.Text.Encoding.ASCII.GetString(bytes, 0, len);
                } catch { return null; }
            };

            // mono_get_root_domain is `mov eax, [domain]; ret`, so the address of the root domain pointer is read out of its code
            Func<ProcessModuleWow64Safe, IntPtr> FindRootDomainPtr = mono =>
            {
                IntPtr b = mono.BaseAddress;
                int peOffset = ReadInt(b + 0x3C);
                int exportRva = ReadInt(b + peOffset + 0x78);
                if (exportRva == 0) return IntPtr.Zero;

                byte[] dir = game.ReadBytes(b + exportRva, 40);
                int funcCount = BitConverter.ToInt32(dir, 20);
                int nameCount = BitConverter.ToInt32(dir, 24);
                if (nameCount <= 0 || nameCount > 5000) return IntPtr.Zero;

                byte[] funcs = game.ReadBytes(b + BitConverter.ToInt32(dir, 28), funcCount * 4);
                byte[] names = game.ReadBytes(b + BitConverter.ToInt32(dir, 32), nameCount * 4);
                byte[] ords = game.ReadBytes(b + BitConverter.ToInt32(dir, 36), nameCount * 2);

                for (int i = 0; i < nameCount; i++) {
                    if (ReadAscii(b + BitConverter.ToInt32(names, i * 4), 32) != "mono_get_root_domain") continue;

                    IntPtr fn = b + BitConverter.ToInt32(funcs, BitConverter.ToUInt16(ords, i * 2) * 4);
                    byte[] code = game.ReadBytes(fn, 6);
                    if (code == null || code[0] != 0xA1) return IntPtr.Zero;
                    return (IntPtr)BitConverter.ToInt32(code, 1);
                }
                return IntPtr.Zero;
            };

            // Finds the image of the game's assembly: root domain -> domain_assemblies list -> assembly named `name` -> image
            Func<IntPtr, string, IntPtr> FindImage = (rootDomainPtr, name) =>
            {
                IntPtr node = ReadPtr(ReadPtr(rootDomainPtr) + DomainAssembliesOffset);
                for (int guard = 0; node != IntPtr.Zero && guard < 512; guard++) {
                    IntPtr asm = ReadPtr(node);
                    if (ReadAscii(ReadPtr(asm + AssemblyNameOffset), 64) == name) {
                        return ReadPtr(asm + AssemblyImageOffset);
                    }
                    node = ReadPtr(node + 4);
                }
                return IntPtr.Zero;
            };

            // Image class cache (hash table of chained classes) -> class with the given name
            Func<IntPtr, string, IntPtr> FindClass = (image, name) =>
            {
                int size = ReadInt(image + ImageClassCacheOffset + 0xC);
                IntPtr table = ReadPtr(image + ImageClassCacheOffset + 0x14);
                if (table == IntPtr.Zero || size <= 0 || size > 100000) return IntPtr.Zero;

                byte[] buckets = game.ReadBytes(table, size * 4);
                for (int i = 0; i < size; i++) {
                    IntPtr cls = (IntPtr)BitConverter.ToInt32(buckets, i * 4);
                    for (int guard = 0; cls != IntPtr.Zero && guard < 1000; guard++) {
                        if (ReadAscii(ReadPtr(cls + ClassNameOffset), 64) == name) return cls;
                        cls = ReadPtr(cls + ClassNextCacheOffset);
                    }
                }
                return IntPtr.Zero;
            };

            // Offset of a field by name, or -1
            Func<IntPtr, string, int> FindField = (cls, name) =>
            {
                IntPtr fields = ReadPtr(cls + ClassFieldsOffset);
                int count = ReadInt(cls + ClassFieldCountOffset);
                if (fields == IntPtr.Zero || count <= 0 || count > 1000) return -1;

                for (int i = 0; i < count; i++) {
                    if (ReadAscii(ReadPtr(fields + i * 16 + 4), 64) == name) return ReadInt(fields + i * 16 + 0xC);
                }
                return -1;
            };

            // Static data block of a class, or IntPtr.Zero while the class has no vtable yet
            Func<IntPtr, IntPtr> FindStatics = cls =>
            {
                IntPtr runtimeInfo = ReadPtr(cls + ClassRuntimeInfoOffset);
                IntPtr vtable = ReadPtr(runtimeInfo + 4);
                int vtableSize = ReadInt(cls + ClassVTableSizeOffset);
                if (vtable == IntPtr.Zero || vtableSize < 0 || vtableSize > 4096) return IntPtr.Zero;
                return ReadPtr(vtable + VTableFirstMethodOffset + vtableSize * 4);
            };
        #endregion

        #region Hooking
            Func<bool> TryHook = () =>
            {
                // looking through the modules is not free, so a failed attempt is only repeated once a second
                if ((DateTime.UtcNow - lastHookAttempt).TotalSeconds < 1.0) return false;
                lastHookAttempt = DateTime.UtcNow;

                game.Refresh();
                ProcessModuleWow64Safe mono = null;
                foreach (ProcessModuleWow64Safe m in game.ModulesWow64Safe()) {
                    if (m.ModuleName.Equals("mono-2.0-bdwgc.dll", StringComparison.OrdinalIgnoreCase)) { mono = m; break; }
                }
                if (mono == null) return false;

                IntPtr rootDomainPtr = FindRootDomainPtr(mono);
                if (rootDomainPtr == IntPtr.Zero) return false;

                IntPtr image = FindImage(rootDomainPtr, "Assembly-CSharp");
                if (image == IntPtr.Zero) return false;

                ready = ResolveGame(image);
                return ready;
            };
        #endregion
    #endregion

    #region Game-specific
        #region State
            // Classes and fields (looked up by name; offsets are read from the game)
            // LevelBuilder: static curLevelNum
            // SensorMonitor: static <Instance>k__BackingField, instance conditionsMet
            IntPtr levelBuilderClass = IntPtr.Zero, sensorMonitorClass = IntPtr.Zero;
            int levelOffset = -1, instanceOffset = -1, conditionsMetOffset = -1;

            // Static data blocks only exist once the game has initialised the class, so they are resolved lazily and then kept
            IntPtr levelBuilderStatics = IntPtr.Zero, sensorMonitorStatics = IntPtr.Zero;

            HashSet<int> CompletedLevels = new HashSet<int>();

            // Current / previous values (Allocating dynamic `current` and `old` objects is slow)
            int level = 0;
            IntPtr instance = IntPtr.Zero, prevInstance = IntPtr.Zero;
            bool conditionsMet = false, prevConditionsMet = false;
        #endregion

        #region Reading the game
            ResolveGame = image =>
            {
                levelBuilderClass = FindClass(image, "LevelBuilder");
                sensorMonitorClass = FindClass(image, "SensorMonitor");
                if (levelBuilderClass == IntPtr.Zero || sensorMonitorClass == IntPtr.Zero) return false;

                levelOffset = FindField(levelBuilderClass, "curLevelNum");
                instanceOffset = FindField(sensorMonitorClass, "<Instance>k__BackingField");
                conditionsMetOffset = FindField(sensorMonitorClass, "conditionsMet");
                levelBuilderStatics = sensorMonitorStatics = IntPtr.Zero;
                return levelOffset >= 0 && instanceOffset >= 0 && conditionsMetOffset >= 0;
            };

            Action ReadValues = () =>
            {
                prevInstance = instance;
                prevConditionsMet = conditionsMet;

                if (levelBuilderStatics == IntPtr.Zero) levelBuilderStatics = FindStatics(levelBuilderClass);
                if (sensorMonitorStatics == IntPtr.Zero) sensorMonitorStatics = FindStatics(sensorMonitorClass);

                level = levelBuilderStatics != IntPtr.Zero ? ReadInt(levelBuilderStatics + levelOffset) : 0;
                instance = sensorMonitorStatics != IntPtr.Zero ? ReadPtr(sensorMonitorStatics + instanceOffset) : IntPtr.Zero;
                conditionsMet = ReadBool(instance + conditionsMetOffset);
            };

            Action ResetValues = () =>
            {
                CompletedLevels.Clear();
                level = 0;
                instance = prevInstance = IntPtr.Zero;
                conditionsMet = prevConditionsMet = false;
            };
        #endregion

        #region Lifecycle
            vars.Init = (Action<object, Process>)((newSettings, newGame) =>
            {
                settings = newSettings;
                game = newGame;
                ready = false;
                lastHookAttempt = DateTime.MinValue;
                ResetValues();
            });

            vars.Exit = (Action)(() => ready = false);

            vars.Update = (Func<bool>)(() =>
            {
                if (game == null) return false;
                try {
                    if (game.HasExited) return false;
                } catch { return false; }

                try {
                    if (!ready && !TryHook()) return false;
                    ReadValues();
                } catch {
                    return false;
                }
                return true;
            });
        #endregion

        #region Run control
            vars.OnReset = (Action)(() => CompletedLevels.Clear());

            // A new SensorMonitor instance means the title screen was left for the game
            vars.Start = (Func<bool>)(() => instance != IntPtr.Zero && instance != prevInstance);

            vars.Split = (Func<bool>)(() => !prevConditionsMet && conditionsMet && CompletedLevels.Add(level));
        #endregion
    #endregion

    GC.Collect();
}

init
{
    vars.Init(settings, game);
}

exit
{
    vars.Exit();
}

update
{
    return vars.Update();
}

onReset
{
    vars.OnReset();
}

start
{
    return vars.Start();
}

split
{
    return vars.Split();
}
