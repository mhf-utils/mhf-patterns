#pragma once

#include <mhfemd/utils/index.pat>

// Em_Dmg_Sys switch on EnemyWork +0xB6C (em_dur_init copies the low byte of durMode)
enum EmDurMode : s16 {
    Part0Only = 1,         // every hit wears part 0's durability
    PerPart = 2,           // each hit part (0-8) wears its own durability
    PerPartPart8Event = 3  // as PerPart, but part 8 running out calls the monster's callback (EnemyWork +0x474 vtable +0x14) or forces a flinch
};

struct EmDurRow {
    s16 partDur[9] [[comment("Durability of parts 0-8, <= 0 = none (em_dur_init, em_calc_flinch_value)")]];
    EmDurMode durMode [[comment("Low byte -> EnemyWork +0xB6C (Em_Dmg_Sys) (was s16)")]];
    s16 pad14[7];
};

struct DurTableRef {
    EmDurRow *monsterDurability[counts.monsterCount] : u32 [[comment("Per monster id (was rows)")]];
};

DurTableRef durTables[counts.durTableCount] @ header.pDur [[name("Durability Tables"), comment("Indexed by HagiLv (em_dur_init)")]];
