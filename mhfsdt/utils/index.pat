#pragma once

#include <std/mem.pat>

using FileOffset = u32;

const u32 DESCRIPTOR_SIZE = 0x1C;
const u32 SHELL_ATTACK_SIZE = 0x28;     // ShellAttack (was ATTACK_ROW_SIZE, ROW_A_SIZE)
const u32 SHELL_TUNING_SIZE = 0x10;     // ShellTuning (was SHELL_PARAM_ROW_SIZE, ROW_B_SIZE)
const u32 VOLUME_GROUP_SIZE = 0x20;     // HitVolumeGroup (was GROUP_SLOTS_SIZE)
const u32 OWNER_TUNING_SIZE = 0x20;     // OwnerTuning (was KIND_TUNING_SIZE; KindTuning, PARAM_ROW_SIZE, RECORD_D_SIZE)

fn rd16(u32 p) { return std::mem::read_unsigned(p, 2); };
fn rd32(u32 p) { return std::mem::read_unsigned(p, 4); };

/// Whether the descriptor at o is the 0xFFFF terminator
fn isTerminator(u32 o) { return rd16(o + 2) == 0xFFFF; };

#include <mhfsdt/utils/shell_owners.pat>
