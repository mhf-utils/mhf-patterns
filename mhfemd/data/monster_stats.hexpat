#pragma once

#include <mhfemd/utils/index.pat>
#include <mhfemd/utils/sound.pat>

const u32 MONSTAT_ROW_SIZE = 0xC0;
const u32 MONSTAT_MEAT_DAT = 0x0C;
const u32 MONSTAT_MEAT_SET_COUNT = 0x3C;
const u32 MONSTAT_MOT_ADJ = 0xB0;

struct monsterStatRow {
    float vital [[comment("This is a multiplier for the base hp, which varies by monster!")]];
    float attack;
    float defence;
    float dur;
    float torabasami;
    float ana;
};

struct HzvPart {
    u8 unk00 [[comment("Copied but never used (hit_hit_sub_em reads bytes 1-9 only); 100 - 10 x part index on most parts (mhfemd.md HzvPart)")]];
    u8 cut;
    u8 impact;
    u8 shot [[comment("Also read by GetMeatMax for TargetDistanceHosei")]];
    s8 fire [[comment("Elements are signed; element flags 0x10 fire, 0x20 water, 0x200 ice, 0x40 thunder, 0x80 dragon (Wii U hit_hit_sub_em)")]];
    s8 water;
    s8 ice;
    s8 thunder;
    s8 dragon;
    u8 stun [[comment("KO (get_add_spirits_piyo)")]];
};

struct IkariData {
    u16 rageThreshold [[comment("Rage gauge max, copied to EnemyWork +0xAA0 (Ikari_Data_Set 0x10856B20)")]];
    u16 duration [[comment("How long enrage lasts in frames")]];
    float speedMult [[comment("Motion speed while enraged -> EnemyWork +0xB20 (em01_motion_ikari_speed_ctrl and 47 others)")]];
    float attackMult;
    float defenseMult;
    float rageGainMult[11] [[comment("How quickly enrage builds: each hit's rage value x rageGainMult[em_get_ikari_rank()], the HP-percentage band 0-10 (em_ikari_add 0x10851240)")]];
    float pad3C [[comment("unk3C: 0.0 on all 1464 blocks, no reader")]];
};

// em_get_mot_adj_type entry (was MonsterMotionEffectEntry). No shared meaning: each monster's code reads its own entries its own way (mhfemd.md MonStatRow +0xB0, enemy_work_unique.md)
struct EmMotAdj {
    float unk00[8] [[comment("Was fParam. Wii U readers: [0..3] shell94 and attack-effect scales, [4] Hasyu, [5..7] drain; em89 [4] nikuhaki motion speed, [7] motion speed cap; em101 [6] burst speed")]];
    s16 unk20[4] [[comment("Was sParam. Per monster: timers, hit-count thresholds, loop counts (em58, em83, em89, em96, em101, em121, em147); HasyuCalcMeatAdj adds [1..3] to cut / impact / shot")]];
};

/// meatDat[i] holds 7 * meatSetCount[i] hitzones, the count lives later in the same row
struct HzvSetRef {
    u32 o = $ - header.pMonStatTable;
    u32 row = header.pMonStatTable + (o / MONSTAT_ROW_SIZE) * MONSTAT_ROW_SIZE;
    u32 n = rd8(row + MONSTAT_MEAT_SET_COUNT + ((o % MONSTAT_ROW_SIZE) - MONSTAT_MEAT_DAT) / 4);
    if (rd32($) != 0 && n > 0)
        HzvPart *sets[7 * n] : u32;
    else
        u32 none;
};

struct IkariRef {
    if (rd32($) != 0)
        IkariData *rage : u32 [[comment("Was data")]];
    else
        u32 none;
};

/// Number of 200-entry motion effect blocks at p, guessed from the next known pointer
fn motAdjTypes(u32 p) {
    u32 next = std::mem::size();
    u32 i = 0;
    while (i < HEADER_SIZE) {
        u32 t = rd32(i);
        if (t > p && t < next) next = t;
        i = i + 4;
    }
    u32 m = 0;
    while (m < counts.monsterCount) {
        u32 q = rd32(header.pMonStatTable + m * MONSTAT_ROW_SIZE + MONSTAT_MOT_ADJ);
        if (q > p && q < next) next = q;
        m = m + 1;
    }
    if (next - p < 8000) return 1;
    return (next - p) / 8000;
};

// [mhfo-hd.dll + 0xaf96d8]
struct MonStatRow {
    u8 nandoTableIdx[2] [[comment("[quest_get_day_night()]: which pNando list enemy_nando_set rolls")]];
    s8 nandoAdd[3] [[comment("[season]: added to the rolled difficulty, capped at 2 (enemy_nando_set)")]];
    s8 sclAdd[3] [[comment("[season]: percentage points added to the size roll (monster_size.md)")]];
    monsterStatRow *stats[84] : u32 [[comment("Row = the monster's difficulty level, EnemyWork +0xC8C (em_calc_attack_mult): the quest's base level (u16 at 0x48 of its file) plus the pNando roll")]];
    HzvSetRef meatDat[12] [[comment("[HagiLv]; part = meatDat[HagiLv] + (set * 7 + part) * 10, set = EnemyWork +0xC8B (em_get_meat_dat 0x1085B270)")]];
    u8 meatSetCount[12] [[comment("Sets in meatDat[i] (checked on every entry); no reader")]];
    /**
        [3]  = Goushu
        [7]  = GR
        [8]  = Something
        [9]  = Zenith
        [11] = Something
     */
    IkariRef ikari[12] [[comment("[HagiLv] (Wii U Ikari_Data_Get)")]];
    float hinshiPer[12] [[comment("[HagiLv]: HP fraction for limping / capture (em_get_vital_hinshi, em_get_vital_hokaku); 0.30 on Rathalos")]];
    s16 vital[4] [[comment("Base HP by form: em_hp_vital_set(em, form) reads vital[form] (form 0 for most; vital[1..3] non-zero on 7 small monsters only). The stat rows' vital multiplies it")]];
    u32 motAdjTypeCount = motAdjTypes(rd32($));
    if (rd32($) != 0)
        EmMotAdj *motAdj[200 * motAdjTypeCount] : u32 [[comment("em_get_mot_adj_type(em, type, id) = motAdj + type x 8000 + id x 0x28; type count inferred from the gap to the next block")]];
    else
        u32 motAdjNone;
    u32 unkB4 [[comment("0/1/2/4; no reader on HD or Wii U")]];
    if (rd32($) != 0)
        EmSndMot *sndTbl[200] : u32 [[comment("Per motion id. Read on Wii U only: HD mhfGetEmSndTbl (0x111A50D0) takes mhfdat +0x8FC[monster id] instead")]];
    else
        u32 sndTblNone;
    u8 groundProbeRadiusPct [[comment("HD only: EnemyWork +0xD40 (init_monsters_context); scales the ground probe radius of monster_volume_sphere_ground_check, 0 = 100 %")]];
    u8 padBD[3];
} [[format("fmtMonsterIndex")]];

MonStatRow monStatTable[counts.monsterCount] @ header.pMonStatTable [[name("Monster Stat Table")]];
