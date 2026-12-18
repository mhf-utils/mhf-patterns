// was ui_tables.hexpat
#pragma once

#include <mhfpac/utils/index.pat>

// Switch on StagePoint +0x01 in render_facility_interaction_icon (0x1069F600) (interaction_points.md 4.6)
enum FacilityLabelCondition : u8 {
    Always = 0,
    NotWorldType4AndNotGameMode02 = 1, // world_type_is_4_check() == 0 and is_game_mode_02() == 0
    WorldType4 = 2, // world_type_is_4_check()
    DivaEventHallWhenClanValueBelow4 = 3, // always when the clan value g_clanId+0x24E >= 4, else only in GuildHallDivaEvent
    FarmDuckBoardEnabled = 4, // enable_farm_duck_board()
    GameMode02 = 5, // is_game_mode_02()
    ClanHallFacilityLevel15 = 6, // ryoudan_hall_facility_level15_check()
    ClanHallFacilityLevel16AndUsable = 7, // ryoudan_hall_facility_level16_check() and lb_facility_interact_enabled_ck()
    ClanHallFacilityLevel16 = 8, // ryoudan_hall_facility_level16_check()
    ClanHallFacilityLevel15CookingIcon = 9, // ryoudan_hall_facility_level15_check(); a joinable clan cooking session changes the icon
    NotGameConfig181CIs8 = 10, // hidden when [gGameConfigPtrInOriginDll+0x181C] == 8
    NotNewbieWorld = 11 // world_type_is_newbie_check() == 0
};

struct StagePoint {
    u8 npcMenuIndex [[comment("1-7: index into npc_menu_lookup_table (get_special_npc_menu_id 0x10661E20) when the stage allows NPC menus; 0 or 8+ give 0xFF. The resulting menu id goes to display_npc_interaction_icon (was kind)")]];
    FacilityLabelCondition displayCondition [[comment("When the label is shown (interaction_points.md 4.6)")]];
    s16 townPointIndices[10] [[comment("Up to 10 indices into the stage's town point list, -1 ends; the label is highlighted when list + index*0x18 == PlayerWork+0xB20, so reordering town points breaks it (interaction_points.md 4.6)")]];
    u16 unk16;
    float x [[comment("x, y, z: label position")]];
    float y;
    float z;
    Str name;
};

// Read by render_facility_interaction_icon (0x1069F600): facility name labels (interaction_points.md 4.6)
struct StagePointRow {
    u32 stageId;
    u32 pointCount;
    Rows<StagePoint, pointCount> *points : u32;
};

// Switch on PanelControl +0x00 in gMakeControl (0x107AB820); the class names are the RTTI names of the built objects
enum UiControlType : u32 {
    Grid = 2, // ui_grid_ctor; the next controls are its children until an EndOfChildren
    EndOfChildren = 3, // closes the last Grid (gMakeControls 0x107ABBA0)
    Label = 4, // ui_label_ctor
    Button = 5, // ui_button_ctor
    Truster = 6, // ui_truster_ctor, view from control_view_create_by_type
    ListBoxControl = 8 // ui_list_box_control_ctor
};

// One UI control of a panel, 0x60 bytes, built by gMakeControl (was PanelData)
struct PanelControl {
    UiControlType controlType [[comment("(was type)")]];
    s32 width;
    s32 height;
    u32 direction;
    s32 margin[4];
    s32 innerPadding[4];
    s32 unk30 [[comment("(was unk48, a decimal offset)")]];
    u32 color;
    u32 stringerType;
    s32 stringId;
    s32 unk40[2] [[comment("(was unk64, a decimal offset)")]];
    s32 unk48 [[comment("(was unk72, a decimal offset)")]];
    u32 controlId [[comment("Stored at +0x30 of every built control (Grid, Label, Button, Truster, ListBoxControl) (was id)")]];
    s32 unk50[4] [[comment("(was unk80, a decimal offset)")]];
};

struct PanelControlsRef {
    u32 index = ($ - header.ptrs.pPanelControls) / 4;
    u32 n = rd8(header.ptrs.pPanelControlCounts + index);
    Rows<PanelControl, n> *controls : u32;
};

// gWallpaper_LoadBgTexture (0x107C8D50): the background texture pair of the wallpaper
bitfield WallpaperBackground {
    pairIndex : 6 [[comment("Entries 2n and 2n+1 of the background archive")]];
    archive : 26 [[comment("0-2: dat/wallpaper/bg0.bin .. bg2.bin; above 2 falls back to bg0")]];
};

// Switch on WallpaperRow +0x14 in makeWallpaperList (0x103BD020)
enum WallpaperUnlockCondition : u32 {
    NeverListed = 1,
    Always = 2,
    GoocooFarmFlag4 = 3, // goocoo_farm_flag_test(4)
    GRank = 4, // get_g_class_rank() != 0
    MonsterHuntCount = 5, // slay + capture counts of monsterId >= requiredCount (some ids add their variant); an item flag of the mhfdat row can block it
    Quest40217ClearedTenTimes = 6, // save quest_40217_clear_count > 9
    SaveOptionFlag68Bit1 = 7,
    SaveOptionFlag68Bit4 = 8,
    SaveOptionFlag68Bit5 = 9,
    SaveOptionFlag68Bit6 = 10,
    SaveOptionFlag68Bit14 = 11,
    SaveOptionFlag6ABit1 = 12,
    SaveOptionFlag6ABit4 = 13,
    SaveOptionFlag6ABit6 = 14,
    SaveOptionFlag6ABit5 = 15,
    Quest40237Cleared = 16, // save quest_40237_clear_count != 0
    SaveOptionFlag6ABit12 = 17,
    SaveOptionFlag6ABit13 = 18,
    SaveOptionFlag6ABit14 = 19,
    SaveOptionFlag6ABit15 = 20
};

// makeWallpaperList reads the low byte
bitfield WallpaperListFlags {
    unkBit0 : 1;
    listOnlyWhenUnlocked : 1 [[comment("Set: the wallpaper is left out of the list until its condition holds")]];
    unkBits2_31 : 30;
};

struct WallpaperRow {
    u32 wallpaperId;
    u32 unk04 [[comment("Always equal to wallpaperId; no reader")]];
    WallpaperBackground background [[comment("(was flags)")]];
    u32 colorTextureEntry [[comment("Entry of dat/wallpaper/color0.bin (gWallpaper_LoadBgTexture) (was sefPacEntry)")]];
    u32 sortKey;
    WallpaperUnlockCondition unlockCondition [[comment("(was conditionKind)")]];
    u32 monsterId;
    u32 requiredCount;
    u32 unk20;
    u32 unk24;
    WallpaperListFlags listFlags;
};

struct WallpaperColorTableRef {
    u32 index = ($ - header.ptrs.pWallpaperColors) / 4;
    u32 n = rd32(header.ptrs.pWallpaperColorCounts + index * 4);
    U32s<n> *colors : u32;
};

// was Han2ZenChar
struct FullWidthChar {
    char sjis[2];
} [[sealed, format("fmt_full_width_char")]];

fn fmt_full_width_char(ref FullWidthChar c) { return c.sjis; };

U16s<64> pSectionCounts @ header.ptrs.pSectionCounts;
U16s<18> pEventScreenLineCounts @ header.ptrs.pEventScreenLineCounts;
U16s<32> pEventCodeStateValues @ header.ptrs.pEventCodeStateValues;
U16s<5> pGalleryHelpPageCounts @ header.ptrs.pGalleryHelpPageCounts;
U16s<5> pKeyNameCounts @ header.ptrs.pKeyNameCounts;
U16s<6> pJumboArticleCounts @ header.ptrs.pJumboArticleCounts;
Words<24> unk12C @ header.ptrs.unk12C [[comment("24 values, all non-zero and <= 0xFFFF; the loader relocates only the pointer; no HD reader")]];
Rows<FullWidthChar,128> pHalfToFullWidthChars @ header.ptrs.pHalfToFullWidthChars [[comment("(was pHan2ZenTable)")]];
Rows<StagePointRow,count(0x1A)> pStagePointRows @ header.ptrs.pStagePointRows;
Rows<PanelControlsRef,count(0x22)> pPanelControls @ header.ptrs.pPanelControls [[comment("(was pPanelData)")]];
U8s<count(0x22)> pPanelControlCounts @ header.ptrs.pPanelControlCounts [[comment("(was pPanelDataCounts)")]];
Rows<WallpaperRow,count(0x24)> pWallpaperRows @ header.ptrs.pWallpaperRows;
Rows<WallpaperColorTableRef,count(0x25)> pWallpaperColors @ header.ptrs.pWallpaperColors;
U32s<count(0x25)> pWallpaperColorCounts @ header.ptrs.pWallpaperColorCounts;
