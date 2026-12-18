#pragma once

#include <mhfemd/utils/index.pat>

bitfield EmTargetCamFlags {
    ignoreNoTargetActs : 1 [[comment("Skip the no-target act check (target_cam_motion_targetable_ck 0x10030690, from is_monster_targetable)")]];
    unkBits1_2 : 2;
    unkBit3 : 1 [[comment("Set on 2 rows, no reader")]];
    unkBits4_10 : 7;
    unkBit11 : 1 [[comment("Set on 2 rows, no reader")]];
    unkBits12_15 : 4;
};

struct EmNoTargetMotion {
    u8 allowTarget [[comment("Non-zero: targetable even in this state")]];
    u8 actCategory [[comment("Compared with EnemyWork +0x15 actCategory (target_cam_no_target_motion_ck 0x113CC6C0, ms_flight_target_reachable) (was match15)")]];
    u8 actType [[comment("Compared with EnemyWork +0x14 actType, the act number inside the category (was match14)")]];
    u8 pad03;
};

struct EmTargetCamRow {
    EmTargetCamFlags flags [[comment("Was u16 flags")]];
    u16 monsterId [[comment("Row 0 = default row")]];
    s16 aimJoint [[comment("Joint the target camera aims at (was joint)")]];
    s16 aimOffset[3] [[comment("Offset from aimJoint, em_bone_offset_world_pos_get (0x113caea0) (was offset)")]];
    s16 unk0C[3] [[comment("0 everywhere, no reader")]];
    s16 resetKeyHoldFrames [[comment("Row 0 only (gMhfTargetCamera +0xC0). camera_target_reset_key_tap_hold_step (0x1082e2d0) state 1: frames the camera reset key must stay held to count as a hold instead of a tap (6) (was stateFrames1)")]];
    s16 resetKeyCooldownFrames [[comment("Row 0 only. Same function, states 2 / 3: frames counted before the key is read again (5) (was stateFrames2)")]];
    s16 playerResetTurn [[comment("Row 0 only. target_camera_lock_yaw_request (0x113cc030): low byte -> camera state +0x78 when the camera resets to the player's facing (yaw = player +0xA4 + 0x8000); unit open (5) (was cameraParam16)")]];
    s16 targetTurn [[comment("Row 0 only. Same function: low byte -> camera state +0x78 when the camera turns to the locked target's yaw; unit open (5) (was cameraParam18)")]];
    u16 noTargetCount;
    if (noTargetCount != 0 && rd32($) != 0)
        EmNoTargetMotion *noTargetMotions[noTargetCount] : u32;
    else
        u32 noTargetMotionsNone;
};

EmTargetCamRow targetCamTable[counts.targetCamRowCount] @ header.pTargetCamTable [[name("Target Camera Table")]];
