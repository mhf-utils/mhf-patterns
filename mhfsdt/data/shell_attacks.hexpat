// was shell_rows_a.hexpat
#pragma once

#include <mhfsdt/utils/index.pat>

// =======================
// Table A: hit parameters, one 0x28 row per shell id (slot +6). The row is
// copied byte for byte to hit +0x68 (HitboxEntry_CopyPassive /
// HitboxEntry_CopyAndPostProcess), so A+x = hit+(0x68+x); rehit_delay,
// reaction_frames, sharpness_column and sharpness_column_fallback are halved by the copy (0xFF
// kept; +0x8B per gunlance_shelling.md, checked 2026-12-16).
// The same 0x28 format is used by the attack tables built into the DLL
// (slot +0xA8, owner 66 / em132..., and the Gunlance shells, owner 0x26: shell38_i
// 0x11281E80, table 0x11685FA8 indexed by hit sub id).
//
// Damage (A+0x04):
//   monster -> player (Monster_ApplyDamageToPlayer): absolute base damage
//     dmg = damage x EnemyWork attack (+0x898) [x slot+0xF6 / 100]
//           x (1 - def / (def + 80)) x (100 - element res) / 100
//   player -> monster (on_hit_effects_dispatch): motion value
//     dmg = MV [x slot+0xF6 x 0.01] x hitzone term x PlayerWork attack (+0x898)
//           + element total
//     hitzone term = max(cut, impact hitzone x split %) x 0.01
//                    x g_hit_8a_multiplier_table[column + sharpness tier x 4]
//     the MV is already modified on hit +0x6C before the hit: crit
//     (x player_critical_hit_damage_multiplier, sets hit_fx.critical),
//     negative affinity (x 0.75, sets hit_fx.negative_affinity), Charge
//     Attack Up (adds to it), slot+0x118 (cap 1000, shell_apply_attack_table)
// =======================

bitfield ElementFlags {
    impact  : 1 [[comment("Impact hitzone column; OR'ed into victim +0x82C[part]")]];
    cut     : 1 [[comment("Cut hitzone column; tail cut needs it on most monsters")]];
    fire    : 1 [[comment("Fire resistance +0xC10, blight 0")]];
    tower_gimmick_trigger : 1 [[comment("(was unkBit3, flag_08) Sets off TowerGimmick07 (507) shell 2 on contact: shell_k507_sub02_hitcb_b 0x111C1082 tests it on the touching shell (any owner; monster shells also with fire / thunder), then shell_k507_shell2_m 0x111C1310 ends the shell and sends tower message 5. Also OR'ed into victim +0x82C[part] (on_hit_effects_dispatch 0x108C05A9), whose readers compare data masks. Rows: Keoaruboru (160) 72, TowerPulseEmitter (529) 1 / 3")]];
    water   : 1 [[comment("Water resistance +0xC14")]];
    dragon  : 1 [[comment("Dragon resistance +0xC20")]];
    thunder : 1 [[comment("Thunder resistance +0xC18")]];
    ice     : 1 [[comment("Ice resistance +0xC1C")]];
};

bitfield StatusMask {
    sleep            : 1 [[comment("player +0x86E")]];
    poison           : 1 [[comment("player +0x88C; severe poison for a Zenith Espinas / enraged Gasurabazura attacker")]];
    paralysis        : 1 [[comment("player +0x884")]];
    tranquilizer     : 1 [[comment("monster +0x87C (em_tranq_add); BowgunAmmo (6) row 29 only")]];
    elem_fire        : 1 [[comment("Player hits: fire element (victim +0x82C)")]];
    elem_water       : 1 [[comment("Player hits: water element")]];
    elem_thunder     : 1 [[comment("Player hits: thunder element")]];
    elem_dragon      : 1 [[comment("Player hits: dragon element")]];
    snowman          : 1;
    elem_ice         : 1 [[comment("Player hits: ice element")]];
    stench           : 1;
    voice_c84        : 1;
    vocal_cords      : 1;
    defense_down     : 1 [[comment("On a monster: Table D Forokururu (125) row 12")]];
    freeze_or_crystal : 1 [[comment("Ice attackers 0x5E / 0x84 / 0x91 / 0xA7: freeze (player +0xD3A); others: crystal (player +0xCA0)")]];
    shot_49_51_element : 1 [[comment("Runtime only: BowgunAmmo (6) shots 49-51 count as elemental (hit_is_elemental)")]];
    sharpen_reload   : 1;
    blind_fog        : 1 [[comment("Forokururu black fog: player +0xFA0 = status_buildup (frames), attaches the PlayerStatus (999) shells")]];
    set_hp           : 1 [[comment("set_player_hp(status_buildup); on a monster: Table D Forokururu (125) row 17")]];
    attack_buff      : 1 [[comment("item_write_attack_buff_slot(status_buildup); on a monster: Table D Forokururu (125) row 16")]];
    corrupted_poison : 1 [[comment("Duremudira corrupted poison (DuremudiraBlock2 (145) / MusouDuremudira (167))")]];
    unkBit21         : 1 [[comment("(was unused_200000) No row. No reader: capstone scan of every DLL function for tests of hit +0x7C (dword 0x200000) / +0x7E (byte 0x20)")]];
    freeze_action_4  : 1 [[comment("Freeze action flag 4 (side +0x6BC)")]];
    freeze_action_8  : 1 [[comment("Freeze action flag 8 (side +0x6BC)")]];
    blast            : 1;
    zenith_sleep     : 1 [[comment("Severe sleep (side +0x72E): Hypnocatrice (304) / Inagami (429)")]];
    frenzy           : 1 [[comment("Frenzy virus: GoreMagala (162) / ShagaruMagala (164)")]];
    zenith_para      : 1 [[comment("Severe paralysis (side +0x734)")]];
    crystal_zenith_para : 1 [[comment("Crystal + severe paralysis: AkuraVashimu (306) only")]];
    bleed            : 1;
    zenith_spike_mark : 1 [[comment("Zenith Hyujikiki spike stuck on the player (Hyujikiki (110) shells 25-27, runtime)")]];
    unkBit31         : 1 [[comment("(was unused_80000000) No row. No reader: capstone scan of every DLL function for tests of hit +0x7C (dword 0x80000000) / +0x7F (byte 0x80)")]];
};

bitfield GuardFlags {
    no_friendly_fire : 1 [[comment("(was unkBit0, flag_0001) Passes through players and NPC hunters, except the other team in team mode (player_team_mode_active, team bits shell +0xF5 vs player): shell_hit_test_all_entities 0x108B7129 / 0x108B7349 test hit +0x72 & 1. No row sets it")]];
    push_fixed_angle : 1 [[comment("Knock direction = shell yaw + push_angle; has priority (hit_set_victim_knock_dir)")]];
    push_from_impact : 1 [[comment("Direction from the contact point; ignores 0x8 / 0x800 / 0x1000")]];
    push_monster_facing : 1 [[comment("Direction = attacker yaw")]];
    unkBit4 : 1 [[comment("(was flag_0010) No reader (3529 rows); see unkBit15")]];
    unkBit5 : 1 [[comment("(was flag_0020) No reader (GarubaDaora (128)); see unkBit15")]];
    unkBit6 : 1 [[comment("(was flag_0040) No reader (3259 rows); see unkBit15")]];
    heavy_guard       : 1 [[comment("Guard needs guard level >= 4")]];
    push_no_turn : 1 [[comment("Non-local victims: direction = victim yaw - 90, no turn")]];
    guard_up_required : 1 [[comment("Blockable only with Guard Up (Lance / Gunlance, stamina > 75)")]];
    unblockable       : 1 [[comment("Guard test skipped")]];
    push_away_from_monster : 1 [[comment("Direction monster -> contact point")]];
    push_toward_monster : 1 [[comment("Direction contact point -> monster")]];
    unkBit13 : 1 [[comment("(was flag_2000) No row, no reader; see unkBit15")]];
    unkBit14 : 1 [[comment("(was flag_4000) No row, no reader; see unkBit15")]];
    unkBit15 : 1 [[comment("(was flag_8000) No row. No reader for bits 4 / 5 / 6 / 13 / 14 / 15: capstone scan of every DLL function for hit +0x72 / +0x73 and victim +0x496 / +0x497 (the only other readers test 0x1, 0x2, 0x4, 0x8, 0x80, 0x100, 0x200, 0x400, 0x800, 0x1000: hit_set_victim_knock_dir, player_can_guard_incoming_attack, 0x109145A0, 0x114A66E0, player_guard_*)")]];
};

bitfield MultiHit {
    hits_left      : 4 [[comment("Decremented per hit; the shell ends at 0")]];
    rehit_interval : 4 [[comment("Written back to rehit_delay (hit +0x68) when the hit re-arms")]];
};

bitfield HitFx {
    effect_class : 6 [[comment("Impact effect / sound class; 0 = none, 2 sets hit +0x90 |= 0x200, 0x23 has an extra call")]];
    negative_affinity : 1 [[comment("Runtime only: negative affinity roll (damage x 0.75)")]];
    critical     : 1 [[comment("Crit: damage x player_critical_hit_damage_multiplier; kept across the copy")]];
};

// One shell attack (Table A entry): same 0x28 format as the attack tables of shell_setup_from_tables (arg 3) / shell_apply_attack_table (was ShellAttackRow, ShellRowA)
struct ShellAttack {
    u16 rehit_delay [[comment("Frames before the hit (re)activates; halved on copy; player hits subtract player +0x31C / +0x324")]];
    u16 reaction_frames [[comment("(was reaction_param) Reaction duration in frames; halved on copy, divided by the shell speed (shell_apply_attack_table, cap 60000)")]];
    u16 damage [[color("00C853"), comment("Monster attack: base damage x attack power. Player attack: motion value (hit +0x6C). See the formulas at the top")]];
    u16 reaction_id [[color("AB47BC"), comment("Victim reaction (PlayerWork.hitReactionId, Monster_ApplyDamageToPlayer switch: 8 = heal, 0x7A / 0x7B launch, 0x7B adds 200 stun...). Hardcore variants upgrade it on copy: 0xF->4, 5->0x26, 0xE->5, 4->0x15, 0x12->0x35, 0x14->0x36, 0x1A->0x37")]];
    u16 unk08 [[comment("(was hit_70, hit +0x70) No reader, only copied (HitboxEntry_CopyPassive, fencing_bonus_hit_effect_slot_init 0x112DA2C0); capstone scan of hit +0x70 reads in the hit / guard / damage code found none (2 rows: GenericMelee (0) 98, GoreMagala (162) 52)")]];
    GuardFlags guard_flags [[comment("OR'ed into victim +0x496 (guard test 0x80 / 0x200 / 0x400) and read by the knock direction")]];
    s8 push_angle [[comment("Degrees added to the shell yaw with push_fixed_angle")]];
    u8 unk0D [[comment("(was hit_75, hit +0x75) No reader, only copied (fencing_bonus_hit_effect_slot_init 0x112DA474); capstone scan of byte / word / dword reads covering hit +0x75 found none (0xE0 on 1719 rows)")]];
    u8 knock_power [[color("26A69A"), comment("Victim +0x49C: <= 10 small flinch, > 10 launch; x slot+0x120 (cap 255); enraged Rajang forces >= 50")]];
    ElementFlags element_flags [[color("FF7043"), comment("Damage type (impact / cut) and element; monster hits: damage x (100 - res) / 100, then blight")]];
    u16 volume_group [[color("FFC107"), comment("(was group_index) Index into the descriptor volume_groups; its default_volumes become the hit volume list (hit +0xA0)")]];
    s16 impact_se_mode [[comment("Hit sound: 1 = se_req_3D(0x20), 0x0D = range-timed SE 0x21, 0xFF = none, else se_req_3D(0x21)")]];
    StatusMask status_mask [[color("E91E63"), comment("hit_status_buildup_apply")]];
    s32 status_buildup [[comment("Buildup of the status_mask bits for non-player owners; on player weapon hits replaced by the weapon element value")]];
    HitFx hit_fx;
    u8 hitstop_frames [[comment("Attacker hitstop: the monster on a player hit, the player on a monster hit (capped at 10). Local player hits also set the victim monster hitstopPending +0x4E6 (hit_victim_hitstop_pending_apply 0x108BB810, cap 10; Gunlance shells (owner 0x26) sub 4 / 5 uncapped); a monster in hitstop applies none of its hitboxes")]];
    u8 spirit_gauge_gain [[comment("Long Sword spirit gauge, x g_ls_spirit_gauge_gain_mult[hit result]; GenericMelee (0) / LongSwordSpiritRelease (85) / SharedEffectShells (108)")]];
    MultiHit multi_hit;
    u8 next_attack [[comment("(was unk20, hit_88, hit +0x88) Shell id of the follow-up attack: when the hit's active frames end, hitbox_entry_lifetime_tick 0x108C7110 loads that row of the same attack table (hitbox_entry_load_chained_hit_row 0x10A93A60) and the hit starts again; 0 = the hit ends. Player hits (player_structs_array_tick). Rows: GenericMelee (0) 17 -> 17, 98 -> 48; Voljang (158) 43 -> 10")]];
    u8 stun_value [[color("FF7043"), comment("KO. Player: pending stun +0x876 -> gauge +0x872, stunned at >= 50 (x2 / x1.5 by status, halved in quest 0x61A9). Monster: x skill mults x hitzone KO value / 100. x slot+0x11C (cap 255). Not element damage")]];
    u8 sharpness_column [[comment("(was sharp_col_a) Halved on copy. Column of the sharpness multiplier table g_hit_8a_multiplier_table (damage and bounce): 0xFF = 0, non-zero = 1, 0 = see sharpness_column_fallback")]];
    u8 sharpness_column_fallback [[comment("(was sharp_col_b) Halved on copy. Read when sharpness_column == 0: non-zero = column 2, or 3 when the attacking volume hzv_index (+4) == 1")]];
    u16 status_buildup_player [[comment("Secondary status buildup for player owners (weapon poison / para / sleep / blast, written as an i32 with the padding)")]];
    padding[2];
};
