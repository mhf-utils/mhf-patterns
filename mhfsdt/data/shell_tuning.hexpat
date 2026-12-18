// was shell_rows_b.hexpat
#pragma once

#include <mhfsdt/utils/index.pat>

/// Key of the Table B (shell_tuning) entry at addr (was shell_param_key, b_key): (ShellOwner << 16) | shell id
fn shell_tuning_key(u32 addr) {
    u32 o = 0;
    while (!isTerminator(o)) {
        u32 b = rd32(o + 0x0C);
        u32 n = rd16(o + 0x04);
        if (b != 0 && addr >= b && addr < b + n * SHELL_TUNING_SIZE)
            return (rd16(o + 2) << 16) | ((addr - b) / SHELL_TUNING_SIZE);
        o = o + DESCRIPTOR_SIZE;
    }
    return 0xFFFFFFFF;
};

// Tonfa (100) end_on_hit lane, tested by shell_k100_shell_ctrl (was the s32 end_on_hit_flags)
bitfield TonfaShellEndOnHit {
    stays_active : 1 [[comment("(was unkBit0) shell_k100_i 0x11204856: slot +0x158 |= 4 (and 8); the Tonfa move entry of every shell, switchaxe_bin_shell_life_tick 0x101E7460, then holds the hit timers (+0x6A / +0x94 / +0x98) at 30 frames each tick, so the hit stays active until the shell ends otherwise (end_on_hit, owner action). 5 rows (values 1 / 5)")]];
    unkBit1 : 1 [[comment("shell_k100_i 0x1120486C: slot +0x158 |= 2 (and 8), which switchaxe_bin_shell_life_tick treats like stays_active (test 0x158 & 6); no row sets it, and no reader tells slot +0x158 bits 2 and 4 apart for Tonfa shells")]];
    end_on_monster_hit : 1 [[comment("0x4: the shell ends when it hits a monster")]];
    end_on_player_hit  : 1 [[comment("0x8: the shell ends when it hits a player")]];
    padding : 28;
};

// Table B: 0x10 per shell id, parallel to Table A (shell_count rows), bound at
// slot +0x178 by shell_bind_mhfsdt_descriptor; most monster spawners copy it
// to work +0x3C..+0x48. Lanes are per owner; the views below are the proven ones,
// lanes without a traced reader stay unkXX (offset in the entry).
// (was ShellParamRow, ShellRowB)
struct ShellTuning {
    u32 key = shell_tuning_key($);
    u32 owner = key >> 16;
    u32 shell_id = key & 0xFFFF;
    match (owner, shell_id) {
        (142, 23 | 37 | 60): { // Gasurabazura
            s32 fan_radius;
            s32 fan_count;
            s32 fan_arc_deg;
            s32 fan_radius_add;
        }
        (300, 36): { // SharedMonsterShells300
            s32 burst_count;
            s32 burst_frame_start;
            s32 burst_frame_end;
            s32 unk0C [[comment("(was param_0C)")]];
        }
        (300, 40): {
            s32 spawn_distance;
            s32 hit_timer;
            s32 unk08 [[comment("(was param_08)")]];
            s32 unk0C [[comment("(was param_0C)")]];
        }
        (160, 15): { // Keoaruboru
            s32 period_frames;
            s32 hp_drain [[comment("(was unk04, param_04) HP removed from a touched hunter per contact (em160_shell15_hit_player_faint_outside_radius 0x101FE8D0 -> player_damage_faint_try -> try_apply_faint: set_player_hp(-v), faint check); copied to work +0x40 by em160_call_shell")]];
            s32 safe_radius [[comment("(was unk08, param_08) Drain only when the hunter is farther than this from the shell (work +0x44, same callback)")]];
            s32 unk0C [[comment("(was param_0C) Copied to work +0x48 by em160_call_shell; not read by em160_shell15_i / em160_shell15_m / the hit callback")]];
        }
        (160, 46 | 47): {
            s32 period_frames;
            s32 hp_drain [[comment("(was unk04, param_04) HP removed from a touched hunter per contact (em160_shell46_47_hit_player_faint 0x101FE9B0 -> player_damage_faint_try: set_player_hp(-v), faint check); work +0x40")]];
            s32 unk08 [[comment("(was param_08) Zero on every row; not read by the shell 46 / 47 code")]]; s32 unk0C [[comment("(was param_0C) Zero on every row")]];
        }
        (160, 41): {
            s32 ring_count;
            s32 unk04 [[comment("(was param_04)")]]; s32 unk08 [[comment("(was param_08)")]]; s32 unk0C [[comment("(was param_0C)")]];
        }
        (160, 16 ... 18): {
            s32 unk00 [[comment("(was param_00)")]]; s32 unk04 [[comment("(was param_04)")]];
            s32 range_near;
            s32 range_far;
        }
        (160, 45): {
            s32 vel_y;
            s32 vel_z;
            s32 accel_y;
            s32 jitter;
        }
        (160, 48 ... 50): {
            s32 unk00 [[comment("(was param_00)")]]; s32 unk04 [[comment("(was param_04)")]];
            s32 range;
            s32 unk0C [[comment("(was param_0C)")]];
        }
        (170, _): { // Bogabadorumu
            s32 yaw_offset_deg;
            s32 unk04 [[comment("(was param_04)")]]; s32 unk08 [[comment("(was param_08)")]]; s32 unk0C [[comment("(was param_0C)")]];
        }
        (125, 72 ... 80): { // Forokururu
            s32 duration_frames;
            s32 unk04 [[comment("(was param_04)")]]; s32 unk08 [[comment("(was param_08)")]]; s32 unk0C [[comment("(was param_0C)")]];
        }
        (113 | 158 | 161, _): { // Mi-Ru, Voljang, Zenaserisu
            s32 scale_pct;
            s32 unk04 [[comment("(was param_04)")]]; s32 unk08 [[comment("(was param_08)")]]; s32 unk0C [[comment("(was param_0C)")]];
        }
        (300, 5): {
            s32 unk00 [[comment("(was param_00)")]];
            s32 unk04 [[comment("(was param_04)")]]; s32 unk08 [[comment("(was param_08)")]]; s32 unk0C [[comment("(was param_0C)")]];
        }
        (300, 0 ... 4 | 6 ... 35 | 37 ... 39 | 41 ... 0xFFFF): {
            s32 scale_pct;
            s32 unk04 [[comment("(was param_04)")]]; s32 unk08 [[comment("(was param_08)")]]; s32 unk0C [[comment("(was param_0C)")]];
        }
        (100, _): { // Tonfa
            s32 hit_subtype [[comment("3 = not a weapon hit: no sharpness / sword crystal / thunder effects (shell_k100_subtype_weapon_hit_check, melee_hit_shell_is_weapon_hit) (was mode)")]];
            s32 part_gauge_add [[comment("monster +0xCF2[gauge group] (hit_monster_part_gauge_add), x3 when work +0x92 == 1; scaled like the motion value (tonfa_style_hit_value_rate)")]];
            s32 unk08 [[comment("(was param_08) Dead load")]];
            TonfaShellEndOnHit end_on_hit [[comment("When the shell ends (shell_k100_shell_ctrl) (was end_on_hit_flags, hit_flags)")]];
        }
        (106 | 107, _): { // Switch Axe F
            s32 stun_phial_bonus [[comment("(was unk00, param_00) Extra KO (hit +0x89, cap 255) when the Switch Axe F has the Stun phial: shell_k120_sdt_params_get copies the row to the shell work +0x30, read by switchaxe_phial_apply_stun 0x10316120 (phial handler 4; 106 in sword mode via switchaxe_hit_dispatch_phial_apply, 107 via switchaxe_bin_dispatch_phial_apply)")]];
            s32 part_gauge_add [[comment("monster +0xCF2[gauge group] (hit_monster_part_gauge_add); the row is also copied to the shell work (+0x30)")]];
            s32 unk08 [[comment("(was param_08) Zero on every row")]]; s32 unk0C [[comment("(was param_0C) Zero on every row")]];
        }
        (120 | 121, _): { // Magnet Spike
            s32 unk00 [[comment("(was param_00) Zero on every row; copied to the shell work +0x70 (shell_k120_sdt_params_get / shell_k121_sdt_params_get), no reader traced")]];
            s32 part_gauge_add [[comment("monster +0xCF2[gauge group] (hit_monster_part_gauge_add); the row is also copied to the shell work (+0x70)")]];
            s32 unk08 [[comment("(was param_08) Zero on every row")]]; s32 unk0C [[comment("(was param_0C) Zero on every row")]];
        }
        (_, _): {
            s32 unk00 [[comment("(was param_00)")]];
            s32 unk04 [[comment("(was param_04)")]]; s32 unk08 [[comment("(was param_08)")]]; s32 unk0C [[comment("(was param_0C)")]];
        }
    }
};
