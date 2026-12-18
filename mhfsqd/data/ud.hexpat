#pragma once

#include <mhfsqd/utils/index.pat>

struct UdRewardRateRow {
    float rate[5] [[comment("rate[quest tier] (ud_reward_quest_tier: 4 G in field, 3, 2 HagiLv 3, 1 HR5-7, 0); row = hunter tier (ud_reward_hunter_tier, 3 for G class). ud_reward_rate_get (mhfsqd.md section 2)")]];
};

struct UdBoostItem {
    s16 itemId [[comment("Looked up in the local player's pouch (ud_boost_item_count_carried)")]];
    u16 points [[comment("Added to g_ud_contrib_pts_1 by ud_contrib_carried_item_bonus; the lowest matching one is picked")]];
    u16 contribMask [[comment("ud_boost_item_pick_carried(mask) takes items whose contribMask & mask is set")]];
};

// One row per (prayer, level) (mhfsqd_prayer_beads_and_skill_shop.md "Prayer Levels") (was SlotLevelEntry)
struct PrayerLevelEntry {
    s16 prayerId [[comment("kiju_get_max_defined_level, mhfsqd_prayer_use_limit_get (was id)")]];
    s16 level;
    Str pLevelText [[comment("Result text of the level, drawn by kiju_draw_prayer_detail_screen (was pRes)")]];
    u16 max_uses [[comment("mhfsqd_prayer_use_limit_get")]];
    u16 unk0A [[comment("No reader (mhfsqd.md phase 4)")]];
};

UdRewardRateRow rewardRates[counts.rewardRates] @ header.pRewardRates [[name("UD Reward Rates")]];
UdBoostItem boostItems[counts.boostItems] @ header.pBoostItems [[name("UD Boost Items")]];
PrayerLevelEntry prayerLevels[counts.prayerLevels] @ header.pPrayerLevels [[name("Prayer Levels"), comment("Was slotLevels")]];
