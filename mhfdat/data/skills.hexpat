#pragma once

/**
	Skills: the skill tree (points -> active skill), what each active skill
	does, and the values of a few skills kept in their own tables.
	Layouts from ezemania2/mhf-file-editor; counts, ends and values checked on
	the ZZ JP and EN files (213 trees, 382 effect rows, 28 vampirism rows; the
	tables end at zero padding). Active skill ids are those of mhfpac.bin.
*/

#include <std/core.pat>
#include <std/mem.pat>
#include <mhfdat/utils/index.pat>

// =======================
// Skill tree (header 0xEC): ends at a tree id of -1
// =======================

struct SkillTreeLevel {
    s16 points;
    u16 skill               [[comment("Active skill id (mhfpac)")]];
};

// skill_tree_points_to_active_skill: the first 3 levels are the negative side
// (points <= their points), the last 5 the positive one (points >= theirs); a
// tree with fewer repeats a level. Tree 0xA1 (Strong Attack+1 .. +6, skills
// 408-412 and 524) is only tested on the positive side, from level 7 down to
// level 0, so its level 2 (10 points) is a positive level.
struct SkillTree {
    u16 tree;
    SkillTreeLevel levels[8];
} [[name(std::format("Tree {}", tree))]];

SkillTree skillTree[while(std::mem::read_signed($, 2) != -1)]
    @ header.ptrs.skillTree
    [[name("Skill Tree")]];

// =======================
// Effects of the active skills (header 0x594), u16 count at +2 of the block
// header 0x988 points to. The client indexes them by skill id (ids below
// 0x217): the rows of a skill must follow each other.
// =======================

struct SkillEffect {
    u16 skill               [[comment("Active skill id (mhfpac); read as a u16 (skill_effect_build_owner_index, skill_cargo_row_grants)")]];
    padding[2];
    u32 rowAction [[comment("skill_cargo_row_grants: 1 grant targetId, 2 / 3 / 4 grant it when at most 1 / 2 / 3 skills are equipped, 5 leaf effect (skill_effect_find_leaf_row), 6 disable targetId (skill_effect_collect_disables) (was type; docs/reverse/skill_cargo.md)")]];
    u32 targetId [[comment("Granted skill id (rowAction 1-4), leaf effect id (5) or disabled skill id (6) (was effect)")]];
    s32 leafValue [[comment("Leaf field 0 (skill_effect_get_leaf_field(0)); 0 on grant rows (was value)")]];
    s32 min;
    s32 max;
    u32 unused;
} [[name(std::format("Skill {}", skill))]];

SkillEffect skillEffects[std::mem::read_unsigned(header.ptrs.skillCounts + 2, 2)]
    @ header.ptrs.skillEffects
    [[name("Skill Effects")]];

// =======================
// Vampirism (header 0x7A0): row = weapon class * 2 + tier, u16 count at +4 of
// the block header 0x988 points to
// =======================

struct VampirismRow {
    u8 heal                 [[comment("Percent")]];
    u8 chance               [[comment("Percent")]];
};

VampirismRow vampirism[std::mem::read_unsigned(header.ptrs.skillCounts + 4, 2)]
    @ header.ptrs.vampirism
    [[name("Vampirism")]];

// =======================
// Adaptation (header 0x7A4): one row per weapon class (PlayerWork +0x03, 14
// classes; zero bytes after them). change_attribute (Wii U twin, slot 0x7A0)
// returns byte [class x 3 + tier] x 0.01, or 1.0 when no tier applies; the
// first test that passes gives the tier.
// =======================

struct AdaptationRates {
    u8 adaptation1 [[comment("Percent, Adaptation+1 (skill 0x1CE)")]];
    u8 adaptation2 [[comment("Percent, Adaptation+2 (skill 0x1CF)")]];
    u8 zenith [[comment("Percent, Zenith effect 0x15 (skill_is_granted_by_equipped_gear), tested first")]];
};

AdaptationRates adaptationRates[14] @ header.ptrs.adaptationRates [[name("Adaptation Rates")]];

// =======================
// Crit Conversion (skills 0x1F3 / 0x1F4), Stylish Assault (0x1F6) and Ice Age
// (0x1F8), header 0xA1C. Tables "by class" have one u16 per weapon class
// (player +0x03). Ice Age state (skill_ice_age_state_block_for_entity): +8
// gauge, +0xA decay timer, +0xC hit timer, +0xE level.
// =======================

struct CritConversion {
    u16 rate[2] [[comment("skill_crit_conversion_apply_attack_bonus: attack + rate x 0.001 x sqrt(affinity - 100) when affinity > 100; [0] skill 0x1F3 (or active_feature_gs_effect3_ck), [1] skill 0x1F4")]];
    u16 affinity[2] [[comment("weapon_total_affinity_percent: affinity added, [0] skill 0x1F3, [1] skill 0x1F4")]];
    u16 iceAgeHitFrames [[comment("FUN_101C2D50 (Ice Age hit, on_hit_effects_dispatch): Ice Age state +0xC = it + zenith_ice_age_frames_add")]];
    u16 iceAgeDecayInterval [[comment("FUN_101C2D50 / FUN_101C2640: reload of the decay timer (state +0xA)")]];
    u16 iceAgeGaugeDecay [[comment("FUN_101C2640: taken from the gauge when the decay timer is 0")]];
    u16 iceAgeDamageInterval [[comment("FUN_101C31A0: FUN_101C30B0 deals Ice Age damage when the counter 0x1ED78564 is a multiple of it")]];
    u16 unk10 [[comment("No reader; 90 on the 3 files")]];
    u16 iceAgeGaugeRangeCount [[comment("u16 count of iceAgeGaugeRanges; the last value is the gauge cap (FUN_101C2CC0)")]];
    u16 iceAgeLevelCount [[comment("levels 0 .. it - 1 (FUN_101C2ED0, FUN_101C2F40)")]];
    padding[2];
    u16 *stylishAssaultTimerByClass[14] : u32 [[comment("skill_stylish_assault_stack_update: Stylish Assault timer (SkillWork +0x54C)")]];
    u16 *stylishAssaultAttackByClass[14] : u32 [[comment("zenith_stylish_assault_attack_add: attack added while that timer runs (FUN_101C2180)")]];
    u16 *iceAgeGaugeGainByClass[14] : u32 [[comment("FUN_101C2D50: gauge added by an Ice Age hit")]];
    u16 *iceAgeGaugeRanges[iceAgeGaugeRangeCount] : u32 [[comment("{min, max} gauge of levels 1 .. iceAgeLevelCount - 1: FUN_101C2ED0 gives the level of a gauge, FUN_101C2F40 sets the gauge of a new level to the middle of its range")]];
    u16 *iceAgeAuraValueByLevel[iceAgeLevelCount] : u32 [[comment("skill_ice_age_aura_object_update: x 0.001 into the aura object +0xEC (float)")]];
    u16 *iceAgeDamagePermilleByLevel[iceAgeLevelCount] : u32 [[comment("FUN_101C2FA0: damage = it x 0.001 x weapon_equip_preview_calculate_damage / (weapon class row +0xC of 0x65C x 0.01), at least 1")]];
};

CritConversion critConversion @ header.ptrs.critConversion [[name("Crit Conversion")]];

// =======================
// Rush (skill 516): the gauge thresholds at +0x64 of the block header 0x648
// points to; Rush UP's stage 3 behind the pointer at +4 of the cell header
// 0xB94 points to
// =======================

s32 rushThresholds[2] @ header.ptrs.playerConstants + 0x64 [[name("Rush Gauge Thresholds"), comment("[1] (+0x68) is also the Rush gauge cap (player_rush_gauge_add, skill_work.md)")]];

// Other constants of the header 0x648 block whose readers are known
s16 itemAttackMedicineValue @ header.ptrs.playerConstants + 0x00 [[name("Attack Medicine Value"), comment("Attack Medicine (item 0x25F5) floors the item attack with it (item_buffs_and_heals.md)")]];
s16 itemDefenseMedicineValue @ header.ptrs.playerConstants + 0x04 [[name("Defense Medicine Value"), comment("Defense Medicine (item 0x25F6): same use, word at +4 (item_buffs_and_heals.md)")]];
s16 itemHealthMedicineValue @ header.ptrs.playerConstants + 0x06 [[name("Health Medicine Value"), comment("Health Medicine (item 0x25F8): max HP raised and current HP healed by it (item_buffs_and_heals.md)")]];
s16 itemStaminaMedicineValue @ header.ptrs.playerConstants + 0x08 [[name("Stamina Medicine Value"), comment("Stamina Medicine (item 0x25F9): stamina amount (item_buffs_and_heals.md)")]];
s32 towerRankMax @ header.ptrs.playerConstants + 0x0C [[name("Tower Rank Max"), comment("Tower quest result: rank-up flag 2 once the new TR reaches it (999; tower.md)")]];
s32 towerRankPointsMax @ header.ptrs.playerConstants + 0x10 [[name("Tower Rank Points Max"), comment("Tower quest result: new TRP = min(TRP + gain, it) (tower.md)")]];
u16 towerTimeBonusSeconds @ header.ptrs.playerConstants + 0x18 [[name("Tower Time Bonus Seconds"), comment("Tower quest result time bonus: (timeLimit - elapsed frames) / it / 30 x towerTimeBonusPoints; 60 / 10 = 10 TRP per remaining minute (tower.md)")]];
u16 towerTimeBonusPoints @ header.ptrs.playerConstants + 0x1A [[name("Tower Time Bonus Points")]];
s16 towerDownedWaitFrames @ header.ptrs.playerConstants + 0x26 [[name("Tower Downed Wait Frames"), comment("player_cat3_tower_downed_wait_update (0x10A4C5F0): seeds SkillWork +0x30 (rescue wait), warp when it runs out (skill_work.md)")]];
s16 towerDownedGiveUpDelay @ header.ptrs.playerConstants + 0x28 [[name("Tower Downed Give-up Delay"), comment("Same function: seeds SkillWork +0x32; the give-up input works once it runs out (skill_work.md)")]];
u8 gunnerAmmoSaveStreakThresholds[2] @ header.ptrs.playerConstants + 0x53 [[name("Gunner Ammo Save Streak Thresholds"), comment("gunner_ammo_save_roll (0x102EEF00): pity thresholds of the proc counter PlayerWork +0xE11 (player_work_fields.md)")]];

struct RushUpStage3 {
    s16 bonus;
    padding[2];
    s32 threshold;
    float timer;
};

RushUpStage3 rushUpStage3 @ std::mem::read_unsigned(header.ptrs.skillCells + 4, 4) [[name("Rush UP Stage 3")]];

// =======================
// Obscurity (skill 514, header 0xAA0) and Obscurity UP, its Zenith version
// (header 0xB78): values per weapon class. Obscurity UP's stack values hold
// the attack of each stack of each class, one class after the other (as many
// as its most stacks); the most stacks add up to 48 on ZZ, the room the list
// has. The Obscurity block also holds the Switch Axe F guard sigil (0x61,
// value 2): a wider guard angle, and a heal of the guarded damage x 0.001
// with a minimum; and the Tonfa sigil 0x5E value 2 gauge drain rate.
// =======================

struct PerClass {
    s16 values[14];
};

struct Obscurity {
    PerClass *attackPerStack : u32;
    PerClass *maxStacks : u32;
    s16 stackDelay;
    s16 tonfaSigilGaugeDrainPermille [[comment("FUN_11326240 (Tonfa, class 11; FUN_113266D0 / FUN_11326930 / FUN_11326DF0 by style pw +0xD42, from player_entity_tick_hp_regen): gauge (+0x1F4) drain per tick x it / 1000 with weapon_sigil_has_value(0x5E, 2); 1000 = unchanged")]];
    u16 safGuardAngleBonus;
    s16 safGuardHealPermille;
    s16 safGuardHealMin;
    padding[2];
};

Obscurity obscurity @ header.ptrs.obscurity [[name("Obscurity")]];

fn sumOfMaxStacks(u32 at) {
    s32 total = 0;
    u32 i = 0;
    while (i < 14) {
        total += std::mem::read_signed(at + i * 2, 2);
        i += 1;
    }
    return total;
};

s16 obscurityUpStackValues[sumOfMaxStacks(std::mem::read_unsigned(header.ptrs.obscurityUp + 4, 4))]
    @ std::mem::read_unsigned(header.ptrs.obscurityUp, 4)
    [[name("Obscurity UP Stack Values")]];
PerClass obscurityUpMaxStacks @ std::mem::read_unsigned(header.ptrs.obscurityUp + 4, 4) [[name("Obscurity UP Max Stacks")]];
PerClass obscurityUpSharpness @ std::mem::read_unsigned(header.ptrs.obscurityUp + 8, 4) [[name("Obscurity UP Sharpness")]];
PerClass obscurityUpSharpnessAlt @ std::mem::read_unsigned(header.ptrs.obscurityUp + 12, 4) [[name("Obscurity UP Sharpness (alt)")]];

// =======================
// Furious (skill 529): behind the pointer at +0 of the cell header 0xB94
// points to. The bonuses of stages 1 to 3, the gauge thresholds of stages 0
// to 3 (the last is the cap), the attack gauge scale per weapon class and
// what an evade or a guard adds (3 tables, picked by the caller).
// =======================

struct FuriousStagesI16 {
    s16 stages[3];
};

struct FuriousStagesF32 {
    float stages[3];
};

struct FuriousThresholds {
    s32 stages[4];
};

struct Furious {
    FuriousStagesI16 *attack : u32;
    FuriousStagesI16 *affinity : u32 [[comment("Percent")]];
    FuriousStagesF32 *elementMultiplier : u32;
    FuriousStagesF32 *statusMultiplier : u32;
    FuriousThresholds *attackGaugeThresholds : u32;
    FuriousThresholds *evadeGuardGaugeThresholds : u32;
    PerClass *attackGaugeScale : u32;
    PerClass *evadeGuardGain0 : u32;
    PerClass *evadeGuardGain1 : u32;
    PerClass *evadeGuardGain2 : u32;
    float *shellGaugeDivisors[std::mem::read_unsigned(header.ptrs.important_nums + 0x25C, 2) / 3] : u32 [[comment("skill_furious_scale_attack_gauge_by_weapon: a hit of kind 0x26 (hit +4) divides its attack gauge gain by [byte +0x41 of the block hit +0x1C points to, capped at numGunlanceShells / 3 - 1]")]];
    s16 maxStage;
    s16 stageDownMinDamage [[comment("Monster_ApplyDamageToPlayer: an unguarded monster hit with attack +0x6E == 1 lowers the stage (skill_furious_hit_stage_down) only when its damage (+0x6C) is above it")]];
    s16 attackGaugeDrain [[comment("skill_furious_update_tick: taken from the attack gauge each tick while the entity at quest work +0x9C has +0xC7A set and the same +0x7F8 as the player; floor 0, cap attackGaugeThresholds[maxStage]")]];
    s16 evadeGuardGaugeDrain [[comment("same, evade / guard gauge (cap evadeGuardGaugeThresholds[maxStage])")]];
    s32 bowgunAttackGaugeMinGain [[comment("skill_furious_add_attack_gauge: a hit by a Heavy or Light Bowgun (weapon class 1 / 5) adds at least this to the attack gauge")]];
};

Furious furious @ std::mem::read_unsigned(header.ptrs.skillCells, 4) [[name("Furious")]];

// =======================
// Rest of the cell block header 0xB94 points to: +8 Ceaseless's Zenith
// effect 0x1B, +0xC / +0x10 hitstop overrides of hit kind 0x78, +0x14 the
// Sword God+3 sharpen timer
// =======================

struct CeaselessZenith {
    s16 levelCount;
    padding[2];
    s16 *thresholdsByClass[levelCount * 14] : u32 [[comment("[weapon class x levelCount + level]: ceaseless_zenith_level_get gives the level (thresholds <= the SkillWork +0x578 hit counter, minus 1); weapon_slot_clear_state_on_hit raises the counter up to the last one")]];
    u16 *affinityByLevel[levelCount] : u32 [[comment("ceaseless_zenith_affinity_get -> weapon_element_status_affinity_value: affinity added")]];
    float *critMultiplierAddByLevel[levelCount] : u32 [[comment("player_critical_hit_damage_multiplier: added to the critical hit multiplier")]];
};

CeaselessZenith ceaselessZenith @ std::mem::read_unsigned(header.ptrs.skillCells + 8, 4) [[name("Ceaseless Zenith")]];

struct HitstopOverride {
    s16 subId [[comment("hit +6, linear search in hitstop_override_find")]];
    u8 hitstopFrames [[comment("replaces weapon_melee_hitstop_reduction_get")]];
    u8 fencingHitstopFrames [[comment("replaces fencing_hitstop_frames_get; used when hit +0x15C bit 0x4000 is set")]];
};

s32 hitstopOverrideCount @ header.ptrs.skillCells + 0x10 [[name("Hitstop Override Count")]];
HitstopOverride hitstopOverrides[hitstopOverrideCount] @ std::mem::read_unsigned(header.ptrs.skillCells + 0xC, 4) [[name("Hitstop Overrides (hit kind 0x78)")]];
float swordGod3SharpenTimer @ header.ptrs.skillCells + 0x14 [[name("Sword God+3 Sharpen Timer"), comment("weapon_sharpen_action_restore_sharpness with skill 0x20D: copied to SkillWork +0x67C")]];

// Skill bonus values (header 0xAA4). "Zenith effect N" = the player has a
// zenith skill whose mhfdat 0xAB0 rows hold effect type N
// (skill_is_granted_by_equipped_gear). Frames are at 30 per second.
struct SkillBonusValues {
	u16 *vampirismAttackGain[14] : u32 [[comment("Vampirism proc: attack added per weapon class (skill_vampirism_apply_attack_buff)")]];
	s16 vampirismAttackCap [[comment("cap of that attack stack (signed compares in skill_vampirism_apply_attack_buff / _play_proc_fx); the proc effect turns red at it")]];
	u16 incitementAttack [[comment("Incitement (skill 0x1D7) active, SkillWork +0x684 flag 0x1000: attack added (skill_incitement_attack_add, from player_recalc_attack_power_full)")]];
	s16 critConversionUp1Scale [[comment("zenith effect 7 (C. Conversion Up+1): x 0.001 x sqrt(affinity) attack")]];
	s16 critConversionUp2Scale [[comment("zenith effect 8 (C. Conversion Up+2)")]];
	u16 stylishAssaultUp1AttackPerStack [[comment("zenith effect 9 (S. Assault Up+1): attack per stack above the first")]];
	u8  stylishAssaultUp1StackLimit [[comment("zenith effect 9: stacks cap at this + 1 (byte read, skill_stylish_assault_stack_update)")]];
	u8  unk0F [[comment("no reader")]];
	u16 stylishAssaultUp2AttackPerStack [[comment("zenith effect 10 (S. Assault Up+2)")]];
	u8  stylishAssaultUp2StackLimit [[comment("zenith effect 10: stacks cap at this + 1 (byte read)")]];
	u8  unk13 [[comment("no reader")]];
	s16 dissolverUpThresholdCut [[comment("zenith effect 11 (Dissolver Up): lowers the elemental exploit threshold (player unique param +0x10)")]];
	u16 thunderCladUp1Frames [[comment("zenith effect 12 (Thunder Clad Up+1): frames added")]];
	u16 thunderCladUp2Frames [[comment("zenith effect 13 (Thunder Clad Up+2)")]];
	u16 iceAgeUp1Frames [[comment("zenith effect 14 (Ice Age Up): frames added")]];
	u16 iceAgeUp2Frames [[comment("zenith effect 15 (Ice Age Up, second)")]];
	u8  vampirismUpHealChance [[comment("zenith effect 16 (Vampirism Up+1 / +2): heal chance percent added (skill_absorption)")]];
	padding[1];
	float safChargeMoveScale [[comment("SAF sigil 0x61 value 3: root motion scale while charging (motions 0x5D1, 0x428)")]];
};

SkillBonusValues skillBonusValues @ header.ptrs.skillBonusValues [[name("Skill Bonus Values")]];

// Header 0xB88: two pointers. The first goes to the Spacing gauge parameters
// (skill_spacing_accumulate_gauge, FUN_101C5300, FUN_101C5680, FUN_101C5900;
// nested pointer tables, not typed yet). The second to 4 values:
// - soulAttack: attack added with zenith effect 26 (Soul Up) and Red Soul
//   (skill 0x1CA), or with render slot status bit 0x800000
//   (player_recalc_attack_power_basic / _full);
// - soulDefense: defense added with Blue Soul (skill 0x1CB)
//   (player_recalc_defense_value_basic / _full);
// - autoRecoverySeconds: with render slot status bit 0x400000, the auto
//   recovery timer is set to this x 30 frames (player_entity_tick_hp_regen);
// - soulShareRange: FUN_101C5B70 (from skill_red_blue_soul_broadcast_activation
//   and network_packet_handler) gives the soul effect to another player in the
//   same stage when the distance to the soul user x 0.01 is below it.
struct SoulValues {
	s16 soulAttack;
	s16 soulDefense;
	s16 autoRecoverySeconds;
	s16 soulShareRange;
};

struct SpacingAndSoulValues {
	u32 spacingParams;
	SoulValues *soulValues : u32;
};

SpacingAndSoulValues spacingAndSoulValues @ header.ptrs.spacingAndSoulValues [[name("Spacing And Soul Values")]];

// Header 0x9B0: parameters of skills 0x1EE-0x1F1 (Thunder Clad, Status
// Pursuit, Drawing Arts+1 / +2). Tables "by class" have one u16 per weapon
// class (player +0x03). Skill id lists end on 0x217.
// - Thunder Clad: the gauge (SkillWork +0x544) fills on hits (hitGain x
//   FUN_10A66980, on_hit_effects_dispatch), when a hit is evaded (evadeGain,
//   hit iframe flag 0x08, skill_thunder_clad_evade_gain), and while the
//   player moves outside the listed actions
//   (moveGain, skill_thunder_clad_move_gain); at gaugeMax it activates (flag 4) for
//   durationSeconds x 30 frames plus the zenith frames
//   (zenith_thunder_clad_frames_add). While active: the attack reach bonus is
//   at least activeReachBonus (player_drawn_move_speed_bonus_max), the listed
//   skills count as active (player_buff_id_is_active), and each hit adds
//   statusGaugeAdd to the three status gauges (skill 0x1EE branch of
//   player_trigger_status_pursuit_effect).
// - Drawing Arts+1 / +2 (SkillWork +0x684 flags 1 / 2, set on weapon draw):
//   the listed skills count as active; the query byte +0x12 picks list A or B.
// - Status Pursuit (skill 0x1EF; hit status bits as in mhfsdt StatusMask:
//   0x1 sleep, 0x2 poison, 0x4 paralysis): bonus damage = (add + the hit's
//   status value) x rate / 1000 for a poison hit on a monster with +0x890 > 0,
//   or a paralysis hit on a monster with +0x828 = 4
//   (skill_status_pursuit_bonus_damage); a sleep hit on a monster with +0x828
//   = 2 adds gaugeAdd to the three status gauges
//   (player_trigger_status_pursuit_effect).
struct ThunderCladActionPair {
	u8 playerByte15;
	u8 playerByte14;
};

struct ThunderCladExcludedActions {
	ThunderCladActionPair pairs[while(std::mem::read_signed($, 1) != -1)];
	s8 end;
};

struct ThunderCladParams {
	float activeReachBonus;
	s32 gaugeMax;
	u16 durationSeconds;
	u16 statusGaugeAdd;
	ThunderCladExcludedActions *excludedActions : u32;
	u16 *hitGainByClass[14] : u32;
	u16 *evadeGainByClass[14] : u32;
	u16 *moveGainByClass[14] : u32;
};

struct SkillIdList {
	u16 skills[while(std::mem::read_unsigned($, 2) != 0x217)];
	u16 end;
};

struct ThunderCladPursuitDrawingArts {
	ThunderCladParams *thunderClad : u32;
	SkillIdList *thunderCladSkills : u32;
	SkillIdList *drawingArts1SkillsA : u32;
	SkillIdList *drawingArts1SkillsB : u32;
	SkillIdList *drawingArts2SkillsA : u32;
	SkillIdList *drawingArts2SkillsB : u32;
	u16 *statusPursuitPoisonAddByClass[14] : u32;
	u16 *statusPursuitParalysisAddByClass[14] : u32;
	u16 *statusPursuitGaugeAddByClass[14] : u32;
	u16 *statusPursuitPoisonRateByClass[14] : u32;
	u16 *statusPursuitParalysisRateByClass[14] : u32;
};

ThunderCladPursuitDrawingArts thunderCladPursuitDrawingArts @ header.ptrs.thunderCladPursuitDrawingArts [[name("Thunder Clad, Status Pursuit, Drawing Arts")]];

// Header 0xB90 (Otya unkB90): ten counts (u16), then ten pointers in the
// same order: a table of 83 s16 constants and nine id lists, all read by
// Magnet Spike (weapon class 13) code: MS action handlers (0x1032xxxx-
// 0x1033xxxx, ms_handler_table_a 0x11926B40), the MS skill work block
// (gSkillWorks + 0x1C0) and the Magnet Spike shells (kinds 120 / 121). "MS
// mode" = SkillWork +0x224 (0 / 1); "MS gauge" = SkillWork +0x23A. Each
// value names the code that reads it. The lists end on 0xC9 (201) or their
// count; actions are the player's +0x14 when +0x15 = 1.
struct MsEvadeDistance {
	s16 extraDistance;
	s16 startFrame;
	s16 endFrame;
};

struct MagnetSpikeValues {
	s16 msEvent12CameraShake0 [[comment("[0] MS event 12 (ms_event12_camera_shake, ms_handler_table_a +0x30): camera_shake_request kind when the event argument is not 1 or 2")]];
	s16 msEvent12CameraShake1 [[comment("[1] same, argument 1")]];
	s16 msEvent12CameraShake2 [[comment("[2] same, argument 2")]];
	s16 msSteerYawStepMode0 [[comment("[3] ms_dash_update, MS mode 0: max yaw step per frame when turning toward the input (FUN_10A697F0)")]];
	s16 msSteerDelayFramesMode0 [[comment("[4] mode 0: no turn while the SkillWork +0x4 counter is below it")]];
	s16 msSteerDeadZoneMode0 [[comment("[5] mode 0: dead zone, converted to yaw units")]];
	s16 msSteerYawStepMode1 [[comment("[6] same as msSteerYawStepMode0, MS mode 1")]];
	s16 msSteerDelayFramesMode1 [[comment("[7] mode 1")]];
	s16 msSteerDeadZoneMode1 [[comment("[8] mode 1")]];
	s16 msEvasionPlus1Frames [[comment("[9] Evasion+1 (0xB1) or Starving Wolf+1 (0xFB): MS dodge invulnerability frames added (player_dodge_invuln_frames_from_evasion_skill, from ms_ev_iframes_raise_evasion)")]];
	s16 msEvasionPlus2Frames [[comment("[10] Evasion+2 (0xB2) or Starving Wolf+2 (0xFC)")]];
	s16 msAimYawStepDefault [[comment("[11] ms_aim_yaw_step_toward_target: yaw step toward the target when the action has no cap in msAimYawCaps")]];
	s16 msMotionWindowStart [[comment("[12] FUN_1032B550: MS motions 0xCE / 0xD1 return 1 before this frame (+0x31C) or after msMotionWindowEnd")]];
	s16 msMotionWindowEnd [[comment("[13] motions 0xD7, 0x119, 0x11A, 0x120, 0x121 return 1 before it")]];
	s16 magnetNetShellLifetime [[comment("[14] ms_magnet_tag_attach (Monster_NetSync_PacketRecv): lifetime of the record of the kind 121 shell spawned for a net-synced monster not in magnetNetShellExcludedMonsters")]];
	s16 msTargetMaxAngle [[comment("[15] find_nearest_valid_target (MS callers): max angle in degrees between the facing and the target")]];
	s16 magnetShellSpeed [[comment("[16] kind 121 (Magnet Spike) shell callbacks: ms_magnet_shell_launch multiplies the launch velocity by it, FUN_101E9070 compares distance steps with it")]];
	s16 msGaugeMax [[comment("[17] MS gauge (SkillWork +0x23A) maximum (magnetspike_gauge_regen_tick, FUN_1033BEC0)")]];
	s16 msGaugeResetValue [[comment("[18] value the MS gauge is reset to (weapon_slot_record_reset_to_sentinel_defaults, FUN_1033B9C0)")]];
	s16 msGaugeUnitCost [[comment("[19] gauge spent per unit (magnetspike_gauge_spend_units, msActionGaugeCost units); an action needs gauge >= it (magnetspike_gauge_has)")]];
	s16 msGaugeRegen [[comment("[20] gauge added every msGaugeRegenIntervalFrames (magnetspike_gauge_regen_tick)")]];
	s16 msGaugeRegenIntervalFrames [[comment("[21] frames between two gauge regen steps")]];
	s16 msCameraBlendStep [[comment("[22] camera_main_update: MS camera blend counter step per frame (camera_add_clamped_counter)")]];
	s16 msCameraBlendFrames [[comment("[23] length of that blend (counter / it)")]];
	s16 msCameraPresetAct60 [[comment("[24] MS acts 0x60 / 0x63 with skill blob flag 0x10: camera preset value (FUN_1033A3F0 return, camera +0x3F8)")]];
	s16 msCameraOffsetAct60 [[comment("[25] same acts: camera offset z (FUN_1033A530 -> FUN_1081FB00)")]];
	s16 msCameraPresetAct69 [[comment("[26] MS acts 0x69 / 0x9D in frames [msCameraAct69StartFrame - 2, msCameraAct69EndFrame): camera preset value")]];
	s16 msCameraOffsetAct69 [[comment("[27] same window: camera offset z")]];
	s16 msCameraAct69StartFrame [[comment("[28] start of that window (also forces camera preset override mode 2, FUN_1033A6B0)")]];
	s16 msCameraAct69EndFrame [[comment("[29] end of that window")]];
	s16 msChargeFramesA [[comment("[30] magnetspike_charge_frames: charge frames of charge types 0 and 2 (Focus applies: weapon_charge_time_apply_focus_multiplier)")]];
	s16 msChargeExtraFramesA [[comment("[31] frames added to type 2 after Focus")]];
	s16 msChargeLevelAfterHold [[comment("[32] ms_action_tick: charge level (+0xB28) set when acts 0x12-0x16, 0x34, 0x84, 0x85, 0x8F are held past the charge frames")]];
	s16 msChargeFramesB [[comment("[33] charge frames of charge types 3 and 5 (Focus applies)")]];
	s16 msChargeExtraFramesB [[comment("[34] frames added to type 5 after Focus")]];
	s16 msChargeLevelAfterHoldAct22 [[comment("[35] charge level set when act 0x22 is held past the charge frames")]];
	s16 msAirborneHeight [[comment("[36] ms_pred_airborne: height above the ground at which the player counts as airborne (returns 2)")]];
	s16 msGaugeHitGain [[comment("[37] kind 120 / 121 hit on a monster: MS gauge += it x hit value / 100 x the Focus / Distraction percent / 100 (magnetspike_gauge_hit_gain)")]];
	s16 magnetHitFactor [[comment("[38] kind 120 / 121 hits: hit value x it / 100 goes to the monster magnet stock (magnet_hit_value_add)")]];
	s16 magnetWindowFirstPercent [[comment("[39] magnet action (acts 0x62 / 0x63, magnet_action_update): the magnet window splits into this percent and the rest (magnet_window_first_part_get / magnet_window_second_part_get)")]];
	s16 magnetActionStep [[comment("[40] that action: step added to its progress (+0x48, +0x50) and timer (+0x4C, capped at the window)")]];
	s16 magnetActionEndPercent [[comment("[41] that action: progress percent that ends it (ms_flags_set(1), magnet_after_window_timer_set)")]];
	s16 magnetAfterWindowExtraFrames [[comment("[42] added with magnetAfterWindowFrames to the input lock timer and SkillWork +0x20E (magnet_state_end, magnet_react_start, magnet_after_window_timer_set)")]];
	s16 magnetAfterWindowFrames [[comment("[43] after the magnet window the MS work +0x4E counts down from it; the control hint shows in its first 25 frames")]];
	s16 activeFeatureMagnetWindowAdd [[comment("[44] Active Feature effect 14 (Magnet Spike, IsMineDailyFeature): added to the magnet window (magnet_window_get)")]];
	s16 activeFeatureMagnetHitValueAdd [[comment("[45] Active Feature effect 14: added to a kind 121 shell hit value +0x6C (magnet_active_feature_hit_value_add); Ferias: Magnetic Bind 600 -> 750 MV")]];
	s16 activeFeatureOnHitAdd [[comment("[46] Active Feature effect 14: added to the on-hit value sum when hit +0x77 bit 2 (ms_daily_feature_onhit_add, on_hit_effects_dispatch)")]];
	s16 activeFeatureStunRateTenths [[comment("[47] Active Feature effect 14: on_hit_effects_dispatch multiplies by it / 10 the factor that effect 4 (Hammer) multiplies by 1.5 (Ferias: stun x1.5 / impact stun x1.3)")]];
	s16 msGaugeRegenTech4 [[comment("[48] gauge regen instead of msGaugeRegen with weapon tech 0xD tier 4 and MS work +0x86 > 0")]];
	s16 msTech4AttackPercent [[comment("[49] attack x it / 100 with weapon tech 0xD tier 4 and MS work +0x86 > 0 (player_recalc_attack_power_full)")]];
	s16 msStylishAssaultSeconds [[comment("[50] Stylish Assault buff duration with a Magnet Spike (class 13 gate), x 30 frames (skill_stylish_assault_buff_timer_update)")]];
	s16 msTech4MoveSpeedPercentSheathed [[comment("[51] weapon tech 0xD tier 4: move speed bonus it / 100 - 1 when player +0x12 is 0, weapon sheathed (player_move_speed_bonus_get 0x109BCD50); a move speed bonus, not reach (magnet_spike.md)")]];
	s16 msTech4MoveSpeedPercentDrawn [[comment("[52] same when player +0x12 is not 0, weapon drawn (player_move_speed_bonus_get, player_drawn_move_speed_bonus_max)")]];
	s16 msGaugeGainFocusPlus2Percent [[comment("[53] Focus+2 (0x12E): percent applied to msGaugeHitGain (magnetspike_gauge_gain_focus_percent, only caller magnetspike_gauge_hit_gain)")]];
	s16 msGaugeGainFocusPlus1Percent [[comment("[54] Focus+1 (0x12F): same")]];
	s16 msGaugeGainDistractionPercent [[comment("[55] Distraction (0x130): same")]];
	s16 msModeGaugeMax [[comment("[56] per MS mode: mode gauge (+0x24A[mode]) maximum; full and idle = ready (magnetspike_mode_gauge_ready)")]];
	s16 msModeGaugeTickAdd [[comment("[57] mode gauge added by FUN_1033C880 (0 on ZZ)")]];
	s16 msModeGaugeHitPercent [[comment("[58] mode gauge += hit value x it / 100 (magnetspike_mode_gauge_hit_add)")]];
	s16 msModeCooldownFrames [[comment("[59] after the active state the mode state (+0x248[mode]) is 2 for it, then 0 (magnetspike_mode_state_tick)")]];
	s16 msModeActiveFrames [[comment("[60] a full mode gauge sets the mode state to 1 for it (magnetspike_mode_activate)")]];
	s16 msModeActiveBonusPercent [[comment("[61] in state 1 a kind 121 shell value gets + it percent (FUN_1033C5D0)")]];
	MsEvadeDistance msEvadeDistance[6] [[comment("[62]-[79], FUN_10332030 by motion (+0x32C): 0: 0x3EE / 0x3F2 (+), 0x3EF / 0x3F3 (-); 1: 0x5D5 (+), 0x5D6 (-); 2: 0x5B8 (-, arg 2); 3: 0x5C8 (+), 0x5C9 (-); 4: 0x5A7 (-, arg 2); 5: 0x3FD (+, arg 2); player_evade_extra_distance_in_window adds it with Evade Distance Up (0x1C9) or Spacing (0x20B)")]];
	s16 msEvent45StaminaCost [[comment("[80] MS event 45 (ms_event45_stamina_and_buff_drain, ms_handler_table_a +0xB4): stamina cost (player_stamina_cost_apply_skills; the tower skill Stamina reduces it)")]];
	s16 msEvent45BuffTimerDrain [[comment("[81] same event: frames removed from the Dash Juice timer (+0xB74) and SkillWork +0x2B6")]];
	s16 msSharpnessCost [[comment("[82] FUN_1032BAA0 (player_update_weapon_stamina_and_sharpness): MS sharpness cost")]];
};

struct MsActionValue {
	u16 action [[comment("Magnet Spike action")]];
	u16 value [[comment("Gauge units (msActionGaugeCost) or max yaw step (msAimYawCaps)")]];
};

struct MagnetSpikeTunables {
	u16 numValues;
	u16 numMsActionsClass0;
	u16 numMsActionsClass1;
	u16 numMsActionsClass2;
	u16 numMsActionGaugeCost;
	u16 numMsNoAimActions;
	u16 numMsActions2C;
	u16 numMagnetNetShellExcludedMonsters;
	u16 numMsAimYawCaps [[comment("u16 words, not pairs: ms_aim_yaw_step_toward_target steps 2 per pair")]];
	u16 numMsNoStaminaRegenActions;
	MagnetSpikeValues *values : u32;
	u16 *msActionsClass0[numMsActionsClass0] : u32 [[comment("ms_action_class_get: these MS actions are class 0")]];
	u16 *msActionsClass1[numMsActionsClass1] : u32 [[comment("class 1")]];
	u16 *msActionsClass2[numMsActionsClass2] : u32 [[comment("class 2: the caller then reads the MS mode")]];
	MsActionValue *msActionGaugeCost[numMsActionGaugeCost] : u32 [[comment("{action, gauge units}: starting the action spends units x msGaugeUnitCost (FUN_1032CF60 -> magnetspike_gauge_spend_units)")]];
	s16 *msNoAimActions[numMsNoAimActions] : u32 [[comment("ms_pseudo_act_tech_attack_1d does not turn toward the target for these actions")]];
	u16 *msActions2C[numMsActions2C] : u32 [[comment("FUN_1032B7B0 (from ms_act_update): actions exempt from a forced action change; only the 0xC9 end on ZZ")]];
	u8 *magnetNetShellExcludedMonsters[numMagnetNetShellExcludedMonsters] : u32 [[comment("monster ids (entity +0x03) that do not get the net-synced kind 121 shell (FUN_1033B350); ends on 0xFF")]];
	MsActionValue *msAimYawCaps[numMsAimYawCaps / 2] : u32 [[comment("{action, max yaw step toward the target} (ms_aim_yaw_step_toward_target); 10920 = 60 degrees")]];
	u16 *msNoStaminaRegenActions[numMsNoStaminaRegenActions] : u32 [[comment("MS actions during which stamina does not recover (FUN_1032B8F0, from player_entity_tick_hp_regen)")]];
};

MagnetSpikeTunables magnetSpikeTunables @ header.ptrs.magnetSpikeTunables [[name("Magnet Spike Tunables")]];

// =======================
// Point Breakthrough (header 0xB4C): per-part gauges in SkillWork (+0x580
// gauges, +0x5A0 part flags, +0x614 accumulated gain, +0x624 flag timers).
// Tables are s16[14] by weapon class (entity +3).
// =======================

struct PointBreakthroughTunables {
    s16 *gaugeGainByClass[14] : u32 [[comment("skill_point_breakthrough_on_hit_add_gauge: added to the hit part's gauge (x skill_point_breakthrough_gauge_gain_multiplier)")]];
    s16 *gaugeDecayByClass[14] : u32 [[comment("taken from the other parts' gauges on a hit; also the decay of unflagged gauges when no part is flagged (skill_point_breakthrough_tick_gauges)")]];
    s16 *flaggedGaugeDecayByClass[14] : u32 [[comment("tick decay of a flagged part's gauge")]];
    s16 *breakthroughValueByClass[14] : u32 [[comment("SkillWork +0x5AA when a part's gauge reaches gaugeMax and gets flagged (skill_point_breakthrough_update_part_flags)")]];
    s16 *hitValueByClass[14] : u32 [[comment("SkillWork +0x5AE on a hit (cleared every tick)")]];
    s16 breakthroughHitAdd [[comment("skill_point_breakthrough_flagged_hit_bonus: added to the hit's values [1]-[3] (capped 1000) when it lands on the flagged part")]];
    s16 breakthroughHitAddRaviente [[comment("same, monsters 0x5D / 0x95 (Raviente, Berserk Raviente)")]];
    s16 gaugeMax [[comment("gauge cap; a part at it gets flagged")]];
    s16 decayInterval [[comment("SkillWork +0x5AC reload: counts down 2 per tick, the gauges decay when it runs out")]];
    float skillGainMult [[comment("skill_point_breakthrough_gauge_gain_multiplier with skills 0x170 (Fencing+2), 0x1ED / 0x20D (Sword God+2 / +3) and its flag set; else 1.2 or 1.0")]];
    s16 partGainCap [[comment("gain stops while any part's accumulated gain (SkillWork +0x614) is at it")]];
    s16 flagDuration [[comment("part flag timer (SkillWork +0x624), counts down 2 per tick; the flag and the gauge clear at 0")]];
};

PointBreakthroughTunables pointBreakthroughTunables @ header.ptrs.pointBreakthroughTunables [[name("Point Breakthrough Tunables")]];

// =======================
// Combat Supremacy (header 0x954), read while skill_combat_supremacy_is_active
// =======================

struct CombatSupremacyTunables {
    float attackMult [[comment("player_recalc_attack_power_full")]];
    s32 staminaDrainDivisor [[comment("player_stamina_drain_tick_apply: drain per tick = constant / it")]];
    s32 buffTimerDrainMult [[comment("buff timers count down this much faster: Dash Juice (player_dash_juice_timer_tick_down), horn song 5 (weapon_horn_song_timers_tick), SkillWork +0x2B6 / +0x532 (skill_timer_2b6_tick_down / skill_timer_532_tick_down), timer [1] of SkillWork +0x530 (FUN_114B7C70)")]];
    float drainMultTier3 [[comment("special hall quests, player_stamina_drain_reduction_tier 3")]];
    float drainMultTier45 [[comment("special hall quests, tier 4 / 5")]];
    float drainMultHalf [[comment("special hall quests tier 1 / 2; elsewhere Marathon Runner (0xB8) or Peerless (0x121)")]];
    s32 shortSprinterDivisorSub [[comment("Short Sprinter (0xB9): taken from staminaDrainDivisor")]];
};

CombatSupremacyTunables combatSupremacyTunables @ header.ptrs.combatSupremacyTunables [[name("Combat Supremacy Tunables")]];

// =======================
// Zenith skills (header 0xAA8, 0xAAC, 0xAB0), counts at +0x14 / +0x16 /
// +0x18 of the block header 0x988 points to. Zenith skill ids index 0xAA8;
// names are mhfpac pZenithSkillNames[32 + id], tree names
// pZenithSkillNames[tree]. Proofs: docs/reverse/zenith_skills.md.
// =======================

struct ZenithSkill {
    u16 tree [[comment("zenith_values_to_tree_points")]];
    u16 points [[comment("tree points the skill gives (zenith_values_to_tree_points)")]];
    u16 requiredSkillTree [[comment("normal skill tree that must be active (zenith_skill_raise_normal_skill -> zenith_required_tree_active_check, zenith_skills_apply: 0 = none)")]];
    u16 levels [[comment("levels added to that tree (zenith_skill_raise_normal_skill -> skill_tree_raise_levels)")]];
    padding[2];
} [[name(std::format("Zenith skill {}", std::core::array_index()))]];

ZenithSkill zenithSkills[std::mem::read_unsigned(header.ptrs.skillCounts + 0x14, 2)] @ header.ptrs.zenithSkills [[name("Zenith Skills")]];

struct ZenithTreeSkills {
    u16 skillByPoints[7] [[comment("zenith_tree_skill_get: [min(points, 7) - 1] = zenith skill id")]];
} [[name(std::format("Zenith tree {}", std::core::array_index()))]];

ZenithTreeSkills zenithTreeSkills[std::mem::read_unsigned(header.ptrs.skillCounts + 0x16, 2)] @ header.ptrs.zenithTreeSkills [[name("Zenith Tree Skills")]];

struct ZenithSkillEffect {
    u16 zenithSkill [[comment("rows of a skill follow each other; zenith_skill_effect_index_build indexes the first row and the count per skill (ids 0-0x34)")]];
    u16 effect [[comment("effect type asked by skill_is_granted_by_equipped_gear (\"zenith effect N\" in SkillBonusValues)")]];
    s16 minLevel [[comment("zenith_skill_has_effect_at_level: the row counts when this <= the level asked (signed compare)")]];
};

ZenithSkillEffect zenithSkillEffects[std::mem::read_unsigned(header.ptrs.skillCounts + 0x18, 2)] @ header.ptrs.zenithSkillEffects [[name("Zenith Skill Effects")]];

// =======================
// Taunt, Sneak and Incitement (header 0x80C, 0x830, 0x834)
// =======================

struct IncitementTunables {
    u16 damageTakenPercent [[comment("player_apply_damage_reduction_skills: damage x this / 100 with Incitement (0x1D7) while the monster targets the player")]];
    u16 gap02 [[comment("No reader; 100 on the 3 files")]];
    u16 enmityCutPercentSneak [[comment("monster_aggro_apply_taunt_and_incitement: % of incitementEnmityCut taken from the other players with Sneak (0x13); 100 without Sneak or Taunt")]];
    u16 enmityCutPercentTaunt [[comment("same with Taunt (0x14)")]];
    u16 targetLockSeconds [[comment("monster_func: Incitement target lock timer = this x 60 frames")]];
    u16 playerAggroTimer [[comment("monster_func / Em_Hate_Ck: per-player aggro timer = this x 30 frames")]];
};

IncitementTunables incitementTunables @ header.ptrs.incitementTunables [[name("Incitement Tunables")]];
// Incitement unreachable release (header 0x834; HD only, the Wii U Em_Hate_Ck
// has no Incitement code): while the Incitement target is more than
// heightGapMin above or below the monster and within horizontalRangeMax on the
// XZ plane, Em_Hate_Ck adds 1 to the counter at monster +0xD80 block +6 each
// call; at releaseTime x 2 the monster drops the target (hate and lock cleared,
// player cooldown = playerAggroTimer x 30).
struct IncitementUnreachableRelease {
    u16 heightGapMin;
    u16 horizontalRangeMax;
    u16 releaseTime;
    u16 unk06 [[comment("no reader")]];
};

IncitementUnreachableRelease incitementUnreachableRelease @ header.ptrs.incitementUnreachableRelease [[name("Incitement Unreachable Release")]];
u16 incitementEnmityCut[14] @ header.ptrs.incitementEnmityCut [[name("Incitement Enmity Cut"), comment("by weapon class: enmity taken from the other players on an Incitement hit (x enmityCutPercent / 100)")]];

// =======================
// Assistance (header 0x8C4): skill 0x1E1, or a player with it nearby
// =======================

struct AssistanceTunables {
    s16 radius [[comment("skill_assistance_nearby_provider_found: distance (compared squared) to a player in the same stage")]];
    u16 attackAdd [[comment("player_recalc_attack_power_full")]];
    u16 defenseAdd [[comment("player_recalc_defense_value_full")]];
    padding[2];
};

AssistanceTunables assistanceTunables @ header.ptrs.assistanceTunables [[name("Assistance Tunables")]];

// Trap Expert (0x15F) / Trap Master (0x160) combinations (header 0x368), count
// at +0x1A of the block header 0x988 points to: combination records whose
// result (+2) is in this list get the trap skill bonus
// (checkSkillTrap)
ItemId trapSkillCombineResults[std::mem::read_unsigned(header.ptrs.skillCounts + 0x1A, 2)] @ header.ptrs.trapSkillCombineResults [[name("Trap Skill Combine Results")]];

// =======================
// Fixed skills by weapon class (header 0x9B8, and 0x9C0 when
// weapon_is_g_or_gou_class: G, G-K, Gou GR1 / GR2 or Gousyu GR3 weapon).
// Used instead of the gear skills for a mercenary hunter
// (CheckRankCondition2 in a quest: pw +0xD05 or player slot flag 1, GameWork
// +0x3263 bit of the slot; pw +0xD4B in town): Skill_set_PL then calls
// skills_load_fixed_skill_list, which copies the ids with a non-zero flag to
// pw +0xBCC (27 at most); player_skill_id_is_active asks
// fixed_skill_list_lookup first, so a listed skill is forced on (flag 1) or
// off (flag 0) whatever the gear. Each list ends at skill id 0.
// =======================

struct FixedSkill {
    u16 skill [[comment("active skill id (mhfpac pSkillNames)")]];
    u16 active [[comment("1 = forced on, 0 = forced off")]];
};

struct FixedSkillList {
    FixedSkill skills[while (std::mem::read_unsigned($, 2) != 0)];
    u16 end;
    u16 endFlag;
};

struct FixedSkillListPtr {
    FixedSkillList *list : u32 [[inline]];
};

FixedSkillListPtr fixedSkillsByClass[14] @ header.ptrs.fixedSkillsByClass [[name("Fixed Skills by Class"), comment("by weapon class (entity +3); [14] is 0")]];
FixedSkillListPtr fixedSkillsByClassG[14] @ header.ptrs.fixedSkillsByClassG [[name("Fixed Skills by Class (G)"), comment("same, G / Gou class weapons")]];

// Legend Rasta "Active Skill" lists by weapon class (header 0x9B4, and 0x9BC
// when the Rasta's weapon is G, G-K, Gou GR1 / GR2 or Gousyu GR3 class;
// lrasta_get_active_skill_list), indexed by the Rasta's weapon class (pw +3),
// 14 classes, no bounds check. Shown under 【Active Skill】
// (pLegendRastaMenuTextGroups[2][8]) in the Legend Rasta status window as
// pSkillNames[id] (lrasta_status_draw_active_skills); lrasta_fill_active_skill_tree_ptrs
// also turns each id (1-0x216) into its Skill Tree (header 0xEC) row pointer.
// Each list starts with the class's Tech skill; the sets match the forced-on
// entries of 0x9B8 / 0x9C0 in 24 of 28 classes. A list ends at id 0.
struct RastaActiveSkillList {
    u16 skills[while (std::mem::read_unsigned($, 2) != 0)] [[comment("Active skill ids (mhfpac pSkillNames)")]];
    u16 end;
};

struct RastaActiveSkillListPtr {
    RastaActiveSkillList *list : u32;
};

RastaActiveSkillListPtr rastaActiveSkillsByClass[14] @ header.ptrs.rastaActiveSkillsByClass [[name("Legend Rasta Active Skills by Class"), comment("by weapon class (pw +3)")]];
RastaActiveSkillListPtr rastaActiveSkillsByClassG[14] @ header.ptrs.rastaActiveSkillsByClassG [[name("Legend Rasta Active Skills by Class (G)"), comment("same, G / Gou class weapons")]];
