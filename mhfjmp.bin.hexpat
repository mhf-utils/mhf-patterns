#pragma pattern_limit 1000000
#pragma array_limit 20000
#include <std/mem.pat>
#include <std/io.pat>
#include <misc/s32p.pat>

u32 pMenuEntries @ 0x00 [[name("Menu Entries"), comment("gReadMhfJmp (0x101CC740) relocates it; always 24 entries (0x18 hard-coded, no count) (mhfjmp_system.md MhfjmpHeader) (was hd_dll_1cbc3f)")]];
u32 pAreas @ 0x04       [[name("pAreas"), comment("Was hd_dll_1cbc5b")]];
u32 nAreas @ 0x08       [[name("LenArea"), comment("A count, not relocated (was hd_dll_1cbc66)")]];
u32 pStrings @ 0x0C     [[name("PStrings"), comment("Relocated -> string pointer table (mhfjmp_system.md) (was Unk_C)")]];
u32 nStrings @ 0x10     [[name("LenStrings"), comment("Was Unk_10")]];

// the move menu: 24 destinations of 0x38 bytes (ZZ EN), each with up to 4
// town stage ids
struct Menu {
    u32 JumpID;
    u32 StringColor;
    u16 AreaID;
    u16 AreaID2;
    u16 AreaID3;
    u16 AreaID4;
    float PlayerPosX;
    float PlayerPosY;
    float PlayerPosZ;
    u32 PlayerRotation;
    float CameraPosX;
    float CameraPosY;
    float CameraPosZ;
    u32 CameraRotation;
    s32p title       [[encoding("shift-jis")]];
    s32p description [[encoding("shift-jis")]];
};

struct AREAENTRY {
    u16 index;
    u16 flags;
};

struct Area {
    u32 pEntryData;
    u32 lenEntryData [[comment("A count, not relocated")]];
    u32 pStageIds    [[comment("Relocated; u16 stage ids ending at 0 (mhfjmp_system.md)")]];

    AREAENTRY entry[lenEntryData] @ pEntryData;
    u16       stageIds[]          @ pStageIds;
};

struct Strings {
    s32p strings;
};

// Utilisation des structures
Menu menuEntries[0x18]    @ (pMenuEntries) [[name("Menu Entries"), comment("Was hd_dll_1cbc46")]];
Area areas[nAreas]        @ (pAreas)       [[name("Areas")]];
Strings strings[nStrings] @ (pStrings)       [[name("Strings")]];