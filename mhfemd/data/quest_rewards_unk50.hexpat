// was misc.hexpat
#pragma once

#include <mhfemd/utils/index.pat>

struct EmUnk50Row {
    u8 unk00[20] [[comment("Only 0/1, row k = k zeros then ones; no reader anywhere in the DLL")]];
};

// UL bonus item rolls (quest_reward_ul_bonus_item_chance_roll, mhfemd.md) (was EmChance5C)
struct EmUlBonusItemChance {
    u16 itemChancePct [[comment("Roll 0-99 below this adds a UL bonus item (quest_reward_ul_bonus_item_chance_roll 0x101cc530 -> quest_reward_ul_bonus_item_random_add) (was chance1)")]];
    u16 secondItemChancePct [[comment("Then one more roll below this adds a second item (was chance2)")]];
    u16 priorityRequestBonusPct [[comment("Added to itemChancePct when the monster is today's priority request (priorityRequest_find_for_monster_today) and quest flag 0x1000 is clear (was bonus)")]];
    u16 pad06[13];
};

EmUnk50Row unk50[counts.unk50RowCount] @ header.unk50 [[name("Unknown 0x50 Table")]];
u16 hunterJewelGroups[counts.hunterJewelGroupCount] @ header.pHunterJewelGroups [[name("Hunter Jewel Groups"), comment("Per monster id: Hunter Jewel group (1, 3, 2, 4, 5, 10, 11, 6, 13; 0 none) (hunter_gem_quest_points_calc 0x10B16170) (was questResultGroups)")]];
EmUlBonusItemChance ulBonusItemChance @ header.pUlBonusItemChance [[name("UL Bonus Item Chance"), comment("Was chance5C")]];
