// was target_kind.hexpat (was target.hexpat)
#pragma once

#include <mhfsdt/utils/index.pat>

/*
    Debug view: isolates the data of one shell owner, TARGET_ID (and weapon_type
    TARGET_SUB if >= 0), and optionally one of its shells (TARGET_ROW) with its
    attack, shell tuning and hit volume group (target_attack / target_shell_tuning /
    target_volume_group, was attack_row / shell_param_row / volume_group, row_a / row_b / row_group).
*/

// Raw descriptor skipped before the target (was DescRaw)
struct SkippedDescriptor { u8 raw[DESCRIPTOR_SIZE]; };
SkippedDescriptor _skip[while(!isTerminator($) &&
                    (std::mem::read_signed($ + 2, 2) != TARGET_ID ||
                     (TARGET_SUB >= 0 && std::mem::read_signed($, 2) != TARGET_SUB)))] @ 0x00 [[hidden]];
ShellOwnerData target @ sizeof(_skip) [[color("FF7043"), name("Selected Owner")]];

// Offsets and counts of the selected owner (were T, T_OK, A_OFF, B_OFF, G_OFF, N_A, N_G, ROW_OK, ROW, ROW_G)
u32 TARGET_OFF = sizeof(_skip);
bool TARGET_FOUND = std::mem::read_signed(TARGET_OFF + 2, 2) == TARGET_ID;
u32 ATTACKS_OFF = rd32(TARGET_OFF + 0x08);
u32 SHELL_TUNING_OFF = rd32(TARGET_OFF + 0x0C);
u32 VOLUME_GROUPS_OFF = rd32(TARGET_OFF + 0x10);
u32 SHELL_COUNT = rd16(TARGET_OFF + 0x04);
u32 VOLUME_GROUP_COUNT = rd16(TARGET_OFF + 0x06);
bool SHELL_OK = TARGET_FOUND && TARGET_ROW >= 0 && TARGET_ROW < SHELL_COUNT && ATTACKS_OFF != 0;
u32 SHELL_ID = SHELL_OK ? TARGET_ROW : 0;
u32 SHELL_VOLUME_GROUP = SHELL_OK ? rd16(ATTACKS_OFF + SHELL_ID * SHELL_ATTACK_SIZE + 0x10) : 0;

#ifdef __DATA_SHELL_ATTACKS
ShellAttack target_attack[SHELL_OK ? 1 : 0] @ (ATTACKS_OFF + SHELL_ID * SHELL_ATTACK_SIZE);
#endif
#ifdef __DATA_SHELL_TUNING
ShellTuning target_shell_tuning[(SHELL_OK && SHELL_TUNING_OFF != 0) ? 1 : 0] @ (SHELL_TUNING_OFF + SHELL_ID * SHELL_TUNING_SIZE);
#endif
#ifdef __DATA_HIT_VOLUMES
HitVolumeGroup target_volume_group[(SHELL_OK && VOLUME_GROUPS_OFF != 0 && SHELL_VOLUME_GROUP < VOLUME_GROUP_COUNT) ? 1 : 0] @ (VOLUME_GROUPS_OFF + SHELL_VOLUME_GROUP * VOLUME_GROUP_SIZE);
#endif
