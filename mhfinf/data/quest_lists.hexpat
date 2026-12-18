#pragma once

#include <mhfinf/utils/index.pat>

// Quest ids ending at 0 (quest_menu_dispatcher 0x1037C730 and the list readers below) (was IdList)
struct QuestIdList {
    u16 questIds[while(rd16($) != 0)];
    u16 end;
};

struct QuestIdListPtr {
    if (rd32($) == 0)
        u32 none;
    else
        QuestIdList *list : u32;
};

// Was IdLists
struct QuestIdLists<auto N> {
    QuestIdListPtr lists[N];
};

QuestIdLists<listCount(0)> pCounterQuestLists @ header.ptrs.pCounterQuestLists [[comment("gLbSetQuestTable (0x10427C20) uses all 8")]];
QuestIdLists<listCount(1)> pTutorialQuestLists @ header.ptrs.pTutorialQuestLists [[comment("Cases 0x1D-0x22: Hunter Life Basics ... Delivery is also important (quest_menu_dispatcher 0x1037C730)")]];
QuestIdLists<listCount(2)> pQuestOrderLists @ header.ptrs.pQuestOrderLists [[comment("Case 2: Quest Orders / Training Support, fewer lists below HR 14 (quest_menu_dispatcher 0x1037C730)")]];
QuestIdLists<listCount(3)> pHr1QuestLists @ header.ptrs.pHr1QuestLists [[comment("Case 5 HR1-30 (lists 0-2); list 3 is also Luxury Quests (case 8) (quest_menu_dispatcher 0x1037C730)")]];
QuestIdLists<listCount(4)> pHr31QuestLists @ header.ptrs.pHr31QuestLists [[comment("Case 6 HR31-99, first 3 lists; list 3 Luxury (case 8) (quest_menu_dispatcher 0x1037C730)")]];
QuestIdLists<listCount(5)> pHr31QuestListsB @ header.ptrs.pHr31QuestListsB [[comment("Case 6, the other 3 lists; list 3 Luxury (case 8) (quest_menu_dispatcher 0x1037C730)")]];
QuestIdLists<listCount(6)> pHr100QuestLists @ header.ptrs.pHr100QuestLists [[comment("Case 7 HR100+ (lists 0-2); list 3 Luxury (case 8) (quest_menu_dispatcher 0x1037C730)")]];
QuestIdLists<listCount(7)> pPremiumQuestLists @ header.ptrs.pPremiumQuestLists [[comment("Cases 0 and 1, Premium Quests (mhfinf_get_id_list_from_section7) (quest_menu_dispatcher 0x1037C730)")]];
QuestIdLists<listCount(8)> pBenefitQuestLists @ header.ptrs.pBenefitQuestLists [[comment("Case 0x26 list 0 Paw Coins / Yearly Benefits; case 0x68 list 1 Ribbon, Merit & Armor (quest_menu_dispatcher 0x1037C730)")]];
QuestIdLists<listCount(9)> pHrRankingRewardLists @ header.ptrs.pHrRankingRewardLists [[comment("Case 0x27 list 0, HR Ranking Rewards (quest_menu_dispatcher 0x1037C730)")]];
QuestIdLists<listCount(10)> pHuntingTechniqueQuestLists @ header.ptrs.pHuntingTechniqueQuestLists [[comment("List 0: one id drawn for a guild search request (mhfinf_pick_random_quest_section10 0x1071B740); lists 1-3 repeat it, no reader")]];
QuestIdLists<listCount(11)> pSpecialHuntQuestLists @ header.ptrs.pSpecialHuntQuestLists [[comment("Case 0x3E list 0 Gathering, 0x66 list 1 G Experience, 0x67 list 12 Zenith Monster Quests (quest_menu_dispatcher 0x1037C730)")]];
QuestIdLists<listCount(12)> pCategoryQuestLists @ header.ptrs.pCategoryQuestLists [[comment("Cases 0x33-0x3C, locale off: Gou, Gou Qualification, Training, Special, Memo, Gear Acquisition, G Deco, Skill Cuff, Long Term, Hunting Skill (quest_menu_dispatcher 0x1037C730)")]];
QuestIdLists<listCount(13)> pLocaleA0QuestLists @ header.ptrs.pLocaleA0QuestLists [[comment("Cases 0x33-0x3C for locale 0xA0 / 0xA5 (quest_menu_dispatcher 0x1037C730)")]];
QuestIdLists<listCount(14)> pLocaleA1QuestLists @ header.ptrs.pLocaleA1QuestLists [[comment("Cases 0x33-0x3C for locale 0xA1 / 0xA6 (quest_menu_dispatcher 0x1037C730)")]];
QuestIdLists<listCount(15)> pLocaleA2QuestLists @ header.ptrs.pLocaleA2QuestLists [[comment("Cases 0x33-0x3C for locale 0xA2 / 0xA7 (quest_menu_dispatcher 0x1037C730)")]];
QuestIdLists<listCount(16)> pWeaponSoulQuestLists @ header.ptrs.pWeaponSoulQuestLists [[comment("Case 0x42 list 0, Weapon Souls & Hiden (quest_menu_dispatcher 0x1037C730)")]];
QuestIdLists<listCount(17)> pHuntingRoadQuestLists @ header.ptrs.pHuntingRoadQuestLists [[comment("Case 0x6C Hunting Road; gIsQuestMusouDure (0x101CFD00) scans list 2 (quest_menu_dispatcher 0x1037C730)")]];
QuestIdLists<listCount(18)> pSuperiorQuestLists @ header.ptrs.pSuperiorQuestLists [[comment("Case 0x46 list 0, Superior Quests (quest_menu_dispatcher 0x1037C730)")]];
QuestIdLists<listCount(19)> pRewardTabQuestLists @ header.ptrs.pRewardTabQuestLists [[comment("Cases 0x47-0x4E: HRP/SRP, Zenny/Materials, Weapons, Armor, Decorations, HR Tests, My Missions, Diva (quest_menu_dispatcher 0x1037C730)")]];
QuestIdLists<listCount(20)> pGRewardTabQuestLists @ header.ptrs.pGRewardTabQuestLists [[comment("Cases 0x4F-0x55 (lists 0-6): GRP/GSRP, G Zenny, Weapons, Armor, Decorations, Hunter Navi, Diva (quest_menu_dispatcher 0x1037C730)")]];
QuestIdLists<listCount(21)> pFestaRewardQuestLists @ header.ptrs.pFestaRewardQuestLists [[comment("Cases 0x56-0x5A lists 1-5 (HRP, Zenny/Materials, Weapons, Armor, Decorations); case 0x5E list 0 (quest_menu_dispatcher 0x1037C730)")]];
QuestIdLists<listCount(22)> pFestaHrQuestLists @ header.ptrs.pFestaHrQuestLists [[comment("Case 0x5B HR1-30 (lists 0-5), 0x5C HR31-99 (6-12), 0x5D HR100+ (13) (quest_menu_dispatcher 0x1037C730)")]];
QuestIdLists<listCount(23)> pBlockedQuestLists @ header.ptrs.pBlockedQuestLists [[comment("mhfinf_is_quest_allowed_section23 (0x10AFF2F0) allows a quest only when it is in none of the lists; one null pointer")]];
QuestIdLists<listCount(24)> pExoticQuestLists @ header.ptrs.pExoticQuestLists [[comment("Case 0x69 Exotic, 0x6A G Exotic, 0x6B Burst & Origin (quest_menu_dispatcher 0x1037C730)")]];
QuestIdLists<listCount(25)> pDailyQuestLists @ header.ptrs.pDailyQuestLists [[comment("Cases 0x74 and 0x75, Daily Quests (mhfinf_is_quest_in_section25_list 0x10424100) (quest_menu_dispatcher 0x1037C730)")]];
QuestIdLists<listCount(26)> pNewWeaponQuestList @ header.ptrs.pNewWeaponQuestList [[comment("New Weapon Type Acquisition quests (mhfinf_is_in_section26_quest_list 0x108F0BD0)")]];
QuestIdLists<listCount(27)> pGearAcquisitionQuestLists @ header.ptrs.pGearAcquisitionQuestLists [[comment("Case 0x77, Gear Acquisition Quests (quest_menu_dispatcher 0x1037C730)")]];
