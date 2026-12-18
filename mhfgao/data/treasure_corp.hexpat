#pragma once

#include <mhfgao/utils/index.pat>

struct TreasureCorpArea {
    u16 unk00;
    u16 areaId;
    u16 durationSeconds;
    u16 unk06;
    u8 unk08[10];
};

struct TreasureCorpAreas<auto N> {
    TreasureCorpArea areas[N] [[comment("(was Rows.r)")]];
};

bitfield TreasureCorpGroupState {
    disabled : 1 [[comment("Set: treasure_corp_area_index / treasure_corp_find_area skip the group (gao_structs.py)")]];
    unkBit1 : 1; unkBit2 : 1; unkBit3 : 1; unkBit4 : 1; unkBit5 : 1; unkBit6 : 1; unkBit7 : 1;
    unkBit8 : 1; unkBit9 : 1; unkBit10 : 1; unkBit11 : 1; unkBit12 : 1; unkBit13 : 1; unkBit14 : 1; unkBit15 : 1;
    unkBit16 : 1; unkBit17 : 1; unkBit18 : 1; unkBit19 : 1; unkBit20 : 1; unkBit21 : 1; unkBit22 : 1; unkBit23 : 1;
    unkBit24 : 1; unkBit25 : 1; unkBit26 : 1; unkBit27 : 1; unkBit28 : 1; unkBit29 : 1; unkBit30 : 1; unkBit31 : 1;
};

struct TreasureCorpGroup {
    TreasureCorpGroupState state [[comment("(was u32 flags)")]];
    u32 n = rd32($ + 4);
    TreasureCorpAreas<n> *areas : u32;
    u32 areaCount;
};

struct WeightedItem {
    u16 itemId;
    u16 count;
    u32 weight;
};

struct WeightedItems<auto N> {
    WeightedItem items[N] [[comment("(was Rows.r)")]];
};

struct WeightedItemList {
    u16 count;
    padding[2];
    WeightedItems<count> *items : u32;
};

/// Draw kind = the kind argument of treasure_corp_draw_rewards (what the kinds mean in game is not proven)
struct WeightedItemListPair {
    u16 kind1Count [[comment("(was countA)")]];
    padding[2];
    WeightedItems<kind1Count> *kind1Items : u32 [[comment("Drawn for draw kind 1 (was itemsA)")]];
    u16 kind0Count [[comment("(was countB)")]];
    padding[2];
    WeightedItems<kind0Count> *kind0Items : u32 [[comment("Drawn for draw kind 0 (was itemsB)")]];
};

struct ThresholdItem {
    u32 threshold;
    u16 itemId;
    u16 count;
};

struct ThresholdItems<auto N> {
    ThresholdItem items[N] [[comment("(was Rows.r)")]];
};

struct ThresholdItemList {
    u16 count;
    padding[2];
    ThresholdItems<count> *items : u32;
};

struct WeightedItemListsByTier<auto N> {
    WeightedItemList rankTiers[N] [[comment("Indexed by rank tier (get_hunter_rank_tier): 0 HR <= 49, 1 HR <= 298, 2 HR > 298, 3 Secret Book, 4 G rank, 5 Secret Book SR (was Rows.r)")]];
};

struct WeightedItemListPairsByTier<auto N> {
    WeightedItemListPair rankTiers[N] [[comment("Indexed by rank tier (get_hunter_rank_tier): 0 HR <= 49, 1 HR <= 298, 2 HR > 298, 3 Secret Book, 4 G rank, 5 Secret Book SR (was Rows.r)")]];
};

struct ThresholdItemListsByTier<auto N> {
    ThresholdItemList rankTiers[N] [[comment("Indexed by rank tier (get_hunter_rank_tier): 0 HR <= 49, 1 HR <= 298, 2 HR > 298, 3 Secret Book, 4 G rank, 5 Secret Book SR (was Rows.r)")]];
};

struct TreasureCorpRewardsByTier {
    u16 tierCount;
    padding[2];
    WeightedItemListsByTier<tierCount> *tiers : u32;
};

struct TreasureCorpRewardPairsByTier {
    u16 tierCount;
    padding[2];
    WeightedItemListPairsByTier<tierCount> *tiers : u32;
};

struct TreasureCorpBonusByTier {
    u16 tierCount;
    padding[2];
    ThresholdItemListsByTier<tierCount> *tiers : u32;
};

struct TreasureSpot {
    u8 unk00 [[comment("0 on every row (was unk00[0])")]];
    u8 areaId [[comment("One of the 8 Treasure Corp area ids (6, 3, 4, 11, 5, 26, 50, 57) on every row; data check, no reader seen (was unk00[1])")]];
    u16 stageId [[comment("quest_player_near_alt_treasure_spot / quest_spot_glow_tick compare it with the current stage (quest_work.md +0xB44) (was unk00[2..3])")]];
    Str name;
    float position[3];
    u8 unk14[40];
};

struct TreasureSpots<auto N> {
    TreasureSpot spots[N] [[comment("(was Rows.r)")]];
};

struct TreasureSpotList {
    u32 n = rd32($ + 4);
    TreasureSpots<n> *spots : u32;
    u32 count;
};

TreasureCorpGroup pTreasureCorpGroups[header.treasureCorpGroupCount] @ header.pTreasureCorpGroups;
TreasureSpotList pTreasureSpotLists[header.treasureSpotListCount] @ header.pTreasureSpotLists;
TreasureCorpRewardsByTier pTreasureCorpRewards[header.treasureCorpRewardAreaCount] @ header.pTreasureCorpRewards;
TreasureCorpRewardPairsByTier pTreasureCorpRewardPairs[header.treasureCorpRewardPairAreaCount] @ header.pTreasureCorpRewardPairs;
TreasureCorpBonusByTier pTreasureCorpBonusRewards[header.treasureCorpBonusAreaCount] @ header.pTreasureCorpBonusRewards;
