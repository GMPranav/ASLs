/********************************************/
/*************** Well Dweller ***************/
/* Autosplitter created by 7eraser7 and GMP */
/*********** Current version: 1.0 ***********/
/********************************************/

state("WellDweller") {}

startup
{
#region Memory layout
    // The offsets further down come from the GameMaker runtime and rarely change.

    // Addresses relative to the module base. They differ between game versions, so init sets them.
    int GlobalsRva   = 0; // -> global scope
    int RoomRva      = 0; // current room index (int)
    int RoomCountRva = 0;
    int RoomNamesRva = 0; // -> array of room names, indexed by room
    int MapsRva      = 0; // -> array of the game's ds_maps, indexed by handle
    int VarNamesRva  = 0; // { name pointer, id } records
    int NewGameSong  = 0; // sound id that starts playing when something is loaded from menu
    const int VarNamesSize = 0x82000;

    const int MaxNameLength = 256; // the longest name in this build is 209

    // Global variables: global scope -> table -> slots
    const int ScopeTableOffset = 0x8;
    const int TableMaskOffset  = 0x8;  // slot count - 1
    const int TableSlotsOffset = 0x10;
    const int SlotValueOffset  = 0x0;
    const int SlotKeyOffset    = 0xC;  // variable id + 1
    const int SlotSize         = 0x10;

    // Array variable: value -> array -> elements
    const int ArrayDataOffset  = 0x8;
    const int ArrayElementSize = 0x10;

    // Persistent flags: map -> { shelf array, shelf count - 1 }
    // A shelf is a chain of nodes, one node per flag.
    const int MapShelfMaskOffset = 0x8;
    const int ShelfSize          = 0x10;
    const int NodeNextOffset     = 0x8;
    const int NodeHashOffset     = 0x10;
    const int NodePairOffset     = 0x18; // -> { flag name, flag value }
    const int PairValueOffset    = 0x10;
    const int ValueTypeOffset    = 0xC;  // type tag of a game value; 1 = string
#endregion

#region Watched values
    const string CurSong        = "cur_song";
    const string GameTime       = "gametime";
    const string PersistentVars = "persistent_vars";
    const string MenuRoom       = "rm_menu";

    const int RoomKind     = 0;
    const int VariableKind = 1;
    const int SongKind     = 2;
    const int FlagMapKind  = 3;
    const int FlagKind     = 4;
    const int NoElement    = -1;

    List<Tuple<int, string, int>> watched = new List<Tuple<int, string, int>>
    {
        Tuple.Create(RoomKind, "<room>", NoElement),
        Tuple.Create(SongKind, CurSong, NoElement),
        Tuple.Create(VariableKind, GameTime, NoElement),
        Tuple.Create(FlagMapKind, PersistentVars, NoElement) // keep ahead of any flag: flags are found through it
    };
    const int roomIndex     = 0;
    const int songIndex     = 1;
    const int saveTimeIndex = 2; // play time of the loaded save, 0 for a new game
#endregion

#region Settings
    List<string> splitId = new List<string>();
    List<int> splitSource = new List<int>(); // index of the watched value
    List<int> splitTarget = new List<int>();
    List<string> splitRoom = new List<string>();

    // Relative to LiveSplit's directory (not to this repo)
    const string xmlFile = "Components/Well_Dweller_Settings.xml";
    if (!File.Exists(xmlFile))
        throw new FileNotFoundException(xmlFile + " not found in the LiveSplit folder.");

    // Descendants come in document order, so a parent is added before its children.
    foreach (System.Xml.Linq.XElement el in System.Xml.Linq.XDocument.Load(xmlFile).Root.Descendants("Setting"))
    {
        string id = (string)el.Attribute("Id");
        string label = (string)el.Attribute("Label") ?? id;
        string tooltip = (string)el.Attribute("ToolTip");
        bool state = (bool?)el.Attribute("State") ?? false;
        string parentId = (string)el.Parent.Attribute("Id"); // null at the top level

        settings.Add(id, state, label, parentId);
        if (tooltip != null)
            settings.SetToolTip(id, tooltip);

        string variable = (string)el.Attribute("Var");
        string flag = (string)el.Attribute("Flag");
        string room = (string)el.Attribute("Room");
        if ((variable != null ? 1 : 0) + (flag != null ? 1 : 0) + (room != null ? 1 : 0) > 1)
            throw new Exception("Setting '" + id + "' has more than one of Var, Flag and Room.");

        // A category watches nothing and only groups other settings
        Tuple<int, string, int> entry = null;
        if (flag != null)
            entry = Tuple.Create(FlagKind, flag, NoElement);
        else if (room != null)
            entry = watched[roomIndex];
        else if (variable != null)
        {
            int element = (int?)el.Attribute("Index") ?? NoElement;
            // Reuse an existing entry, so that a built-in such as cur_song keeps its kind
            entry = watched.Find(w => (w.Item1 == VariableKind || w.Item1 == SongKind) && w.Item2 == variable && w.Item3 == element)
                ?? Tuple.Create(VariableKind, variable, element);
        }
        if (entry == null) continue;

        if (!watched.Contains(entry))
            watched.Add(entry);
        splitId.Add(id);
        splitSource.Add(watched.IndexOf(entry));
        splitTarget.Add((int?)el.Attribute("Value") ?? 1);
        splitRoom.Add(room);
    }
#endregion

#region Watched value lookups
    int[] watchedKind = watched.ConvertAll(w => w.Item1).ToArray();
    string[] watchedName = watched.ConvertAll(w => w.Item2).ToArray();
    int[] watchedElement = watched.ConvertAll(w => w.Item3).ToArray();

    // The game files each flag under the CRC32 of its name, without the usual final inversion
    uint[] flagHashes = new uint[watched.Count];
    for (int i = 0; i < watched.Count; i++)
    {
        if (watchedKind[i] != FlagKind) continue;

        uint hash = 0xFFFFFFFF;
        foreach (byte b in System.Text.Encoding.UTF8.GetBytes(watchedName[i]))
        {
            hash ^= b;
            for (int bit = 0; bit < 8; bit++)
                hash = (hash & 1) != 0 ? (hash >> 1) ^ 0xEDB88320 : hash >> 1;
        }
        flagHashes[i] = hash;
    }
#endregion

#region State
    double[] currentValues = new double[watched.Count];
    double[] oldValues = new double[watched.Count];
    int[] lastSlot = new int[watched.Count];

    Process proc = null;
    IntPtr moduleBase = IntPtr.Zero;

    int[] watchedId = new int[watched.Count]; // game variable ids, -1 if none
    HashSet<string> completedSplits = new HashSet<string>();

    int menuRoom = -1;
    bool startPending = false; // the start song began in the previous cycle

    IntPtr slots = IntPtr.Zero;
    int slotMask = 0;
    IntPtr flagShelves = IntPtr.Zero;
    int flagShelfMask = 0;
#endregion

#region Memory readers
    // Variables and flags the game has not created yet read as 0

    Func<int, IntPtr> FindGlobal = w =>
    {
        if (watchedId[w] < 0) return IntPtr.Zero;

        // Try the slot used last time (i = -1).
        // Then probe like the game does, up to an empty slot.
        int key = watchedId[w] + 1;
        for (int i = -1; i <= slotMask; i++)
        {
            int index = (i < 0 ? lastSlot[w] : key + i) & slotMask;
            byte[] slot = proc.ReadBytes(slots + index * SlotSize, SlotSize);
            if (slot == null) break;

            int slotKey = BitConverter.ToInt32(slot, SlotKeyOffset);
            if (slotKey == 0 && i >= 0) break;
            if (slotKey != key) continue;

            lastSlot[w] = index;
            return (IntPtr)BitConverter.ToInt64(slot, SlotValueOffset);
        }
        return IntPtr.Zero;
    };

    Func<int, double> ReadGlobal = w =>
    {
        IntPtr address = FindGlobal(w);
        if (address == IntPtr.Zero) return 0;

        switch (watchedKind[w])
        {
            case SongKind: // an asset reference: its low 4 bytes are the sound id
                return proc.ReadValue<int>(address);

            case FlagMapKind:
                int handle = proc.ReadValue<int>(address);
                IntPtr map = proc.ReadPointer(proc.ReadPointer(moduleBase + MapsRva) + handle * 8);
                IntPtr shelfTable = proc.ReadPointer(map);
                flagShelves = proc.ReadPointer(shelfTable);
                flagShelfMask = proc.ReadValue<int>(shelfTable + MapShelfMaskOffset);
                return handle;
        }

        if (watchedElement[w] != NoElement)
        {
            address = proc.ReadPointer(proc.ReadPointer(address) + ArrayDataOffset);
            if (address == IntPtr.Zero) return 0;
            address += watchedElement[w] * ArrayElementSize;
        }
        return proc.ReadValue<double>(address);
    };

    Func<int, double> ReadFlag = w =>
    {
        if (flagShelves == IntPtr.Zero) return 0;

        string name = watchedName[w];
        uint hash = flagHashes[w];
        IntPtr node = proc.ReadPointer(flagShelves + (int)(hash & flagShelfMask) * ShelfSize);

        // The limit guards against a chain that changes while it is read
        for (int i = 0; node != IntPtr.Zero && i < 64; i++, node = proc.ReadPointer(node + NodeNextOffset))
        {
            if ((uint)proc.ReadValue<int>(node + NodeHashOffset) != hash) continue;

            IntPtr pair = proc.ReadPointer(node + NodePairOffset);
            IntPtr nameText = proc.ReadPointer(proc.ReadPointer(pair));
            if (proc.ReadString(nameText, ReadStringType.UTF8, name.Length + 1) != name) continue;

            IntPtr valuePtr = pair + PairValueOffset;
            if ((proc.ReadValue<int>(valuePtr + ValueTypeOffset) & 0xFFFFFF) != 1) return proc.ReadValue<double>(valuePtr);

            // Saves store flags as text, such as "1" or "3.0"
            IntPtr valueText = proc.ReadPointer(proc.ReadPointer(valuePtr));
            double number;
            if (double.TryParse(proc.ReadString(valueText, ReadStringType.UTF8, 32), System.Globalization.NumberStyles.Float,
                    System.Globalization.CultureInfo.InvariantCulture, out number))
                return number;
            return 0;
        }
        return 0;
    };
#endregion

#region Init
    vars.Init = (Action<Process, object>)((newGame, newSettings) =>
    {
        proc = newGame;
        // startup's settings only builds the options; the lambdas need the reader LiveSplit passes to init
        settings = newSettings;
        ProcessModuleWow64Safe module = newGame.MainModuleWow64Safe();
        moduleBase = module.BaseAddress;
        for (int i = 0; i < currentValues.Length; i++)
            currentValues[i] = double.NaN;

        // The exe records when it was built, which identifies the game version
        IntPtr header = moduleBase + proc.ReadValue<int>(moduleBase + 0x3C);
        int buildTime = proc.ReadValue<int>(header + 8);

        string gameVersion;
        switch (buildTime)
        {
            case 1790787518:
                gameVersion = "9.30.2026";
                NewGameSong  = 79;
                GlobalsRva   = 0x42DA630;
                RoomRva      = 0x42E7F78;
                RoomCountRva = 0x4604FE0;
                RoomNamesRva = 0x4604FE8;
                MapsRva      = 0x42E1180;
                VarNamesRva  = 0x4245000;
                break;
            case 1789487567:
                gameVersion = "9.14.2026";
                NewGameSong  = 79;
                GlobalsRva   = 0x42D24D0;
                RoomRva      = 0x42DFE18;
                RoomCountRva = 0x45FCE80;
                RoomNamesRva = 0x45FCE88;
                MapsRva      = 0x42D9020;
                VarNamesRva  = 0x4245000;
                break;
            case 1781652921:
                gameVersion = "DEMO 1.035";
                NewGameSong  = 75;
                GlobalsRva   = 0x2A7EAA8;
                RoomRva      = 0x2D99A38;
                RoomCountRva = 0x2D9D550;
                RoomNamesRva = 0x2D9D558;
                MapsRva      = 0x2A85790;
                VarNamesRva  = 0x2A0A000;
                break;
            default:
                throw new Exception("Unsupported game version, build time " + buildTime);
        }
        print("Detected game version " + gameVersion);

        byte[] records = proc.ReadBytes(moduleBase + VarNamesRva, VarNamesSize);
        if (records == null)
            throw new Exception("Cannot read the variable names yet");

        long start = moduleBase.ToInt64(), end = start + module.ModuleMemorySize;
        Dictionary<string, int> idByName = new Dictionary<string, int>();
        // Step by 8, in case records are not 16-byte aligned. The filter drops bad reads.
        for (int i = 0; i + 16 <= records.Length; i += 8)
        {
            long address = BitConverter.ToInt64(records, i);
            int id = BitConverter.ToInt32(records, i + 8);
            if (address < start || address >= end || id < 100000 || id >= 200000) continue;

            string name = proc.ReadString((IntPtr)address, ReadStringType.ASCII, MaxNameLength);
            // A name that fills the whole buffer is cut off, so leave it out
            if (!string.IsNullOrEmpty(name) && name.Length < MaxNameLength)
                idByName[name] = id;
        }
        if (!idByName.ContainsKey(CurSong) || !idByName.ContainsKey(GameTime))
            throw new Exception("The game has not set its variable ids yet");

        for (int i = 0; i < watchedId.Length; i++)
        {
            bool isVariable = watchedKind[i] != RoomKind && watchedKind[i] != FlagKind;
            int id;
            if (isVariable && idByName.TryGetValue(watchedName[i], out id))
            {
                watchedId[i] = id;
                continue;
            }

            watchedId[i] = -1;
            if (isVariable)
                print("Unknown variable: " + watchedName[i]);
        }

        // Room name conversion to room indices
        string[] rooms = new string[proc.ReadValue<int>(moduleBase + RoomCountRva)];
        IntPtr roomNames = proc.ReadPointer(moduleBase + RoomNamesRva);
        for (int i = 0; i < rooms.Length; i++)
            rooms[i] = proc.ReadString(proc.ReadPointer(roomNames + i * 8), ReadStringType.ASCII, MaxNameLength);

        menuRoom = Array.IndexOf(rooms, MenuRoom);
        if (menuRoom < 0)
            throw new Exception("No room called " + MenuRoom + " in the room list");

        for (int i = 0; i < splitRoom.Count; i++)
        {
            if (splitRoom[i] == null) continue;

            splitTarget[i] = Array.IndexOf(rooms, splitRoom[i]); // -1 never matches
            if (splitTarget[i] < 0)
                print("Unknown room: " + splitRoom[i]);
        }
    });
#endregion

#region Update
    vars.Update = (Func<bool>)(() =>
    {
        // The variable table grows and moves during play, so look it up every time
        IntPtr table = proc.ReadPointer(proc.ReadPointer(moduleBase + GlobalsRva) + ScopeTableOffset);
        if (table == IntPtr.Zero) return false;

        slotMask = proc.ReadValue<int>(table + TableMaskOffset);
        slots = proc.ReadPointer(table + TableSlotsOffset);
        if (slotMask == 0 || slots == IntPtr.Zero) return false;

        double[] swap = oldValues;
        oldValues = currentValues;
        currentValues = swap;
        flagShelves = IntPtr.Zero;

        for (int w = 0; w < currentValues.Length; w++)
        {
            switch (watchedKind[w])
            {
                case RoomKind: currentValues[w] = proc.ReadValue<int>(moduleBase + RoomRva); break;
                case FlagKind: currentValues[w] = ReadFlag(w); break;
                default:       currentValues[w] = ReadGlobal(w); break;
            }
        }
        // Returning false on first read so that start and split are skipped
        return !double.IsNaN(oldValues[roomIndex]);
    });
#endregion

#region Start
    vars.Start = (Func<bool>)(() =>
    {
        // Picking a difficulty changes the song in the menu. So does loading a save, which fills in save time
        // just after the song. So wait one cycle, then check that save time is still 0.
        bool confirm = startPending;
        startPending = oldValues[songIndex] != NewGameSong && currentValues[songIndex] == NewGameSong;

        return confirm
            && currentValues[roomIndex] == menuRoom
            && currentValues[saveTimeIndex] == 0;
    });
#endregion

#region Split
    vars.Split = (Func<bool>)(() =>
    {
        // Don't split on value changes in the main menu
        if (currentValues[roomIndex] == menuRoom) return false;

        bool fireSplit = false;

        for (int s = 0; s < splitId.Count; s++)
        {
            int source = splitSource[s], target = splitTarget[s];
            if (settings[splitId[s]] == false || completedSplits.Contains(splitId[s])) continue;
            if (currentValues[source] != target || oldValues[source] == target) continue;

            completedSplits.Add(splitId[s]);
            fireSplit = true;
            print("SPLIT: " + splitId[s]);
        }

        return fireSplit;
    });
#endregion

#region On Reset
    vars.OnReset = (Action)completedSplits.Clear;
#endregion
}

init
{
    vars.Init(game, settings);
}

update
{
    return vars.Update();
}

start
{
    return vars.Start();
}

split
{
    return vars.Split();
}

onReset
{
    vars.OnReset();
}
