#pragma once

#include <mhfgao/utils/index.pat>

/// Cat equipment skill kind that changes the reward count (pManagerNames[0x38E + id]); meanings from the mhfdat twin table (mhfdat/data/mytra.hexpat): skills 8-11 bugs, 0-3 plants, 4-7 mining, 12-15 fishing, 16-19 carving
enum MytraRewardCountSkill : u8 {
    Bugs = 0,
    Plants = 1,
    Mining = 2,
    Fishing = 3,
    Carving = 4,
    None = 5
};

struct MytraAdventureReward {
    u16 item [[comment("Stored as ~item id; 0xFFFF ends the list")]];
    s8 minCount;
    s8 maxCount;
    u8 chance [[comment("Percent")]];
    MytraRewardCountSkill skillKind;
};

struct MytraAdventureRewards {
    MytraAdventureReward rewards[while(rd16($) != 0xFFFF)];
    MytraAdventureReward end;
};

struct MytraAdventureRow {
    u16 requiredLevel [[comment("0 / 30 / 50 / 80, compared with (intelligence + willpower) / 5 of the assigned Felyne (mytra_adventure_available)")]];
    s16 requiredStage [[comment("Listed when below cat shop 4's level; -1: rotation day only (mhfgao.md, same layout as mhfdat +0x1D4)")]];
    u16 cost [[comment("Zenny for rows < 0x2D, Gzenny after")]];
    u16 pad;
    MytraAdventureRewards *rewards : u32;
    MytraAdventureRewards *bonusRewards : u32 [[comment("Rolled first when the bonus roll succeeds (lb_mytra_npc_cat_shop_quest_result_init)")]];
};

struct MytraCatMixRecipe {
    u16 itemCount [[comment("2 or 3")]];
    u8 unk02;
    padding[1];
    u8 unk04;
    padding[1];
    u16 items[3] [[comment("items[2] is read only when itemCount is 3")]];
};

struct MytraCatMixRecipePtr {
    MytraCatMixRecipe *recipe : u32;
};

struct MytraCatMixRow {
    u16 resultItem [[comment("0 ends the table (gFixMytraCatMix 0x10AFA610)")]];
    s16 recipeCount;
    MytraCatMixRecipePtr recipes[recipeCount] [[comment("gFixMytraCatMix relocates the non-null pointers; unused ones (index >= recipeCount) are 0")]];
    if (recipeCount < 3) padding[(3 - recipeCount) * 4];
};

struct MytraCatMixRows {
    MytraCatMixRow mixes[while(rd16($) != 0)] [[comment("(was r)")]];
    u16 end;
};

struct CatDecoMaterial {
    u16 itemId;
    u8 count;
    u8 requireOwned;
};

struct CatDecoRecipe {
    u16 resultItemId;
    u16 pad;
    CatDecoMaterial materials[4];
};

struct MytraShopStock {
    u16 items[while(rd16($) != 0)] [[comment("Item ids (was U16List.v)")]];
    u16 end;
};

CatDecoRecipe pCatDecoRecipes[header.catDecoRecipeCount] @ header.pCatDecoRecipes;
MytraAdventureRow pMytraAdventures[56] @ header.pMytraAdventures;
MytraShopStock pMytraShopItems0 @ header.pMytraShopItems0;
MytraShopStock pMytraShopItems1 @ header.pMytraShopItems1;
MytraShopStock pMytraShopItems2 @ header.pMytraShopItems2;
MytraShopStock pMytraShopItems3 @ header.pMytraShopItems3;
MytraCatMixRows pMytraCatMixRows0 @ header.pMytraCatMixRows0;
MytraCatMixRows pMytraCatMixRows1 @ header.pMytraCatMixRows1;
MytraCatMixRows pMytraCatMixRows2 @ header.pMytraCatMixRows2;
MytraCatMixRows pMytraCatMixRows3 @ header.pMytraCatMixRows3;
