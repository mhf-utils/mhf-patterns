#pragma once

#include <mhfemd/utils/index.pat>

struct EmStatusRes {
    s16 threshold;
    s16 decayInterval;
    s16 decayAmount;
    s16 duration;
    s16 thresholdAdd [[comment("Added after each proc, up to resMaxLv (Em_*_End)")]];
};

// Max number of threshold raises per status (mhfEmGetResMaxLV 0x10844C10, index = status) (was u8 resMaxLv[8])
struct EmResMaxLv {
    u8 sleep;
    u8 sleep2;
    u8 poison;
    u8 paralysis;
    u8 ko;
    u8 exStatus1 [[comment("exStatus1 procs; 12 on every row")]];
    u8 magnet [[comment("Magnet Spike magnetizations (magnet_threshold_grow)")]];
    u8 unk7 [[comment("0 on every row")]];
};

// mhfEmGetEtc / mhfEmChkEtcSts(bit) (was u32 etcFlags)
bitfield EmEtcFlags {
    unkBits0_3 : 4;
    unkBit4 : 1 [[comment("With EnemyWork +0x410 == 2: paralysis and sleep procs score no competition point (active_feature_re callers, 0x108AF8B8)")]];
    unkBits5_7 : 3;
    shockTrapImmune : 1 [[comment("em_torabasami_dmg_ck (0x10841ca0)")]];
    unkBit9 : 1;
    unkBit10 : 1 [[comment("Set: poison procs score no competition point; never set in the data")]];
    unkBit11 : 1 [[comment("Same for sleep")]];
    unkBit12 : 1 [[comment("Same for paralysis")]];
    unkBits13_31 : 19;
};

struct EmResDat {
    s16 poisonThreshold;
    s16 poisonDecayInterval;
    s16 poisonDecayAmount;
    s16 poisonDamage [[comment("HP lost per poison tick (Em_Taisei_Ck)")]];
    s16 poisonDuration;
    s16 poisonTickInterval [[comment("Frames between poison ticks")]];
    s16 poisonThresholdAdd;
    EmStatusRes mahi [[comment("Paralysis")]];
    EmStatusRes piyo [[comment("KO")]];
    EmStatusRes sleep;
    EmStatusRes sleep2;
    s16 exStatus1Threshold [[comment("HD only, in-game name open: buildup EnemyWork +0xD4A (exstatus1_stock_set); -1 = never")]];
    s16 exStatus1Damage [[comment("Dealt on the next qualifying hit once primed (item_bomb_tick_damage_with_bomber_multiplier 0x1004B040)")]];
    s16 exStatus1ThresholdAdd;
    s16 magnetThreshold [[comment("Magnet Spike status: filled only by shell kinds 120 / 121 (magnet_hit_value_add); full = magnetizable (magnet_ready_ck). -1 = immune")]];
    s16 magnetWindow [[comment("magnet_window_get (0x101BC490)")]];
    s16 magnetThresholdGrowthPct [[comment("Threshold x this / 100 after each magnetization, cap 30000 (magnet_threshold_grow)")]];
    s16 pad42;
    EmResMaxLv resMaxLv;
    EmEtcFlags etcFlags;
};

struct ResTableRef {
    EmResDat *monsterResistances[counts.monsterCount] : u32 [[comment("Per monster id (was rows)")]];
};

ResTableRef resDatTables[counts.resDatTableCount] @ header.pResDat [[name("Status Resistance Tables"), comment("Indexed by HagiLv (em_get_res_dat)")]];
