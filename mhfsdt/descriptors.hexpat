#pragma once

#include <mhfsdt/utils/index.pat>

/*
    The file starts directly with the descriptor table (no header), 0x1C bytes
    per entry, ended by an entry whose owner is 0xFFFF. Pointers are only followed
    when the matching __DATA_* module is enabled.

    owner is the ShellOwner written at slot +4 (the weapon / monster code of the
    shell spawners); the shell id at slot +6 is the row in Tables A and B. The loader
    (mhfsdt_bin_load) sorts by (owner, weapon_type) and mhfsdt_find_descriptor_by_id
    binary-searches owner only: weapon_type is ignored, except for BowgunAmmo (6,
    offset_get / gunner_shot_hitbox_init: weapon_type = WeaponType 1 HBG / 5 LBG).
    Tables: A = attacks, B = shell_tuning, D = owner_tuning.
*/

// Secondary key of a descriptor: the bowgun weapon type of the BowgunAmmo (6) tables (was the raw sub_id value)
enum BowgunWeaponType : s16 {
    None        = 0, // every other owner: ignored by the lookup
    HeavyBowgun = 1,
    LightBowgun = 5
};

// Data of one shell owner (its attack, tuning and hit volume tables), found by mhfsdt_find_descriptor_by_id (was ShellKindDescriptor, Descriptor)
struct ShellOwnerData {
    BowgunWeaponType weapon_type [[comment("BowgunAmmo (6) only: ammo table of the Heavy (1) or Light (5) Bowgun, picked by offset_get / gunner_shot_hitbox_init (was sub_id)")]];
    ShellOwner owner [[color("FF7043"), comment("Weapon / monster code that owns these shells (slot +4), the key of mhfsdt_find_descriptor_by_id (was kind, id)")]];
    u16 shell_count [[comment("Entries of attacks and shell_tuning (row = shell id, slot +6); bound of the Table A row getter 0x10AFD0C0 (was count_a)")]];
    u16 volume_group_count [[comment("Hit volume groups; bounds attacks[].volume_group in 0x10AFD0C0 (was count_groups)")]];
#ifdef __DATA_SHELL_ATTACKS
    if (rd32($) != 0) ShellAttack *attacks[shell_count] : FileOffset [[comment("Table A: hit row per shell id, copied to hit +0x68 (HitboxEntry_CopyPassive; same format as the DLL attack tables of shell_setup_from_tables) (was attack_rows, table_a)")]]; else FileOffset attacks [[comment("Table A: hit row per shell id, copied to hit +0x68 (HitboxEntry_CopyPassive; same format as the DLL attack tables of shell_setup_from_tables) (was attack_rows, table_a)")]];
#endif
#ifndef __DATA_SHELL_ATTACKS
    FileOffset attacks [[comment("Table A: hit row per shell id, copied to hit +0x68 (HitboxEntry_CopyPassive; same format as the DLL attack tables of shell_setup_from_tables) (was attack_rows, table_a)")]];
#endif
#ifdef __DATA_SHELL_TUNING
    if (rd32($) != 0) ShellTuning *shell_tuning[shell_count] : FileOffset [[comment("Table B: per-owner shell tuning by shell id, bound at slot +0x178 (shell_bind_mhfsdt_descriptor) (was shell_param_rows, table_b)")]]; else FileOffset shell_tuning [[comment("Table B: per-owner shell tuning by shell id, bound at slot +0x178 (shell_bind_mhfsdt_descriptor) (was shell_param_rows, table_b)")]];
#endif
#ifndef __DATA_SHELL_TUNING
    FileOffset shell_tuning [[comment("Table B: per-owner shell tuning by shell id, bound at slot +0x178 (shell_bind_mhfsdt_descriptor) (was shell_param_rows, table_b)")]];
#endif
#ifdef __DATA_HIT_VOLUMES
    if (rd32($) != 0) HitVolumeGroup *volume_groups[volume_group_count] : FileOffset [[comment("Hit volume groups picked by attacks[].volume_group; default_volumes becomes hit +0xA0 (was groups)")]]; else FileOffset volume_groups [[comment("Hit volume groups picked by attacks[].volume_group; default_volumes becomes hit +0xA0 (was groups)")]];
#endif
#ifndef __DATA_HIT_VOLUMES
    FileOffset volume_groups [[comment("Hit volume groups picked by attacks[].volume_group; default_volumes becomes hit +0xA0 (was groups)")]];
#endif
#ifdef __DATA_OWNER_TUNING
    if (rd32($) != 0) OwnerTuning *owner_tuning[rd32(addressof(weapon_type) + 0x18)] : FileOffset [[comment("Table D: per-owner tuning values, read by the owner's code with a constant row number (fallback mhfdat_param_table_row_fallback 0x11880F08) (was kind_tuning, param_rows, table_d)")]]; else FileOffset owner_tuning [[comment("Table D: per-owner tuning values, read by the owner's code with a constant row number (fallback mhfdat_param_table_row_fallback 0x11880F08) (was kind_tuning, param_rows, table_d)")]];
#endif
#ifndef __DATA_OWNER_TUNING
    FileOffset owner_tuning [[comment("Table D: per-owner tuning values, read by the owner's code with a constant row number (fallback mhfdat_param_table_row_fallback 0x11880F08) (was kind_tuning, param_rows, table_d)")]];
#endif
    u32 owner_tuning_count [[comment("Rows of owner_tuning; a row >= this reads mhfdat_param_table_row_fallback (was kind_tuning_count, param_row_count, count_d)")]];
} [[format("desc_fmt")]];

ShellOwnerData owners[while(!isTerminator($))] @ 0x00 [[name("Shell Owners")]]; // (was descriptors)
BowgunWeaponType terminator_weapon_type @ sizeof(owners) [[comment("(was terminator_sub_id)")]];
u16 terminator_owner @ (sizeof(owners) + 2) [[color("E53935"), comment("0xFFFF (was terminator_kind, terminator_id)")]];
