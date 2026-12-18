#pragma once

#include <mhfinf/utils/index.pat>
#include <quest/objective.hexpat>
#include <quest/block.hexpat> // QuestFlags and QuestAttrFlags: mhfinf copies the quest file block byte for byte

// Forced or limited equipment of one slot (quest_hall_draw_equip_req_panel_from_main_0x5c 0x104300D0 and its two siblings,
// quest_force_equipment_apply 0x10812fe0, quest_hall_check_quest_join_requirements 0x1047D680; quest/block.hexpat ForcedEquipment)

// Was itemId
bitfield ForcedPiece {
    equipmentIdOrRarity : 14 [[comment("Without specificPiece: rarity limit, the worn piece must be below it (0 = none); with it: the piece's equipment id, + 0x4000 when this slot's forceEquipFlags bit is set")]];
    ownPieceRequired : 1 [[comment("0x4000, with specificPiece: the hunter must wear this exact piece from their box (shown red otherwise); clear: the quest lends the piece and its decorations (quest_force_equipment_apply)")]];
    rangedWeapon : 1 [[comment("0x8000, weapon slot: the piece is a ranged weapon (equip type 7), else melee (6)")]];
};

// Was option1 / restrictionFlags, when its bit 0x8000 is set
bitfield ForcedPieceFirstDecoration {
    decorationId : 15 [[comment("Item id of the decoration in slot 1 (0 = none), copied to the lent piece")]];
    specificPiece : 1 [[comment("0x8000: the slot names a piece (ForcedPiece is an equipment id) instead of a rarity limit")]];
};

// Was option1 / restrictionFlags, when its bit 0x8000 is clear: 1 << class of the worn weapon fails the join check.
// Read on the weapon slot only (quest_hall_check_quest_join_requirements); 0 on the armor slots of every quest here
bitfield BannedWeaponClasses {
    greatSword : 1;
    heavyBowgun : 1;
    hammer : 1;
    lance : 1;
    swordAndShield : 1;
    lightBowgun : 1;
    dualBlades : 1;
    longSword : 1;
    huntingHorn : 1;
    gunlance : 1;
    bow : 1;
    tonfa : 1;
    switchAxeF : 1;
    unkBit13 : 1 [[comment("Magnet Spike class bit, never tested: the Magnet Spike ban is forceEquipFlags.magnetSpikeBanned")]];
    unkBit14 : 1 [[comment("No reader")]];
    specificPiece : 1 [[comment("Clear here (see ForcedPieceFirstDecoration)")]];
};

// Was option2 / option3 (extraItem1 / extraItem2)
bitfield ForcedPieceDecoration {
    decorationId : 15 [[comment("Item id of the decoration in slot 2 / 3 (0 = none), masked with 0x7FFF by every reader")]];
    unkBit15 : 1 [[comment("Set on every forced piece here, never read")]];
};

struct ForceEquipment {
    ForcedPiece piece [[comment("Was itemId")]];
    if ((rd16($) & 0x8000) != 0)
        ForcedPieceFirstDecoration decoration1 [[comment("Was option1 / restrictionFlags")]];
    else
        BannedWeaponClasses bannedWeaponClasses [[comment("Was option1 / restrictionFlags")]];
    ForcedPieceDecoration decoration2 [[comment("Was option2 / extraItem1")]];
    ForcedPieceDecoration decoration3 [[comment("Was option3 / extraItem2")]];
};

// Was forceEquipFlags u32 (mhf-client u8 bannedMagnetSpike)
bitfield ForceEquipFlags {
    legsIdHigh : 1 [[comment("Adds 0x4000 to the legs piece id (or rarity)")]];
    weaponIdHigh : 1 [[comment("Adds 0x4000 to the weapon id (quest_force_equipment_apply)")]];
    headIdHigh : 1;
    chestIdHigh : 1;
    armsIdHigh : 1;
    waistIdHigh : 1;
    magnetSpikeBanned : 1 [[comment("0x40: a worn Magnet Spike fails the join check; 84 quests here")]];
    unkBits7to31 : 25 [[comment("No reader")]];
};

// Hall condition lines (quest_hall_draw_condition_icons_from_main_0x9c 0x10430B50): bit n prints pQuestCategoryNames[0x9F + n],
// red when the worn weapon is of that kind (quest_weapon_restriction_bit_matches 0x104311D0). 0 on every quest here
bitfield BannedWeaponKinds {
    tower : 1;
    evolution : 1;
    master : 1;
    hardcore : 1;
    sp : 1;
    rnGou : 1;
    gou : 1;
    heaven : 1;
    supremacy : 1;
    gSupremacy : 1;
    burst : 1;
    gRank : 1;
    gLevel : 1;
    origin : 1;
    other : 1 [[comment("A weapon of none of the other kinds")]];
    exotic : 1;
    prayer : 1;
    zenith : 1;
    unkBits18to31 : 14 [[comment("No reader")]];
};

// +0x98 (was variant2)
bitfield QuestCategoryFlags {
    unkBit0 : 1;
    unkBit1 : 1;
    unkBit2 : 1;
    unkBit3 : 1;
    unkBit4 : 1;
    fixedLabelOnGrStars : 1 [[comment("0x20: prints Fixed beside the GR star line (quest_hall_requirement_panel_draw 0x1042CC00)")]];
    unkBit6 : 1;
    zenith : 1 [[comment("0x80: Zenith quest (563 readers)")]];
};

// +0x99 (was variant3)
bitfield QuestRuleFlags {
    unkBit0 : 1;
    noListMark : 1 [[comment("0x02 hides the list mark")]];
    unkBit2 : 1;
    unkBit3 : 1;
    unkBit4 : 1;
    continuousInterception : 1 [[comment("0x20: monster_variant_weapon_slot_gate walks the 5 interception slots")]];
    unkBit6 : 1;
    sigilBurnBanned : 1 [[comment("0x80: cannot burn a sigil")]];
};

struct QuestObjective {
    questObjType objectiveType [[comment("quest_init_objectives ORs 0x10 into the copy; a type with & 0xC301 is a monster target (search_monster)")]];
    u16 targetId [[comment("u16 copied by quest_init_objectives (mhf-client: u8 monsterId + pad); high byte set only on deliveries (item ids)")]];
    u16 quantity;
};

// Was QuestText (renamed: quest/block.hexpat defines its own QuestText)
struct QuestStrings {
    Str questName;
    Str mainObjective;
    Str subQuestA;
    Str subQuestB;
    Str successCondition;
    Str failureCondition;
    Str client;
    Str description;
};

struct QuestInfo {
    QuestFlags questFlags [[comment("quest/block.hexpat bits (mhf-client QuestFlags); the filter tests 0x40 and rejects 0x4600000")]];
    u8 star [[comment("Wii U lb_quest_rule_disp: rule code 4 when GetGQuestLevel() is below it")]];
    u8 listGroup [[comment("mhf-client unk4. quest_hall_fill_caravan_route_list case 5 sorts the list into groups by it (1-9); 6 adds an NPC 40% roll (mhfinf_filter_available_quests)")]];
    u16 requiredCourse [[comment("Low byte picks the quest-tag colour (Wii U Lb_quest_fuda_color_num); 0x80 prints [Fixed Weapon Class]")]];
    u16 rankBand [[comment("Filter keeps the quest when this <= the saved hunter rank")]];
    u8 hagiLv [[comment("mhf-client monsterClassId. ud_reward_quest_tier_caravan copies it to QuestDetail.hagiLv (gGetHagiLv); 9 adds the blinking list overlay")]];
    u8 unk0B [[comment("mhf-client unk5. Only (x & 7) == 1 is read: skips the partner-NPC weapon restriction / bonus check and hides the list mark (lb_free_chk_dai_quest 0x10424960)")]];
    u32 questFee [[comment("Contract fee, printed %6dGz")]];
    u32 rewardMain [[comment("Main payout, copied to QuestWork+0x18 (quest_bind_file_header_to_quest_info 0x10AA5A30)")]];
    u32 faintTimes [[comment("Cart cap on G quests, else rewardMain / this (hud_draw_quest_faint_counter 0x1093B490)")]];
    u32 rewardA [[comment("Paid / party when objective slot 1 completes (0x10B0FAB0)")]];
    u32 rewardB [[comment("Paid / party when objective slot 2 completes")]];
    u32 questTime [[comment("Timing in frames (30Hz)")]];
    u32 questMap;
    u32 questDescStringEachPointersPtr [[comment("Relocated by rd_mhfinf with its 8 strings; always this record + 0x140 (textInline)")]];
    u16 questRestriction [[comment("Low byte indexes pQuestRequirementTexts (detail panel)")]];
    u16 questId [[comment("Equals the section index: mhfinf_lookup_quest_data reads pQuests[id % 100]")]];
    QuestObjective objective1;
    QuestObjective objective2;
    QuestObjective objective3;
    u8 questObjectiveSystem [[comment("Copied to QuestWork+0x160 (quest_init_objectives)")]];
    u8 unk49 [[comment("No reader found")]];
    u16 joinRankMin [[comment("0 = no minimum (LbQuestHrLimitDisp)")]];
    u16 joinRankMax [[comment("0 = no maximum")]];
    u16 postRankMin;
    u16 postRankMax;
    u8 pad52[2];
    QuestObjective objective4 [[comment("Fourth QuestWork objective slot (+0x184, quest_init_objectives); mhf-client treats it as padding")]];
    ForceEquipment forceEquipments[6] [[comment("Legs, weapon, head, chest, arms, waist")]];
    u32 unk140 [[comment("No reader found; byte 0 is 1 on most G quests")]];
    u8 rewardVariant [[comment("1-4 select reward-row bit 2 / 4 / 8 / 0x10 (quest_reward_variant_bit 0x10AC4C50)")]];
    u8 monsterVariant1 [[comment("Slot 0 of em_variation_check (0x10AC4A30)")]];
    u8 monsterVariant2 [[comment("Slot 1 of em_variation_check (0x10AC4B20)")]];
    u8 mapVariant [[comment("Below 6 applies the historic area effect (0x10035910)")]];
    u16 requiredItem [[comment("Use %s x count line; 0, 0x67E, 0xAA7, 0x27C3 mean none")]];
    u8 requiredItemCount [[comment("Line hidden when 0")]];
    QuestAttrFlags questAttrFlags [[comment("quest/block.hexpat: SR requirement, HC (quest_hc_is_active 0x10AC10B0), HC eligible, G rank (quest_is_g_rank 0x10AC3410), Unlimited-only (was variant1)")]];
    QuestCategoryFlags questCategoryFlags [[comment("Was variant2")]];
    QuestRuleFlags questRuleFlags [[comment("Was variant3")]];
    u8 unk9A [[comment("No reader found; 0 on every quest (was variant4)")]];
    u8 unk9B [[comment("No reader found")]];
    BannedWeaponKinds bannedWeapons;
    u16 disableInNewbie [[comment("u16 in build_quest_list_counted (mhf-client u32): worlds of type 1/2/4 skip the quest, type 5 lists only those; 1 on every G quest")]];
    u8 unkA2 [[comment("No reader found")]];
    u8 unkA3;
    u32 mainHrpGrp;
    u32 subAHrpGrp;
    u32 subBHrpGrp;
    u16 item1;
    u16 item2;
    u16 item3;
    u8 interceptionVariants[3] [[comment("Monster slots 2-4 (monster_variant_weapon_slot_gate 0x1087CDE0)")]];
    MonsterID monsters[5] [[comment("Read on interception quests (quest_info_window_draw_status_page 0x1093c110)")]];
    u16 interceptionRewardPoints [[comment("mhf-client unk190. Interception Points given when the main objective is met (ud_contrib_quest_reward_points)")]];
    ForceEquipFlags forceEquipFlags;
    u32 remainingAttempts [[comment("Remaining clears %d/%d (quest_hall_draw_requirement_lines 0x1042C6C0)")]];
    u16 forceMonsterIcon [[comment("Icon monster id when 1..0xB0 (quest_hall_panel_draw_main_layout reads a u16)")]];
    u8 forceIconOverlay [[comment("1 adds the blinking overlay when forceMonsterIcon is set")]];
    u8 padCB[117];
    QuestStrings textInline;
};

struct QuestPtr {
    if (rd32($) == 0)
        u32 none;
    else
        QuestInfo *quest : u32;
};

struct QuestPtrs<auto N> {
    QuestPtr slots[N] [[comment("Slot = quest id % 100 (mhfinf_lookup_quest_data) (was e)")]];
};

struct QuestSection {
    u16 idRangeEnd [[comment("Inclusive id ceiling: mhfinf_lookup_quest_data skips sections while it is non-zero and below the id, then takes pQuests[id % 100]")]];
    u16 entryCount;
    QuestPtrs<entryCount> *pQuests : u32 [[comment("Was entries")]];
};

struct QuestSections<auto N> {
    QuestSection sections[N] [[comment("Was s")]];
};

QuestSections<sectionCount()> questSections @ header.ptrs.pQuestSections;
