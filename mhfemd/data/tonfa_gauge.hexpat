#pragma once

#include <mhfemd/utils/index.pat>

// Ryuuki effect of a full part gauge (handlers called by tonfa_gauge_effects_tick 0x10871D20; tonfa.md, mhfemd.md phase 6.3)
enum RyuukiEffect : s16 {
    None = 0,      // no handler
    HeadKo = 1,    // hits with no KO value get 1.0 KO (on_hit_effects_dispatch -> em_piyo_is_allowed); tonfa_ryuuki_head_fx
    Body = 4,      // by elimination: sharpness return in the skill text, code not located; tonfa_ryuuki_body_fx
    TailBleed = 5, // tonfa_ryuuki_bleed_tick deals monster_ryuuki_status_damage_add every 30 frames
    Unk8 = 8       // group 0 / 1 of small monsters only, no handler
};

// Tonfa Ryuuki part gauge: hits add mhfsdt part_gauge_add to EnemyWork +0xCF2[group] (hit_monster_part_gauge_add 0x108BBCE0)
struct EmPartGaugeRow {
    u16 threshold[9];
    u16 step[9] [[comment("Next threshold = threshold + 2^(level-1) x step (tonfa_gauge_threshold_get 0x1087D010)")]];
    u16 unk24[9] [[comment("No reader")]];
    u16 unk36[9] [[comment("No reader")]];
    RyuukiEffect effectType[9] [[comment("Per gauge group (was s16)")]];
};

struct PartGaugeRef {
    if (rd32($) != 0)
        EmPartGaugeRow *monsterGauges[counts.monsterCount] : u32 [[comment("Per monster id (was rows)")]];
    else
        u32 end;
};

PartGaugeRef tonfaGaugeLists[count0(header.pTonfaGaugeLists)] @ header.pTonfaGaugeLists [[name("Tonfa Gauge Lists")]];
s16 tonfaGaugeGroup[counts.monsterCount * 9] @ header.pTonfaGaugeGroup [[name("Tonfa Gauge Group"), comment("[monster][part 0-8] -> gauge group, -1 none")]];
float tonfaGaugeDamageRate[counts.monsterCount * 9] @ header.pTonfaGaugeDamageRate [[name("Tonfa Gauge Damage Rate"), comment("Fraction of max HP dealt by the Ryuuki finisher (tonfa_ryuuki_finisher 0x10871950)")]];
