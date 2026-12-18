#pragma once

#include <misc/types.pat>
#include <misc/s32p.pat>
#include <misc/MapIDs.hexpat>
#include <misc/MonsterIDs.hexpat>
#include <misc/ItemIDs.hexpat>
#include <quest/objective.hexpat>

/**
	A quest's main block: the 0x140 bytes a quest file's header (0x00) points
	to, which mhfinf copies byte for byte for every quest of the counters.
	Offsets in the comments are relative to the block.
*/

struct QuestText {
    s32p title;
    s32p textMain;
    s32p textSubA;
    s32p textSubB [[comment("Was testSubB (typo)")]];
    s32p successCond;
    s32p failCond;
    s32p contractor;
    s32p description;
};

// A piece the quest forces, then its 3 decorations: 0x8000 means no
// decoration on a forced piece, 0 a free slot
struct ForcedEquipment {
    u16 piece;
    u16 decos[3];
} [[static]];

// + 0x00, copied to QuestWork+0x2C at the start (questfile_bin_format.md 4.1,
// bit names from Otya063/mhf-client; 0x200 / 0x400 / 0x20000000 named from the
// client, questfile_bin_format.md "Client checks"). The season and time bits
// are byte 2, not byte 3: one of bits 16-18 and one of 19-20 is set on almost
// every quest of the dump.
bitfield QuestFlags {
    hunt : 1;
    gather : 1;
    capture : 1;
    unk08 : 1;
    grandArena : 1;
    rival : 1;
    fixedSeasonTime : 1;
    unk80 : 1;
    unk100 : 1;
    noBattleBgm : 1;
    questTrackBgm : 1 [[comment("Every area change plays the quest monster track")]];
    stageBgm : 1;
    noReturnItem : 1;
    dispTimer : 1;
    questEmStatus : 1 [[comment("Was MusicModeFlag")]];
    enemyRevival : 1;
    breeding : 1;
    warm : 1;
    cold : 1;
    day : 1;
    night : 1;
    training : 1;
    mustOrder : 1;
    trainingSeasons : 3;
    tutorial : 1;
    tutorialMessage : 1;
    castleDefence : 1;
    shortClearTimer : 1 [[comment("600-frame countdown after the objective, like Capture / Gather")]];
    fightBgm : 1;
    unk80000000 : 1;
};

// + 0x97 (questfile_bin_format.md 4.4)
bitfield QuestAttrFlags {
    srRequired : 1 [[comment("[Requires SR] (LbQuestHrLimitDisp)")]];
    hardcore : 1 [[comment("quest_hc_is_active")]];
    hardcoreEligible : 1 [[comment("lb_free_chk_hardcore_sub")]];
    gRank : 1 [[comment("quest_is_g_rank; with it CartsOrRewardReduction counts faints")]];
    padding : 3;
    unlimited : 1 [[comment("Unlimited quest (pSigilQuestTexts[2])")]];
};

struct QuestBlock {
    QuestFlags questFlags0 [[comment("Was unk00 / MusicModeFlag / QuestLocaleFlags / TimeFlags")]];
    u8 RankingID [[comment("The quest's stars (hall star grade when questFlags0 bit 12)")]];
    u8 unk05 [[hidden]];
    u16 questFeatureFlags [[comment("Was unk06: 0x40 poogie skill on (poogie_skill_is_active), 0x80 hall condition icon")]];
    u16 RankBand0;
    u16 questIconMode [[comment("Was unk0A: 9 draws the hall icon overlay")]];
    u32 QuestFee;
    u32 RewardMain;
    u32 CartsOrRewardReduction [[comment("Zenny lost per faint (the quest fails when the reward drops below 1); on quests with questAttrFlags.gRank, the faints allowed (QuestWork+0x1C)")]];
    u16 RewardA;
    padding[2];
    u16 rewardB;

    u16 HardHunterRankReq;
    u32 QuestTime [[comment("Frames, 30 per second")]];
    qMapID QuestMap;
    ptr QuestStringsPtr;
    u16 questCourseType [[comment("Was unk2C: 0x3B/3C/5E/7B/B1/B2/BD gate solo / room (quest_blocks_solo_or_requires_room)")]];
    u16 QuestID;
    QuestObj QuestObjectives[3];
    u8 unk48 [[hidden]];
    u8 unk49 [[hidden]];

    // + 0x4A: the lower rank range always comes first, so to join, then to
    // post (checked on the quest dump)
    u16 JoinRankMin;
    u16 JoinRankMax;
    u16 PostRankMin;
    u16 PostRankMax;

    padding[2];
    // + 0x54: quest_init_objectives copies it to the 4th objective slot
    // (QuestWork+0x184, tools/questwork_re/fields_04.tsv)
    QuestObj objective4;

    // + 0x5C: forced equipment
    ForcedEquipment legs;
    ForcedEquipment weapon;
    ForcedEquipment head;
    ForcedEquipment chest;
    ForcedEquipment arms;
    ForcedEquipment waist;

    u32 unk8C [[hidden]];

    // + 0x90: quest and monster variations
    u8 rewardMode [[comment("0-4 (Pax's quest editor labels them)")]];
    u8 monsterVariants[2];
    u8 mapVariant;
    ItemID requiredItemType;
    u8 requiredItemCount;
    QuestAttrFlags questAttrFlags [[comment("Was questVariant1")]];
    u32 questFlags [[comment("Was questVariant2-4: 0x80 zenith BGM (also swaps in the Musou large monster list), 0x2000 G rank; 0x01, 0x04, 0x40, 0x100, 0x220, 0x800, 0x1000, 0x8000 seen")]];
    u32 questConditionBitmask [[comment("The hall condition icons")]];

    u32 allowedEquipBitmask;

    // + 0xA4: rewards focus (a quest file repeats them at 0x4C, 0x54 and 0x58)
    u32 mainPoints;
    u32 subAPoints;
    u32 subBPoints;

    // + 0xB0: what the counter shows, whatever the objective
    ItemID items[3];
    u8 interceptionVariants[3] [[comment("Was monsterVariants2: client MainQuestProp +0xB6 interceptionVariants (mhf-client)")]];
    MonsterID monsters[5];

    padding[0xA];

    u32 questClearsAllowed;

    padding[0x74];

    QuestText questText @ QuestStringsPtr;
};
