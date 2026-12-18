// was entries.hexpat
#pragma once

#include <mhfemd/utils/index.pat>

// [mhfo-hd.dll + 0xaf975c]
// prmsys row (em_get_prmsys, mhfemd.md) (was MhfEmdEntry)
// prmsys +0x32: 0 or 3 in the data (both bits together); bit roles open (mhfemd.md phase 6.3) (was u8 unk32)
bitfield EmPrmsysUnk32 {
    unkBit0 : 1 [[comment("Gates weapon_style3_hit_counter_add (0x102e0ee0) and tonfa_hitzone_gauge_gain_get (0x108722f0) in on_hit_effects_dispatch")]];
    unkBit1 : 1 [[comment("Returned by player_jump_target_prmsys_bit1 (0x1133B420) to player_update_ground/running/extra_jump_motion (Tonfa jump lift)")]];
    unkBits2_7 : 6;
};

struct EmPrmsysRow {
    u8 unk00 [[comment("Equals isLarge on every row; copied to EnemyWork +0xC73 (em_tsuushin_set 0x10857B70)")]];
    u8 isLarge;
    u8 baseId;
    u8 soundBaseId [[comment("Monster whose sounds this one reuses (Em_se_req*, em01_get_sound_add; otya_commit_48f22dc_notes.md) (was baseId2, mhf-client name)")]];
    u8 bodyGroup [[comment("VCV type (GetEmVcvType, with per-monster overrides)")]];
    u8 sizeClass [[comment("Returned by Em_max_parts_get")]];
    u8 speciesId;
    u8 sizeVaries [[comment("0 = size forced to 100 % and no size record (Scl_set_enemy_ck; monster_size.md) (was sclSetFlag)")]];
    u8 monsterClass;
    u8 eggFlag [[comment("em_egg_ck")]];
    u8 unk0A [[comment("Copied to EnemyWork +0xC7D (em_tsuushin_set); no EnemyWork reader")]];
    u8 pushWeight [[comment("EnemyWork +0x71F: equal values are both pushed by half, else the lower one takes the whole push (monster_resolve_push_spheres)")]];
    float baseSize;
    float baseScale [[comment("EnemyWork +0x70C / +0xB8 (Monster_AI_ResetAndWireSlots)")]];
    float eft01SizeX [[comment("Effect 1 scale x EnemyWork +0xB8 (eft01_t 0x11408E70), also a forward offset in eft01_m")]];
    float eft01SizeZ;
    float mahiEffScale [[comment("Paralysis effect size (em_mahi_eff_set 0x10858200)")]];
    float durVitalResetRate [[comment("Part durability refill at HagiLv 3 (em_dur_vital_reset 0x10847410)")]];
    s16 erstimeDie [[comment("Timers are frames; -1 = none / immune")]];
    s16 erstimeHokaku;
    s16 atkModeTimer;
    s16 eyeDmgTimer [[comment("Flash blind time, EnemyWork +0xB62 (em_eye_dmg_timer_eff_set)")]];
    s16 ninshikiModeTimer;
    s16 torabasamiTimer [[comment("Shock trap time")]];
    s16 anaLoopTimer [[comment("Pitfall trap time")]];
    EmPrmsysUnk32 unk32;
    u8 elementBlightFlag [[comment("Bit 0 returned by monster_grants_element_blight_base")]];
};

EmPrmsysRow prmsys[counts.prmsysCount] @ header.pPrmsys [[name("Monster Params (prmsys)")]];
