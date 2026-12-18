// was kind_tuning.hexpat (was records_d.hexpat)
#pragma once

#include <mhfsdt/utils/index.pat>

/// Key of the Table D (owner_tuning) row at addr (was kind_tuning_key, param_row_key, d_key): (ShellOwner << 16) | row index
fn owner_tuning_key(u32 addr) {
    u32 o = 0;
    while (!isTerminator(o)) {
        u32 d = rd32(o + 0x14);
        u32 n = rd32(o + 0x18);
        if (d != 0 && addr >= d && addr < d + n * OWNER_TUNING_SIZE)
            return (rd16(o + 2) << 16) | ((addr - d) / OWNER_TUNING_SIZE);
        o = o + DESCRIPTOR_SIZE;
    }
    return 0xFFFFFFFF;
};

// Table D: 0x20 tuning rows (4 f32 + 4 s32) read by the owner's code with a
// constant row number (mhfsdt_desc_get_d_row, fallback row 0x11880F08).
// Tonfa (100): row 136 = Tonfa level multiplier (% by weapon level / 3); a kick
// row's unk10 / unk14 / unk18 override the MV of GenericMelee (0) rows 4 / 5 / 0x60-0x61
// under skills 0xDB / 0x167 (melee_kick_attack_power_override).
// GlobalTuningHarudomerugu (140) rows 6 / 29 / 30: Transcend (g_transcendWork +0x78, transcend.md).
// Forokururu (125): rows 10-19 = song stage rows (+0xCC5 + 10); rows 12 / 16 / 17 are also
// the defense_down / attack_buff / set_hp status rows (hit_status_* handlers).
// PlayerStatus (999): player status rows (0x21 / 0x22 frenzy, 0x15 / 0x30 ice blight...).
// Fields whose role is not traced in an (owner, row) stay unkXX (offset in the row).
// (was KindTuning, KindParamRow, RecordD)
struct OwnerTuning {
    u32 key = owner_tuning_key($);
    u32 owner = key >> 16;
    u32 row = key & 0xFFFF;
    match (owner, row) {
        (125, 12): { // Forokururu song stage 2, also defense_down status row
            float motion_speed_mult [[comment("Forokururu motion speed for this song stage (row = song stage +0xCC5 + 10), <= 0 means 1.0 (em125_motspd_from_song 0x10d702a0) (was unk00)")]];
            float shell_flight_time_mult [[comment("Scales the flight frames (row +0x1C) of the shells spawned on motion frames (em125_mot_param_eft 0x10d790f0 -> em125_shell_sdt_params_spawn 0x1120d460 -> shell_sdt_trajectory_record_build 0x11323bc0) (was unk04)")]];
            float attack_mult [[comment("Multiplies the monster attack multiplier +0x898 when non-zero (em125_atk_ctrl 0x10d7b5e0) (was unk08)")]];
            float defense_mult [[comment("Multiplies the monster defense multiplier +0x89C when non-zero (em125_atk_ctrl 0x10d7b5e0) (was unk0C)")]];
            s32 shell_count [[comment("Shells 22/38 spawned per motion-frame volley, out of 6 (em125_shell_sdt_params_spawn 0x1120d460, mode 1) (was unk10)")]];
            s32 unk14 [[comment("(was i_14) 900 in every song row; no reader found in em125_* (song row = +0xCC5 + 10)")]];
            s32 debuff_frames;
            s32 debuff_level;
        }
        (125, 16): { // Forokururu song stage 6, also attack_buff status row
            float motion_speed_mult [[comment("Forokururu motion speed for this song stage (row = song stage +0xCC5 + 10), <= 0 means 1.0 (em125_motspd_from_song 0x10d702a0) (was unk00)")]];
            float shell_flight_time_mult [[comment("Scales the flight frames (row +0x1C) of the shells spawned on motion frames (em125_mot_param_eft 0x10d790f0 -> em125_shell_sdt_params_spawn 0x1120d460 -> shell_sdt_trajectory_record_build 0x11323bc0) (was unk04)")]];
            float attack_mult [[comment("Multiplies the monster attack multiplier +0x898 when non-zero (em125_atk_ctrl 0x10d7b5e0) (was unk08)")]];
            float defense_mult [[comment("Multiplies the monster defense multiplier +0x89C when non-zero (em125_atk_ctrl 0x10d7b5e0) (was unk0C)")]];
            s32 shell_count [[comment("Shells 22/38 spawned per motion-frame volley, out of 6 (em125_shell_sdt_params_spawn 0x1120d460, mode 1) (was unk10)")]];
            s32 unk14 [[comment("(was i_14) 900 in every song row; no reader found in em125_* (song row = +0xCC5 + 10)")]];
            s32 buff_frames;
            s32 buff_level;
        }
        (125, 17): { // Forokururu song stage 7, also set_hp status row
            float motion_speed_mult [[comment("Forokururu motion speed for this song stage (row = song stage +0xCC5 + 10), <= 0 means 1.0 (em125_motspd_from_song 0x10d702a0) (was unk00)")]];
            float shell_flight_time_mult [[comment("Scales the flight frames (row +0x1C) of the shells spawned on motion frames (em125_mot_param_eft 0x10d790f0 -> em125_shell_sdt_params_spawn 0x1120d460 -> shell_sdt_trajectory_record_build 0x11323bc0) (was unk04)")]];
            float attack_mult [[comment("Multiplies the monster attack multiplier +0x898 when non-zero (em125_atk_ctrl 0x10d7b5e0) (was unk08)")]];
            float defense_mult [[comment("Multiplies the monster defense multiplier +0x89C when non-zero (em125_atk_ctrl 0x10d7b5e0) (was unk0C)")]];
            s32 shell_count [[comment("Shells 22/38 spawned per motion-frame volley, out of 6 (em125_shell_sdt_params_spawn 0x1120d460, mode 1) (was unk10)")]];
            s32 unk14 [[comment("(was i_14) 900 in every song row; no reader found in em125_* (song row = +0xCC5 + 10)")]];
            s32 unk18 [[comment("(was i_18) 900 in every song row; no reader found")]];
            s32 heal_hp;
        }
        (546, 17): { // TowerGimmick46
            float unk00 [[comment("(was f_00)")]]; float unk04 [[comment("(was f_04)")]]; float unk08 [[comment("(was f_08)")]]; float unk0C [[comment("(was f_0C)")]];
            s32 unk10 [[comment("(was i_10)")]]; s32 unk14 [[comment("(was i_14)")]]; s32 unk18 [[comment("(was i_18)")]];
            s32 heal_hp;
        }
        (125, 10 ... 11 | 13 ... 15 | 18 ... 19): { // Forokururu song stage rows (row = song stage +0xCC5 + 10; 12 / 16 / 17 above)
            float motion_speed_mult [[comment("Forokururu motion speed for this song stage (row = song stage +0xCC5 + 10), <= 0 means 1.0 (em125_motspd_from_song 0x10d702a0) (was unk00)")]];
            float shell_flight_time_mult [[comment("Scales the flight frames (row +0x1C) of the shells spawned on motion frames (em125_mot_param_eft 0x10d790f0 -> em125_shell_sdt_params_spawn 0x1120d460 -> shell_sdt_trajectory_record_build 0x11323bc0) (was unk04)")]];
            float attack_mult [[comment("Multiplies the monster attack multiplier +0x898 when non-zero (em125_atk_ctrl 0x10d7b5e0) (was unk08)")]];
            float defense_mult [[comment("Multiplies the monster defense multiplier +0x89C when non-zero (em125_atk_ctrl 0x10d7b5e0) (was unk0C)")]];
            s32 shell_count [[comment("Shells 22/38 spawned per motion-frame volley, out of 6 (em125_shell_sdt_params_spawn 0x1120d460, mode 1) (was unk10)")]];
            s32 unk14 [[comment("(was i_14) 900 in every song row; no reader found in em125_* (song row = +0xCC5 + 10)")]];
            s32 unk18 [[comment("(was i_18) 900 in every song row; read as debuff_frames / buff_frames in rows 12 / 16")]];
            s32 unk1C [[comment("(was i_1C) varies per song (20-300); read as debuff_level / buff_level / heal_hp in rows 12 / 16 / 17")]];
        }
        (166, 27 ... 30): { // Eruzerion
            float pull_speed;
            float pull_range_min;
            float pull_range_max;
            float unk0C [[comment("(was f_0C)")]];
            s32 unk10 [[comment("(was i_10)")]]; s32 unk14 [[comment("(was i_14)")]]; s32 unk18 [[comment("(was i_18)")]]; s32 unk1C [[comment("(was i_1C)")]];
        }
        (142, 1): { // Gasurabazura
            float monster_hp_dmg_rate [[comment("Mudslide damage to a monster of entry class 4 (PlGetEntryKind, +0xC7A set) = decrypted HP word +0x6BC (vital pair +0x624 / +0x6BC) x this; dmg_mult x em_get_vital_max_ covers class 5 (em142_shell64_monster_hit_damage_calc 0x1123a3c0, quest_hazard_mudslide_damage_handler 0x1123a480) (was unk00)")]];
            float dmg_mult;
            float unk08 [[comment("(was f_08)")]]; float unk0C [[comment("(was f_0C)")]];
            s32 damage;
            s32 unk14 [[comment("(was i_14)")]]; s32 unk18 [[comment("(was i_18)")]]; s32 unk1C [[comment("(was i_1C)")]];
        }
        (140, 6): { // Transcend gauge
            float unk00 [[comment("(was f_00)")]]; float unk04 [[comment("(was f_04)")]]; float unk08 [[comment("(was f_08)")]]; float unk0C [[comment("(was f_0C)")]];
            s32 gauge_interval [[comment("Transcend gauge tick period in frames (transcend_player_tick)")]];
            s32 gauge_combat_gain [[comment("Gain per tick while a monster targets the player")]];
            s32 gauge_idle_gain [[comment("Gain per tick otherwise (quest, not the online room)")]];
            s32 gauge_max [[comment("Gauge cap, also the activation threshold (transcend_can_activate)")]];
        }
        (140, 29): { // Transcend Hexaflash rate
            float unk00 [[comment("(was f_00)")]]; float unk04 [[comment("(was f_04)")]]; float unk08 [[comment("(was f_08)")]]; float unk0C [[comment("(was f_0C)")]];
            s32 party_rate[4] [[comment("Hexaflash accumulation % for 1-4 players in Transcend (hexa_accumulate_element)")]];
        }
        (140, 30): { // Transcend Hexaflash threshold
            float hexa_damage_rate [[comment("Hexaflash tier damage = hit x decrypted monster HP word +0x6BC x this (hexa_tier_damage_compute 0x113f5330) (was unk00)")]];
            float unk04 [[comment("(was f_04)")]]; float unk08 [[comment("(was f_08)")]]; float unk0C [[comment("(was f_0C)")]];
            s32 hexa_threshold [[comment("Hexaflash element threshold, + a per-monster term (hexa_accumulate_element)")]];
            s32 unk14 [[comment("(was i_14)")]]; s32 unk18 [[comment("(was i_18)")]]; s32 unk1C [[comment("(was i_1C)")]];
        }
        (140, 100 ... 499): { // monster hit frame windows
            float hit_frame [[comment("Frame tested by Monster_IsCurrentFrameInHitboxWindow (em_sdt8c_action_frame_window_ck)")]];
            float unk04 [[comment("(was f_04)")]]; float unk08 [[comment("(was f_08)")]]; float unk0C [[comment("(was f_0C)")]];
            s32 monster_id;
            s32 row_type [[comment("2 = hit frame window row")]];
            s32 act_category;
            s32 act_type;
        }
        (532, 1 ... 0xFFFF): { // TowerGimmick32: maze tower height clamp
            float unk00 [[comment("(was f_00)")]]; float unk04 [[comment("(was f_04)")]]; float unk08 [[comment("(was f_08)")]]; float unk0C [[comment("(was f_0C)")]];
            s32 monster_id [[comment("0 skips the row (em_maze_tower_height_clamp)")]];
            s32 height [[comment("Height above ground the monster is clamped to")]];
            s32 act_category;
            s32 act_type;
        }
        (_, _): {
            float unk00 [[comment("(was f_00)")]];
            float unk04 [[comment("(was f_04)")]]; float unk08 [[comment("(was f_08)")]]; float unk0C [[comment("(was f_0C)")]];
            s32 unk10 [[comment("(was i_10)")]];
            s32 unk14 [[comment("(was i_14)")]]; s32 unk18 [[comment("(was i_18)")]]; s32 unk1C [[comment("(was i_1C)")]];
        }
    }
};
