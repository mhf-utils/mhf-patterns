#pragma once

#include <mhfemd/utils/index.pat>

using EmMultRow;
fn fmtEmMultRow(EmMultRow r) {
    MonsterID m = u8(r.monsterId);
    return std::format("{} | {}", fmtMonsterID(m), r.hagiLv);
};

struct EmMultRow {
    u16 monsterId;
    /**
        0 = Low-rank
        1 = High-rank
        3 = Gou
        7 = G-Rank
        -1 = ???
        HC lookups take the row when hagiLv equals GetHagiLv() or is < 0; unread (0) in the UL table
     */
    s16 hagiLv;
    float attack;
    float defense;
    float enragedAttack;
    float enragedDefense;
    float hp;
    float flinch;
} [[format("fmtEmMultRow")]];

// Stat an EmVariantMult row scales (em_variant_stat_mult_lookup callers)
enum VariantStat : u32 {
    Attack = 0,  // em_calc_attack_mult
    Defense = 1, // em_calc_defense_mult
    Hp = 2       // em_hp_vital_set
};

struct EmVariantMult {
    u16 monsterId;
    u16 variant;
    VariantStat statKind [[comment("em_variant_stat_mult_lookup (was u32)")]];
    float mult;
};

EmMultRow hcMults[counts.hcRowCount] @ header.pHcMults [[name("HC Multipliers"), comment("Was hcValues")]];
EmMultRow ulMults[counts.ulRowCount] @ header.pUlMults [[name("UL Multipliers"), comment("Was ulValues")]];
EmVariantMult variantMults[counts.variantMultCount] @ header.pVariantMults [[name("Variant Multipliers")]];
