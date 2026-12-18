#pragma once

#include <mhfemd/utils/index.pat>

struct EmArenaChance {
    u8 tamenessUpChance[20] [[comment("[5 battle-minute bands <= 30/60/120/180/more][4 current tameness], chance / 128 to raise the pet's tameness (arena_end_common_set; pet_arena.md)")]];
};

struct EmArenaRow {
    MonsterID monsterId;
    u8 pad01[3];
    if (rd32($) != 0)
        EmArenaChance *tamenessUp : u32 [[comment("Was chances")]];
    else
        u32 tamenessUpNone [[comment("Was chancesNone")]];
    float hpMult [[comment("em_hp_vital_set")]];
};

EmArenaRow arenaEmTable[counts.arenaEmCount] @ header.pArenaEmTable [[name("Arena Monster Table")]];
float arenaNandoVital[counts.arenaNandoVitalCount] @ header.pArenaNandoVital [[name("Arena Nando Vital"), comment("Arena HP multiplier by difficulty level (em_hp_vital_set)")]];
