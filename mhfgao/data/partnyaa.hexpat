#pragma once

#include <mhfgao/utils/index.pat>

/// Stat numbering of the status screen (pPartnyaTextGroups[13]); the stat curve slots swap 3 and 4 (mhfgao.md Stats)
enum PartnyaaStat : u8 {
    Attack = 0,
    Defense = 1,
    Health = 2,
    Bravery = 3,
    Reflexes = 4,
    Luck = 5
};

/// Special Training row kind: the stat the training raises (mhfgao.md Special Training rows, Ferias npc/partnya_doc)
enum PartnyaaTrainedStat : u8 {
    None = 0,
    Attack = 1,
    Defense = 2,
    Health = 3,
    Bravery = 4,
    Reflexes = 5,
    Luck = 6
};

/// One u16 per stat, in PartnyaaStat order (was U16s<6>.v)
struct PartnyaaStatMultipliers {
    u16 attack;
    u16 defense;
    u16 health;
    u16 bravery;
    u16 reflexes;
    u16 luck;
};

/// [0] total, [1 + stat] per stat (partnyaa_training_total_full / partnyaa_training_stat_full) (was U16s<8>.v)
struct PartnyaaTrainingCaps {
    u16 totalPoints [[comment("Cap of all trained points (was v[0])")]];
    u16 attack [[comment("(was v[1])")]];
    u16 defense [[comment("(was v[2])")]];
    u16 health [[comment("(was v[3])")]];
    u16 bravery [[comment("(was v[4])")]];
    u16 reflexes [[comment("(was v[5])")]];
    u16 luck [[comment("(was v[6])")]];
    u16 unk0E [[comment("The game reads 7 values; 0 on the file (was v[7])")]];
};

struct MhfGaoParamRow {
    float unk00[4] [[comment("Meaning depends on the row and its reader (44 readers, one fixed row each) (was f)")]];
    s32 unk10[4] [[comment("Meaning depends on the row; row 23: a window's width / height at [0] / [1] (was i)")]];
};

struct PresentItem {
    u16 itemId [[comment("Item given as a present (partnyaa_present_menu); 0 ends the list")]];
    u16 unk02 [[comment("No reader (100 on the file) (was value)")]];
};

struct PresentItems {
    PresentItem items[while(rd16($) != 0)] [[comment("(was ItemValues.r)")]];
    u32 end;
};

struct DispatchItem {
    u16 itemId [[comment("Item taken by the soul gathering dispatch (partnyaa_dispatch_menu); 0 ends the list")]];
    u16 souls [[comment("Souls of the trip, passed to partnyaa_set_dispatch_souls (record +0x66) (was value)")]];
};

struct DispatchItems {
    DispatchItem items[while(rd16($) != 0)] [[comment("(was ItemValues.r)")]];
    u32 end;
};

struct TalkLines {
    Str lines[while(rd32($) != 0)] [[comment("[0] = the speaker / line format string, then the quest-departure lines (partnyaa_get_talk_texts, by voice type) (was StrList.e)")]];
    u32 end;
};

struct MhfGaoLevelValue {
    u16 level;
    u16 unk02 [[comment("Read by partnyaa_level_value_reward_roll (0x114B56F0) from the last row whose level <= the Partnyaa level; 100 on every row; role not proven (was value)")]];
};

struct MonsterTargetSphere {
    float height;
    float radius;
};

struct PartnyaaAiTypeRow {
    u8 aiClass;
    u8 unk1;
    u8 unk2;
    u8 unk3;
};

struct PartnyaaActionTrigger {
    u8 startChance;
    u8 chanceStep;
    u8 chanceAfterFire;
    u8 actionKind;
};

struct PartnyaaActionTriggers {
    PartnyaaActionTrigger triggers[19];
};

struct PartnyaaAiChanceRow {
    u8 unk00[7];
    u8 lowHpReactChance;
    u8 unk08[14];
};

struct StatCurveSegment {
    s16 levelCap;
    u16 pad;
    u32 perLevel;
};

struct StatCurveSegments<auto N> {
    StatCurveSegment segments[N] [[comment("(was Rows.r)")]];
};

struct StatCurve {
    u32 count;
    StatCurveSegments<count> *segments : u32;
};

struct PartnyaaStatCurveSet {
    StatCurve attack;
    StatCurve defense;
    StatCurve health;
    StatCurve reflexes;
    StatCurve bravery;
    StatCurve luck;
};

struct StatCurveSetRef {
    if (valid(rd32($)))
        PartnyaaStatCurveSet *set : u32;
    else
        u32 none;
};

/// Bytes 2-7 of a Special Training row, one per stat in PartnyaaStat order (was u8 divisors[6])
struct PartnyaaTrainingDivisors {
    u8 attack;
    u8 defense;
    u8 health;
    u8 bravery;
    u8 reflexes;
    u8 luck;
};

struct PartnyaaSpecialTrainingRow {
    PartnyaaTrainedStat trainedStat [[comment("(was kind)")]];
    u8 unk01;
    PartnyaaTrainingDivisors divisors [[comment("Divide the raw trained value of each stat, 0 counts as 1 (partnyaa_training_total_full, mhfgao.md); the row of kind k keeps its own in byte k + 1")]];
    u16 costItemId;
    u16 costCount;
    u32 unk0C;
};

struct PartnyaaStatGrade {
    u8 growthType;
    PartnyaaStat stat;
    u8 grade;
    u8 pad;
};

struct SkillTreeLevel {
    s16 points [[comment("Threshold; negative tiers carry skill 0")]];
    u16 skillId [[comment("Active skill (pSkillNames)")]];
};

struct SkillTreeRow {
    u16 categoryId [[comment("Tree id (pSkillCategoryNames); 0xFFFF ends the table (rd_mhfgao walks 0x22-byte rows to it, relocates nothing)")]];
    SkillTreeLevel levels[8];
};

struct PartnyaaLuckRollRow {
    u16 maxLuck;
    u16 pad;
    u8 weights[16];
};

MhfGaoParamRow pParamRows[header.paramRowCount] @ header.pParamRows;
StatCurveSetRef pStatCurveSets[header.statCurveSetCount] @ header.pStatCurveSets [[comment("Indexed by growth type ([0] null) (was StatCurveSetRefs.r)")]];
PartnyaaSpecialTrainingRow pSpecialTrainingRows[7] @ header.pSpecialTrainingRows;
PresentItems pPresentItems @ header.pPresentItems;
TalkLines pTalkTexts_0 @ header.pTalkTexts_0;
TalkLines pTalkTexts_1 @ header.pTalkTexts_1;
TalkLines pTalkTexts_2 @ header.pTalkTexts_2;
TalkLines pTalkTexts_3 @ header.pTalkTexts_3;
TalkLines pTalkTexts_4 @ header.pTalkTexts_4;
TalkLines pTalkTexts_5 @ header.pTalkTexts_5;
TalkLines pTalkTexts_6 @ header.pTalkTexts_6;
TalkLines pTalkTexts_7 @ header.pTalkTexts_7;
PartnyaaStatGrade pStatGrades[header.statGradeCount] @ header.pStatGrades;
DispatchItems pDispatchItems @ header.pDispatchItems;
u32 unk0EC[header.unk0ECCount] @ header.unk0EC;
float unk0F0[header.unk0F0Count] @ header.unk0F0;
MonsterTargetSphere pMonsterTargetSpheres[header.monsterTargetSphereCount] @ header.pMonsterTargetSpheres;
float pLowHpRatios[8] @ header.pLowHpRatios;
float pLowHpCooldowns[8] @ header.pLowHpCooldowns;
float unk100[8] @ header.unk100;
PartnyaaAiTypeRow pAiTypeRows[16] @ header.pAiTypeRows;
PartnyaaActionTriggers pActionTriggers[8] @ header.pActionTriggers;
PartnyaaAiChanceRow pAiChanceRows[4] @ header.pAiChanceRows;
Str pSkillNames[header.skillCount] @ header.pSkillNames;
Str pSkillCategoryNames[header.skillCategoryCount] @ header.pSkillCategoryNames;
Str pSkillCategoryHelps[header.skillCategoryHelpCount] @ header.pSkillCategoryHelps;
Str pMelodyEffectNames[header.melodyEffectCount] @ header.pMelodyEffectNames;
PartnyaaStatMultipliers pStatMultipliers @ header.pStatMultipliers;
PartnyaaLuckRollRow pLuckRollRows[header.luckRollRowCount] @ header.pLuckRollRows;
PartnyaaLuckRollRow pSpecialQuestLuckRollRows[header.specialQuestLuckRollRowCount] @ header.pSpecialQuestLuckRollRows;
SkillTreeRow pSkillTrees[header.skillTreeRowCount] @ header.pSkillTrees [[comment("skillTreeRowCount counts the 0xFFFF end row too (no reader of the count). Read by Skill_set_PL instead of mhfdat +0xEC for a Partnyaa (PlayerWork +0x411); row order = activation priority")]];
PartnyaaTrainingCaps pTrainingCaps @ header.pTrainingCaps;
MhfGaoLevelValue pLevelValues[header.levelValueCount] @ header.pLevelValues;
