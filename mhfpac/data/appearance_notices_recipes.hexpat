// was player.hexpat
#pragma once

#include <mhfpac/utils/index.pat>

struct PlayerNameColorEntry {
    u32 color;
    Str name;
};

struct UnlockNoticeRow {
    u8 conditionType;
    u8 unk01;
    u16 conditionValue;
    u32 resultPacEntry;
    Str title;
    Str text;
};

struct HairStyleRow {
    u16 styleId [[comment("0xFFFE: keep the current hairstyle (lbc_set_color, costume.md)")]];
    u16 price [[comment("Paid by lb_hairdresser_style_apply_and_pay")]];
    Str name;
    Str text;
    u16 confirmMessage [[comment("Confirmation line: 0 the talk message 0x39, 1 the talk message 0 (pac_structs.py); read by hair_style_menu_update; hair_style_fill_page shows 6 rows per page (was confirmGroup)")]];
    u16 unk0E;
};

// Poogie outfit seller (poogie_outfit_seller_build_menu 0x10698220): row 0 always, rows 1-4 when unlocked (costume.md 2)
struct CostumeRow {
    Str name;
    s32 eventFlagId [[comment("Unlock event flag (116-119), -1: always available")]];
    u32 unk08 [[comment("0x0D-0x11, unique per row; no reader")]];
};

struct CostumeRows {
    CostumeRow costumes[while(rd32($) != 0)] [[comment("(was r)")]];
    u32 end;
};

struct CookingRecipeGroup {
    u32 rowCount;
    TextRow<9> recipes[5] [[comment("9 texts per recipe: materials, dish name, effect... (was rows)")]];
};

Rows<UnlockNoticeRow,count(0x1B)> pUnlockNoticeRows @ header.ptrs.pUnlockNoticeRows;
Rows<PlayerNameColorEntry,count(0x1C)> pPlayerNameColors @ header.ptrs.pPlayerNameColors;
Rows<HairStyleRow,count(0x0E)> pHairStyleRows @ header.ptrs.pHairStyleRows;
CostumeRows pCostumeRows @ header.ptrs.pCostumeRows;
Rows<CookingRecipeGroup,3> pCookingRecipeRows @ header.ptrs.pCookingRecipeRows;
