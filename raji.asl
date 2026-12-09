state("Raji-Win64-Shipping") { }

startup
{
    #region Settings
        // Chapter parent categories
        settings.Add("chapter_1", true, "Chapter 1: The Ruins");
        settings.Add("chapter_2", true, "Chapter 2: The Fortress of Jaidhar");
        settings.Add("chapter_3", true, "Chapter 3: Hiranya Nagari");
        settings.Add("chapter_4", true, "Chapter 4: Land of the Mystics");
        settings.Add("chapter_5", true, "Chapter 5: The Dream");
        settings.Add("chapter_6", true, "Chapter 6: The Deserts of Thar");

        // Tuple structure: <string settingKey, bool defaultValue, string displayName, string parentCategory, int levelId, int checkpointId>
        var splitsList = new Tuple<string, bool, string, string, int, int>[] {
            Tuple.Create("ch1_1",  false, "Reach cave entrance",                               "chapter_1", 0,  1),
            Tuple.Create("ch1_2",  false, "Before receiving Trishul from Durga",               "chapter_1", 0,  2),
            Tuple.Create("ch1_3",  false, "Received Trishul from Durga",                       "chapter_1", 0,  3),
            Tuple.Create("ch1_4",  false, "After ledge drop past Trishul shrine",              "chapter_1", 0,  4),
            Tuple.Create("ch1_5",  false, "Column-climbing intro section",                     "chapter_1", 0,  5),
            Tuple.Create("ch1_6",  false, "Cleared column-climbing section",                   "chapter_1", 0,  6),
            Tuple.Create("ch1_7",  false, "Cleared column pit crossing",                       "chapter_1", 0,  7),
            Tuple.Create("ch1_8",  false, "Exit the cave",                                     "chapter_1", 0,  8),
            Tuple.Create("ch1_9",  false, "Before first Ruins fight",                          "chapter_1", 0,  9),
            Tuple.Create("ch1_10", false, "Won 1st fight",                                     "chapter_1", 0, 10),
            Tuple.Create("ch1_11", false, "Won 2nd fight",                                     "chapter_1", 0, 11),
            Tuple.Create("ch1_12", false, "Won 3rd fight",                                     "chapter_1", 0, 12),
            Tuple.Create("ch1_13", false, "Reach the bridge",                                  "chapter_1", 0, 13),
            Tuple.Create("ch1_15", false, "Climbed down from bridge",                          "chapter_1", 0, 15),
            Tuple.Create("ch1_16", false, "Solved 1st mandala puzzle",                         "chapter_1", 0, 16),
            Tuple.Create("ch1_17", false, "Won fight after mandala",                           "chapter_1", 0, 17),
            Tuple.Create("ch1_18", false, "Won fight before Kali shrine",                      "chapter_1", 0, 18),
            Tuple.Create("ch1_19", false, "Won fight at Kali shrine",                          "chapter_1", 0, 19),
            Tuple.Create("ch1_20", false, "Durga story mural - start",                         "chapter_1", 0, 20),
            Tuple.Create("ch1_21", false, "Durga story mural - mid 1",                         "chapter_1", 0, 21),
            Tuple.Create("ch1_22", false, "Durga story mural - mid 2",                         "chapter_1", 0, 22),
            Tuple.Create("ch1_23", false, "Durga story mural - end",                           "chapter_1", 0, 23),
            Tuple.Create("ch1_24", false, "Corrupted/tainted Ruins area",                      "chapter_1", 0, 24),
            Tuple.Create("ch1_25", false, "Before Ruins boss fight",                           "chapter_1", 0, 25),
            Tuple.Create("ch1_26", false, "Ruins boss defeated - level end",                   "chapter_1", 0, 26),
            Tuple.Create("ch2_0",  true,  "Fortress level start",                              "chapter_2", 1,  0),
            Tuple.Create("ch2_1",  false, "Before first traversal gap",                        "chapter_2", 1,  1),
            Tuple.Create("ch2_2",  false, "Passed first hanging curtain",                      "chapter_2", 1,  2),
            Tuple.Create("ch2_3",  false, "Cleared traversal gaps",                            "chapter_2", 1,  3),
            Tuple.Create("ch2_4",  false, "Before second hanging curtain",                     "chapter_2", 1,  4),
            Tuple.Create("ch2_5",  false, "Fortress intro cutscene",                           "chapter_2", 1,  5),
            Tuple.Create("ch2_6",  false, "Fight at Durga temple",                             "chapter_2", 1,  6),
            Tuple.Create("ch2_7",  false, "Fight after Durga temple",                          "chapter_2", 1,  7),
            Tuple.Create("ch2_8",  false, "Fight after stair climb",                           "chapter_2", 1,  8),
            Tuple.Create("ch2_9",  false, "Ledge before bonus orb 1",                          "chapter_2", 1,  9),
            Tuple.Create("ch2_10", false, "Bonus orb 1 collected",                             "chapter_2", 1, 10),
            Tuple.Create("ch2_11", false, "Climbed 4 ledges",                                  "chapter_2", 1, 11),
            Tuple.Create("ch2_12", false, "Fight after 4-ledge climb",                         "chapter_2", 1, 12),
            Tuple.Create("ch2_13", false, "Before fortress shortcut route",                    "chapter_2", 1, 13),
            Tuple.Create("ch2_14", false, "Fight after shortcut spot",                         "chapter_2", 1, 14),
            Tuple.Create("ch2_15", false, "Fight on 4-column platform",                        "chapter_2", 1, 15),
            Tuple.Create("ch2_16", false, "Before wallrun-jump gap",                           "chapter_2", 1, 16),
            Tuple.Create("ch2_17", false, "Cleared wallrun-jump gap",                          "chapter_2", 1, 17),
            Tuple.Create("ch2_18", false, "Before Raji's bow is broken",                       "chapter_2", 1, 18),
            Tuple.Create("ch2_19", false, "Bow broken, escape sequence starts",                "chapter_2", 1, 19),
            Tuple.Create("ch2_20", false, "Escape sequence ends",                              "chapter_2", 1, 20),
            Tuple.Create("ch2_21", false, "Received Sharanga bow from Vishnu",                 "chapter_2", 1, 21),
            Tuple.Create("ch2_22", false, "Bow fight - wave 1",                                "chapter_2", 1, 22),
            Tuple.Create("ch2_23", false, "Bow fight - wave 2",                                "chapter_2", 1, 23),
            Tuple.Create("ch2_24", false, "Fight at Kali shrine",                              "chapter_2", 1, 24),
            Tuple.Create("ch2_25", false, "Fight after Kali shrine",                           "chapter_2", 1, 25),
            Tuple.Create("ch2_26", false, "Fight where shortcut route rejoins",                "chapter_2", 1, 26),
            Tuple.Create("ch2_27", false, "Bonus orb 2 collected",                             "chapter_2", 1, 27),
            Tuple.Create("ch2_28", false, "Fight at bonus orb 2",                              "chapter_2", 1, 28),
            Tuple.Create("ch2_29", false, "Fight after bonus orb 2",                           "chapter_2", 1, 29),
            Tuple.Create("ch2_30", false, "Solved 1st mandala puzzle",                         "chapter_2", 1, 30),
            Tuple.Create("ch2_31", false, "Before fight at the lake",                          "chapter_2", 1, 31),
            Tuple.Create("ch2_32", false, "Fight at the lake",                                 "chapter_2", 1, 32),
            Tuple.Create("ch2_33", false, "Climbed lake tree structure",                       "chapter_2", 1, 33),
            Tuple.Create("ch2_34", false, "Fortress story murals - start",                     "chapter_2", 1, 34),
            Tuple.Create("ch2_35", false, "Fortress story murals - end",                       "chapter_2", 1, 35),
            Tuple.Create("ch2_36", false, "Dropped from big curtain, before fight",            "chapter_2", 1, 36),
            Tuple.Create("ch2_37", false, "Won the big fight",                                 "chapter_2", 1, 37),
            Tuple.Create("ch2_38", false, "Enter stained-glass room",                          "chapter_2", 1, 38),
            Tuple.Create("ch2_39", false, "Bonus orb 3, right scaffolding",                    "chapter_2", 1, 39),
            Tuple.Create("ch2_40", false, "Climbed left scaffolding, stained-glass room",      "chapter_2", 1, 40),
            Tuple.Create("ch2_41", false, "Fight atop stained-glass room",                     "chapter_2", 1, 41),
            Tuple.Create("ch2_42", false, "Before curtain to 2nd mandala",                     "chapter_2", 1, 42),
            Tuple.Create("ch2_43", false, "Fight before 2nd mandala",                          "chapter_2", 1, 43),
            Tuple.Create("ch2_44", false, "Solved 2nd mandala puzzle",                         "chapter_2", 1, 44),
            Tuple.Create("ch2_45", false, "Ascend the big stairs",                             "chapter_2", 1, 45),
            Tuple.Create("ch2_46", false, "Chieftain boss fight starts",                       "chapter_2", 1, 46),
            Tuple.Create("ch2_47", false, "Chieftain killed - level end",                      "chapter_2", 1, 47),
            Tuple.Create("ch3_0",  true,  "Hiranya Nagri level start",                         "chapter_3", 2,  0),
            Tuple.Create("ch3_1",  false, "Intro cutscene almost done",                        "chapter_3", 2,  1),
            Tuple.Create("ch3_2",  false, "Scaffold climb + white peacock cutscene",           "chapter_3", 2,  2),
            Tuple.Create("ch3_3",  false, "Passed the curtains",                               "chapter_3", 2,  3),
            Tuple.Create("ch3_4",  false, "Lotus platforming tutorial done",                   "chapter_3", 2,  4),
            Tuple.Create("ch3_5",  false, "Rode 1st elevator",                                 "chapter_3", 2,  5),
            Tuple.Create("ch3_6",  false, "1st Hiranya Nagri fight",                           "chapter_3", 2,  6),
            Tuple.Create("ch3_7",  false, "Rode 2nd elevator",                                 "chapter_3", 2,  7),
            Tuple.Create("ch3_8",  false, "1st fight vs Jalasura",                             "chapter_3", 2,  8),
            Tuple.Create("ch3_9",  false, "2nd fight vs Jalasura",                             "chapter_3", 2,  9),
            Tuple.Create("ch3_10", false, "Vishnu Temple entrance (path split)",               "chapter_3", 2, 10),
            Tuple.Create("ch3_11", false, "Left path: elevator down",                          "chapter_3", 2, 11),
            Tuple.Create("ch3_12", false, "Left path: lotus platforming done",                 "chapter_3", 2, 12),
            Tuple.Create("ch3_13", false, "Left path: mandala solved",                         "chapter_3", 2, 13),
            Tuple.Create("ch3_14", false, "Left path: fight after mandala",                    "chapter_3", 2, 14),
            Tuple.Create("ch3_15", false, "Left path: bonus orb on scaffolding",               "chapter_3", 2, 15),
            Tuple.Create("ch3_16", false, "Left path: scaffolding cleared",                    "chapter_3", 2, 16),
            Tuple.Create("ch3_17", false, "Left path: fight after scaffolding",                "chapter_3", 2, 17),
            Tuple.Create("ch3_18", false, "Left path: fight vs 3 Jalasura",                    "chapter_3", 2, 18),
            Tuple.Create("ch3_19", false, "Left path: green fields start",                     "chapter_3", 2, 19),
            Tuple.Create("ch3_20", false, "Left path: fight in green fields",                  "chapter_3", 2, 20),
            Tuple.Create("ch3_21", false, "Left path: fight, green fields upper",              "chapter_3", 2, 21),
            Tuple.Create("ch3_22", false, "Left path: before Garuda mural",                    "chapter_3", 2, 22),
            Tuple.Create("ch3_23", false, "Left path: after Garuda mural",                     "chapter_3", 2, 23),
            Tuple.Create("ch3_24", false, "Left path: fight before cog-puzzle elevator",       "chapter_3", 2, 24),
            Tuple.Create("ch3_25", false, "Left path: cog puzzle solved",                      "chapter_3", 2, 25),
            Tuple.Create("ch3_26", false, "Left path: elevator after puzzle",                  "chapter_3", 2, 26),
            Tuple.Create("ch3_27", false, "Left path: back to temple level",                   "chapter_3", 2, 27),
            Tuple.Create("ch3_28", false, "Right path: elevator down",                         "chapter_3", 2, 28),
            Tuple.Create("ch3_29", false, "Right path: before corrupted tree",                 "chapter_3", 2, 29),
            Tuple.Create("ch3_30", false, "Right path: tree healed",                           "chapter_3", 2, 30),
            Tuple.Create("ch3_31", false, "Right path: after 2-Jalasura fight (out of order)", "chapter_3", 2, 31),
            Tuple.Create("ch3_32", false, "Right path: fight vs 2 Jalasura",                   "chapter_3", 2, 32),
            Tuple.Create("ch3_33", false, "Right path: fight vs 4 Jalasura",                   "chapter_3", 2, 33),
            Tuple.Create("ch3_34", false, "Right path: before Kali shrine fight",              "chapter_3", 2, 34),
            Tuple.Create("ch3_35", false, "Right path: Kali shrine fight",                     "chapter_3", 2, 35),
            Tuple.Create("ch3_36", false, "Right path: bonus orb collected",                   "chapter_3", 2, 36),
            Tuple.Create("ch3_37", false, "Right path: before cog-puzzle elevator",            "chapter_3", 2, 37),
            Tuple.Create("ch3_38", false, "Right path: reached cog puzzle",                    "chapter_3", 2, 38),
            Tuple.Create("ch3_39", false, "Right path: back to temple level",                  "chapter_3", 2, 39),
            Tuple.Create("ch3_40", true,  "Received Nandaka sword + Srivasta shield",          "chapter_3", 2, 40),
            Tuple.Create("ch3_41", false, "1st fight with sword/shield",                       "chapter_3", 2, 41),
            Tuple.Create("ch3_42", false, "Jalasura fight with sword/shield",                  "chapter_3", 2, 42),
            Tuple.Create("ch3_43", false, "Elevator exit, post-temple",                        "chapter_3", 2, 43),
            Tuple.Create("ch3_44", false, "Solved 2nd mandala puzzle",                         "chapter_3", 2, 44),
            Tuple.Create("ch3_45", false, "Scaffolding after 2nd mandala",                     "chapter_3", 2, 45),
            Tuple.Create("ch3_46", false, "Before Kali shrine fight",                          "chapter_3", 2, 46),
            Tuple.Create("ch3_47", false, "Fight vs 4 Jalasura at Kali shrine",                "chapter_3", 2, 47),
            Tuple.Create("ch3_48", false, "Fight after Kali shrine",                           "chapter_3", 2, 48),
            Tuple.Create("ch3_49", false, "Vision of Golu cutscene",                           "chapter_3", 2, 49),
            Tuple.Create("ch3_50", false, "Bonus orb 4 collected",                             "chapter_3", 2, 50),
            Tuple.Create("ch3_51", false, "Lotus/scaffold platforming done",                   "chapter_3", 2, 51),
            Tuple.Create("ch3_52", false, "Crossed gap via lotus platforms",                   "chapter_3", 2, 52),
            Tuple.Create("ch3_53", false, "Bonus orb 5 collected",                             "chapter_3", 2, 53),
            Tuple.Create("ch3_54", false, "Lotus platforming done",                            "chapter_3", 2, 54),
            Tuple.Create("ch3_55", false, "More lotus platforming done",                       "chapter_3", 2, 55),
            Tuple.Create("ch3_56", false, "Fight vs 4 Jalasura",                               "chapter_3", 2, 56),
            Tuple.Create("ch3_57", false, "More lotus platforming done",                       "chapter_3", 2, 57),
            Tuple.Create("ch3_58", false, "Fight vs 3 Jalasura",                               "chapter_3", 2, 58),
            Tuple.Create("ch3_59", false, "Fight before Vishnu statue elevator",               "chapter_3", 2, 59),
            Tuple.Create("ch3_60", false, "Before Vishnu statue elevator",                     "chapter_3", 2, 60),
            Tuple.Create("ch3_61", false, "Before shrine fight at Vishnu statue",              "chapter_3", 2, 61),
            Tuple.Create("ch3_62", false, "Shrine fight at Vishnu statue",                     "chapter_3", 2, 62),
            Tuple.Create("ch3_63", false, "Midway up Vishnu statue",                           "chapter_3", 2, 63),
            Tuple.Create("ch3_64", false, "Before final elevator to boss arena",               "chapter_3", 2, 64),
            Tuple.Create("ch3_65", false, "Rangda boss fight starts",                          "chapter_3", 2, 65),
            Tuple.Create("ch3_66", false, "Rangda killed - level end",                         "chapter_3", 2, 66),
            Tuple.Create("ch4_0",  true,  "Mystic Lands level start",                          "chapter_4", 3,  0),
            Tuple.Create("ch4_1",  false, "1st wallrun section done",                          "chapter_4", 3,  1),
            Tuple.Create("ch4_2",  false, "1st fight vs Ninjasura",                            "chapter_4", 3,  2),
            Tuple.Create("ch4_3",  false, "Climbed tree-trunk column",                         "chapter_4", 3,  3),
            Tuple.Create("ch4_4",  false, "More column platforming done",                      "chapter_4", 3,  4),
            Tuple.Create("ch4_5",  false, "2nd fight vs Ninjasura",                            "chapter_4", 3,  5),
            Tuple.Create("ch4_6",  false, "Platforming section done",                          "chapter_4", 3,  6),
            Tuple.Create("ch4_7",  false, "3rd fight vs Ninjasura",                            "chapter_4", 3,  7),
            Tuple.Create("ch4_8",  false, "Bonus orb 1 collected",                             "chapter_4", 3,  8),
            Tuple.Create("ch4_9",  false, "Before 1st Battle Totem fight",                     "chapter_4", 3,  9),
            Tuple.Create("ch4_10", false, "1st Battle Totem fight",                            "chapter_4", 3, 10),
            Tuple.Create("ch4_11", false, "Fight right after Totem fight",                     "chapter_4", 3, 11),
            Tuple.Create("ch4_12", false, "Before Kali shrine fight",                          "chapter_4", 3, 12),
            Tuple.Create("ch4_13", false, "Fight at Kali shrine",                              "chapter_4", 3, 13),
            Tuple.Create("ch4_14", false, "Fight after Kali shrine",                           "chapter_4", 3, 14),
            Tuple.Create("ch4_15", false, "Before mandala puzzle",                             "chapter_4", 3, 15),
            Tuple.Create("ch4_16", false, "Big column descent + waterfall orb (respawn pt)",   "chapter_4", 3, 16),
            Tuple.Create("ch4_17", false, "Fight, multi-Totem arena",                          "chapter_4", 3, 17),
            Tuple.Create("ch4_18", true,  "Reach Shiva's shrine",                              "chapter_4", 3, 18),
            Tuple.Create("ch4_19", false, "Fight at Shiva's shrine",                           "chapter_4", 3, 19),
            Tuple.Create("ch4_20", false, "Waterfall past Shiva's shrine",                     "chapter_4", 3, 20),
            Tuple.Create("ch4_21", false, "Before fight past waterfall",                       "chapter_4", 3, 21),
            Tuple.Create("ch4_22", false, "Fight past waterfall",                              "chapter_4", 3, 22),
            Tuple.Create("ch4_23", false, "Tree slide-down done",                              "chapter_4", 3, 23),
            Tuple.Create("ch4_24", false, "Solved 2nd mandala puzzle",                         "chapter_4", 3, 24),
            Tuple.Create("ch4_25", false, "Mystic story murals - end",                         "chapter_4", 3, 25),
            Tuple.Create("ch4_26", false, "Fight after Mystic murals",                         "chapter_4", 3, 26),
            Tuple.Create("ch4_27", false, "Won fight after murals",                            "chapter_4", 3, 27),
            Tuple.Create("ch4_28", false, "Bonus orb 5 collected",                             "chapter_4", 3, 28),
            Tuple.Create("ch4_29", false, "Mystics' village - start",                          "chapter_4", 3, 29),
            Tuple.Create("ch4_30", false, "1st fight at Mystics' village",                     "chapter_4", 3, 30),
            Tuple.Create("ch4_31", false, "2nd fight at Mystics' village",                     "chapter_4", 3, 31),
            Tuple.Create("ch4_32", false, "Tragic Mystics cutscene starts",                    "chapter_4", 3, 32),
            Tuple.Create("ch4_33", false, "Corrupted tree healed",                             "chapter_4", 3, 33),
            Tuple.Create("ch4_34", false, "Before fight preceding Naga",                       "chapter_4", 3, 34),
            Tuple.Create("ch4_35", false, "Fight right before Naga",                           "chapter_4", 3, 35),
            Tuple.Create("ch4_36", false, "Naga boss fight - phase 1",                         "chapter_4", 3, 36),
            Tuple.Create("ch4_37", false, "Naga boss fight - phase 2",                         "chapter_4", 3, 37),
            Tuple.Create("ch4_38", false, "Naga boss fight - phase 3",                         "chapter_4", 3, 38),
            Tuple.Create("ch4_39", false, "Naga calmed - level end",                           "chapter_4", 3, 39),
            Tuple.Create("ch5_0",  true,  "Dream sequence start",                              "chapter_5", 9,  0),
            Tuple.Create("ch5_1",  false, "Walking section done",                              "chapter_5", 9,  1),
            Tuple.Create("ch5_2",  false, "Broken-stairs platforming done",                    "chapter_5", 9,  2),
            Tuple.Create("ch5_3",  false, "More platforming done",                             "chapter_5", 9,  3),
            Tuple.Create("ch5_4",  false, "Moving-platform section starts",                    "chapter_5", 9,  4),
            Tuple.Create("ch6_0",  true,  "Thar Desert level start",                           "chapter_6", 4,  0),
            Tuple.Create("ch6_1",  false, "Walking section done",                              "chapter_6", 4,  1),
            Tuple.Create("ch6_2",  false, "Before mandala shrine",                             "chapter_6", 4,  2),
            Tuple.Create("ch6_3",  false, "Mandala shrine solved",                             "chapter_6", 4,  3),
            Tuple.Create("ch6_4",  false, "Descent through terrain done",                      "chapter_6", 4,  4),
            Tuple.Create("ch6_5",  false, "Enter the stairwell",                               "chapter_6", 4,  5),
            Tuple.Create("ch6_6",  false, "Exit the stairwell",                                "chapter_6", 4,  6),
            Tuple.Create("ch6_7",  false, "Before pre-boss fight 1",                           "chapter_6", 4,  7),
            Tuple.Create("ch6_8",  false, "Won pre-boss fight 1",                              "chapter_6", 4,  8),
            Tuple.Create("ch6_9",  false, "Won pre-boss fight 2",                              "chapter_6", 4,  9),
            Tuple.Create("ch6_10", false, "Won pre-boss fight 3",                              "chapter_6", 4, 10),
            Tuple.Create("ch6_11", false, "Entered final portal",                              "chapter_6", 4, 11),
            Tuple.Create("ch6_12", false, "Mahabalasura boss fight starts",                    "chapter_6", 4, 12),
            Tuple.Create("ch6_13", true,  "Mahabalasura defeated - game end",                  "chapter_6", 4, 13),
        };
    #endregion

    #region Memory layout
        // module base + this -> game instance pointer
        const int GameStateRva = 0x4361CA0;

        // instance -> state object
        const int GameStateOffset = 0x180;

        // state object: current level (byte)
        const int LevelOffset = 0x328;

        // state object: current checkpoint (int)
        const int CheckpointOffset = 0x32C;

        const int MainMenuLevel = 6;
    #endregion

    #region State
        // Fast lookup for the splits: key is "level_checkpoint", value is the setting key
        Dictionary<string, string> splitsLookup = new Dictionary<string, string>();
        foreach (var split in splitsList) {
            settings.Add(split.Item1, split.Item2, split.Item3, split.Item4);
            splitsLookup[split.Item5 + "_" + split.Item6] = split.Item1;
        }
        splitsList = null;

        HashSet<string> CompletedSplits = new HashSet<string>();
        IntPtr moduleBase = IntPtr.Zero;

        // Current / previous values (Allocating dynamic `current` and `old` objects is slow)
        int level = 0, prevLevel = 0;
        int checkpoint = 0, prevCheckpoint = 0;

        if (timer.CurrentTimingMethod != TimingMethod.RealTime) {
            DialogResult mbox = MessageBox.Show(timer.Form,
                "This game uses only real time as the timing method.\nWould you like to switch to Real Time?",
                "LiveSplit | Raji: An Ancient Epic",
                MessageBoxButtons.YesNo);

            if (mbox == DialogResult.Yes) {
                timer.CurrentTimingMethod = TimingMethod.RealTime;
            }
        }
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

        Func<IntPtr, byte> ReadByte = addr =>
        {
            if (addr == IntPtr.Zero || game == null) return 0;
            try {
                byte val;
                return game.ReadValue<byte>(addr, out val) ? val : (byte)0;
            } catch { return 0; }
        };

        // `settings` is dynamic, and the first call at each call site is slow because the runtime has to bind it.
        // Every use goes through this helper, and WarmUp runs it once on init so that no binding happens during a run.
        Func<string, bool> GetSetting = key => settings[key];

        Action WarmUp = () =>
        {
            try {
                GetSetting("ch1_1");
            } catch { }
        };
    #endregion

    #region Hooking and updating
        Action Init = () =>
        {
            moduleBase = IntPtr.Zero;
            level = prevLevel = 0;
            checkpoint = prevCheckpoint = 0;
            CompletedSplits.Clear();
            WarmUp();
        };
        vars.Init = Init;

        vars.Exit = (Action)(() => moduleBase = IntPtr.Zero);

        Func<bool> Update = () =>
        {
            if (game == null) return false;
            try {
                if (game.HasExited) return false;
            } catch { return false; }

            prevLevel = level;
            prevCheckpoint = checkpoint;

            try {
                if (moduleBase == IntPtr.Zero) {
                    moduleBase = game.MainModuleWow64Safe().BaseAddress;
                    if (moduleBase == IntPtr.Zero) return false;
                }

                IntPtr state = ReadPtr(ReadPtr(moduleBase + GameStateRva) + GameStateOffset);
                level = ReadByte(state + LevelOffset);
                checkpoint = ReadInt(state + CheckpointOffset);
            } catch {
                return false;
            }
            return true;
        };
        vars.Update = Update;

        vars.OnReset = (Action)(() => CompletedSplits.Clear());
    #endregion

    #region Run control
        vars.Start = (Func<bool>)(() => prevLevel != 0 && level == 0 && checkpoint == 0);

        vars.Reset = (Func<bool>)(() => prevLevel != MainMenuLevel && level == MainMenuLevel);

        vars.Split = (Func<bool>)(() =>
        {
            // splits are only possible when the level or checkpoint changed
            if (level == prevLevel && checkpoint == prevCheckpoint) return false;

            string settingKey;
            return splitsLookup.TryGetValue(level + "_" + checkpoint, out settingKey)
                && GetSetting(settingKey)
                && CompletedSplits.Add(settingKey);
        });
    #endregion

    GC.Collect();
}

init
{
    vars.Init();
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

reset
{
    return vars.Reset();
}

split
{
    return vars.Split();
}
