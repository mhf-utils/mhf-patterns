#pragma endian little
#pragma pattern_limit 5000000
#pragma array_limit 10000

#include <misc/ItemIDs.hexpat>
#include <save/equip.hexpat>
#include <save/navi.hexpat>

struct ItemStack {
    ItemID item;
    s16 count;
    u32 unk04;
};

struct EquipSetSlots {
    u16 weapon;
    u16 legs;
    u16 head;
    u16 chest;
    u16 arms;
    u16 waist;
};

struct OptionFlags {
    u16 easyOperationFlags;
    u16 huntSupportFlags;
    u16 cameraFlags;
    u16 questModeDefaultFlags;
    u16 lobbyFlags;
    u8  unk0A[50];
    u16 rastaFlags;
    u8  unk3E[4];
    u16 rastaLowRankFlags;
    u8  unk44[6];
    u16 rastaChatFlags;
    u8  unk4C[14];
    u16 legendRastaFlags;
    u16 halkFlags;
    u8  unk5E[6];
    u16 partnerFlags;
    u16 partnyaaFlags;
    u16 transcendFlags;
    u16 eventInfoFlags;
};

struct PoogieStats {
    u8 intelligenceLevel;
    u8 agilityLevel;
    u8 willpowerLevel;
};

// Save copy of GameWork's MytraData (0xF0 bytes, Lb_mytra_Save copies it back to save +0x1fc64). Field names
// after the GameContextFlags fields of mhfo-hd.dll (mytra_*).
struct MytraData {
    s32 isInitFlag;
    u8  eventBits[66];               // mytra_event_bits: Lb_mytra_GetEvent / lb_mytra_get_event_from_save bit array
    u16 poogieSkillCuffs[6];         // mytra_pig_skill_cuff_item_ids
    u16 pigEx2Counters;              // mytra_pig_ex2_counters
    u8  unk54;
    PoogieStats poogieStats[3];
    u8  pigProgressAndBoardBits[5];  // mytra_pig_progress_and_board_bits
    u8  unk63[3];
    u16 catShopGrades;               // mytra_cat_shop_grades
    u8  unk68[0x2E];
    u8  catErrandRankAndKind;        // mytra_cat_errand_rank_and_kind
    u8  catShopAdjustStates[5];      // mytra_cat_shop_adjust_states
    u8  catShopTargetSelectors[5];   // mytra_cat_shop_target_selectors: rerolled daily by mytra_cat_shop_targets_daily_reroll
    u8  unkA1[0x19];
    u8  catShopStateBits[10];        // mytra_cat_shop_state_bits (highest bit seen 0x4E)
    u16 managerCostumesPacked;       // mytra_manager_costumes_packed
    u16 managerClothesPointsPacked;  // mytra_manager_clothes_points_packed
    u8  unkC8[8];
    u8  poogieFeedState[3];          // mytra_poogie_feed_state
    u8  unkD3[0xC];
    u8  managerNameIndices[3];       // mytra_manager_name_indices
    s8  sisterFavor[3];
    s8  sisterGauge2[3];
    u8  unkE8[3];
    u8  stampPointsPacked;           // mytra_stamp_points_packed
    u8  unkEC[4];
};

bitfield HidenFlags {
    style      : 4;
    unk4       : 2;
    useInQuest : 1;
    owned      : 1;
};

bitfield PioneerBase {
    level        : 3;
    type         : 5;
    working      : 1;
    deteriorated : 1;
    built        : 1;
    unk11        : 5;
};

struct ArenaPet {
    u32 battleMinutes;
    u16 wins [[comment("Was countA (client ArenaPetRecord.wins)")]];
    u16 losses [[comment("Was countB (client ArenaPetRecord.losses)")]];
    s16 conditionPoints;
    u16 monster;
    u16 size;
    u8  unk0E[9];
    s8  tameness;
    s8  condition;
    s8  fightingLevel;
    u8  unk1A[2];
};

struct Halk {
    u8   ownedBooks[11];
    u8   unk0B[0x35];
    u8   fullnessDay[3];
    u8   flags;
    u8   intimacyCarry;
    u8   trainingCarry;
    u8   training;
    u8   unk47[3];
    u8   bookPity;
    u8   unk4B[5];
    char name[7];
    u8   fullness;
    u8   level;
    u8   intimacy;
    u8   health;
    u8   attack;
    u8   defense;
    u8   intellect;
    u8   books[3] [[comment("The equipped Halk skill ids: copied to pl_halkSkillIds when the Halk enters a quest (save_image_layout.md, 2026-12-15)")]];
    u8   unk61;
    u8   elementNone;
    u8   elementFire;
    u8   elementThunder;
    u8   elementWater;
    u8   elementIce;
    u8   elementDragon;
    u8   statusSleep;
    u8   statusParalysis;
    u8   statusPoison;
};

struct GalleryPiece {
    u16 furniture;
    u16 unk02;
    u8  link;
    u8  flags;
    u8  unk06[14];
};

struct GalleryLuck {
    u16 color;
    u16 furnitureKind;
    u16 place;
    u16 series;
    u16 placementRule [[comment("Was rule (client GalleryLuckEntry.placement_rule)")]];
    u16 luckText [[comment("Was result (client GalleryLuckEntry.luck_text)")]];
};

struct GalleryEvaluation {
    u32 flags;
    s32 score[4];
    s32 coolPoints[4];
    s32 cutePoints[4];
    u32 unk34;
    u8  rank[4];
    u8  comment[4];
    u8  tip[4];
    u8  unk44[4];
    GalleryLuck luck[4];
};

bitfield RentedToolGrades {
    appraisalTicket   : 1;
    decorDerbyTicket  : 1;
    decorDerbyTicketG : 1;
    wateringCan2      : 1;
    wateringCan3      : 1;
    broom2            : 1;
    broom3            : 1;
    bugnet2           : 1;
    bugnet3           : 1;
    bbqSpit2          : 1;
    bbqSpit3          : 1;
    pickaxe2          : 1;
    pickaxe3          : 1;
    meowkaPot2        : 1;
    meowkaPot3        : 1;
    furnitureDisplay1 : 1;
    furnitureDisplay2 : 1;
    furnitureDisplay3 : 1;
    furnitureDisplay4 : 1;
    furnitureDisplay5 : 1;
    gardenCoupon      : 1;
    unused            : 11;
};

struct RentedToolUses {
    s8 wateringCan;
    s8 broom;
    s8 bbqSpit;
    s8 pickaxe;
    s8 bugnet;
    s8 meowkaPot;
};

struct DivaStoryProgress {
    u8  chapter;
    u8  episode;
    u8  step;
    u8  objectiveCount;
    ItemID pendingRewardItem;
    u8  unk06[2];
};

struct DivaStory {
    u8  chapterClearFlags[16];
    u8  clearedEpisodes[128];
    DivaStoryProgress progress[2];
    s16 liking;
    u16 giftCount;
    u32 songTimeHigh;
    u32 songTime;
    u8  pendingRewardCounts[4];
    u8  unkB0[4];
};

bitfield LegendRastaBits {
    flora   : 1;
    ginel   : 1;
    natasha : 1;
    tiara   : 1;
    yuwel   : 1;
    frau    : 1;
    taizou  : 1;
    ria     : 1;
    keith   : 1;
    chilka  : 1;
    edward  : 1;
    leila   : 1;
    chloe   : 1;
    graham  : 1;
    unused  : 2;
};

struct LegendRastaStoryFlags {
    LegendRastaBits firstStoryCleared;
    LegendRastaBits genericStoryClearedToday;
    LegendRastaBits storyDoneToday;
    LegendRastaBits joinsNextQuest;
};

struct ResetDate {
    u8 year;
    u8 month;
    u8 day;
};

bitfield LegendRastaPersonalItems {
    lifepowder      : 1;
    detoxPowder     : 1;
    awakeningPowder : 1;
    paralysisPowder : 1;
    terrainPowder   : 1;
    demonFlute      : 1;
    armorFlute      : 1;
    poisonKnife     : 1;
    sleepKnife      : 1;
    paralysisKnife  : 1;
    revivalBall     : 1;
    unused          : 21;
};

struct LegendRastaContract {
    char name[0x12];
    u16  loadout;
    u16  npc;
    LegendRastaPersonalItems normalItems;
};

struct HunterNavi {
    NaviHeaderFlags flags;
    padding[7];
    NaviTab tabs[8];
};

struct PlayerLevel {
    s16 key;
    s16 level;
};

bitfield TranscendEffect {
    exp    : 24;
    depth  : 7;
    locked : 1;
};

// 16 rows of 0x20 bytes, active flag at +0x19 (save_image_layout.md, 2026-12-15)
struct NpcRequestItemRow {
    u8 unk00[0x19];
    u8 active;
    u8 unk1A[6];
};

struct PresetName {
    char name[20];
};

struct PresetItems {
    ItemID items[30];
};

struct PresetQuantities {
    u8 quantities[30];
};

Gender gender @ 0x51;
char name[16] @ 0x58;
u32 hrp @ 0xAC;
u32 zenny @ 0xB0;
u8 eventFlagWords[0x70] @ 0xB4 [[comment("Was questCompletedHr. The event flag words: event ids below 0x380 are bits of the u16 words here (word = id >> 4); ids from 0x380 up use the word at file 0x23D2C + (id >> 4) * 2 (save +0x23CDC, save_image_layout.md, 2026-12-15)")]];
OptionFlags optionFlags @ 0xB4;

EquipSlot equipmentBox[4500] @ 0x124;
ItemStack itemBox[7000] @ 0x11A64;

u32 questClearedBits[10] @ 0x1F524 [[comment("Was progressFlagBits[8]: one bit per entry of the client's 313-id quest table 0x11858518 (quest_id_save_flag_is_set / quest_clear_bit_set, save_image_layout.md, 2026-12-15)")]];
u32 playtime @ 0x1F564;
EquipSlot equipped[6] @ 0x1F608;
u8 saveVersion @ 0x1F669;
u8 characterCommentPrefix[3] @ 0x1F6B0;
char characterComment[0x62] @ 0x1F6B3 [[comment("The profile comment: profile_comment_edit_open / menu_soft_keyboard_profile_text_edit edit 0x62 bytes (was 0x1D long, save_image_layout.md, 2026-12-15)")]];
WeaponClass weaponClass @ 0x1F715;
EquipSetSlots equipSet @ 0x1F716 [[comment("Equipment box index of each equipped part: equip_box + equipped_box_indices[0] = weapon (equipped_box_indices, read by 96 functions, save_image_layout.md, 2026-12-15)")]];
u16 legacyMonsterLargestSizes[128] @ 0x1F762 [[comment("Legacy monster records (save_image_layout.md, 2026-12-15)")]];
u16 legacyMonsterSmallestSizes[128] @ 0x1F862;
u16 legacyMonsterSlayCounts[128] @ 0x1F962;
u16 legacyMonsterCaptureCounts[128] @ 0x1FA62;
u16 absRanSuuSeeds[4] @ 0x1F722;
u8 houseTier[5] @ 0x1FB6C;
MytraData mytra @ 0x1FCB4;

u32 hunterGemColorTime @ 0x1FDA4;
u32 hunterGemRainbowTime @ 0x1FDA8;
u32 hunterGemMainteTime @ 0x1FDAC;
u16 hunterGemPoints[7] @ 0x1FDB0;
u16 hunterGemPoint8 @ 0x1FDBE;
u16 hunterGemSkills[6] @ 0x1FDC0;
u8 hunterGemColor @ 0x1FDCC;
u8 hunterGemLevel @ 0x1FDCD;

u32 rastaUnlockBits @ 0x1FDDC;
u8 rastaGuildLoyalty @ 0x1FDE0;
u8 rastaGuildCred @ 0x1FDE1;
u8 rastaHuntOrderClearedBits[6] @ 0x1FDE2 [[comment("Was rastaHuntBits (client save +0x1FD92 rasta_hunt_order_cleared_bits)")]];

u16 hr @ 0x1FDF6 [[comment("Plain in the file; in memory mhfo-hd.dll keeps it XORed (GameContextFlags.hunter_rank_xor ^ g_hunter_rank_xor_key)")]];
u8 currentSeason @ 0x1FDF8;
u8 currentDay @ 0x1FDF9;
u32 grp @ 0x1FDFC;
u8 itemObtainedBits[0xC0] @ 0x1FE04 [[comment("Was itemFlagBits (client save +0x1FDB4 item_obtained_bits, u32[48])")]];
u8 symbolColorId @ 0x1FEC6;
u8 bukkaHuntRecordCountdown @ 0x1FEC7 [[comment("Decremented by bukka_count_up; its ring of 5 x 16 ids follows (save_image_layout.md, 2026-12-15)")]];

PioneerBase pioneerBases[20] @ 0x1FF18;
u32 pioneerWageLockHour @ 0x1FF40;
u32 pioneerLastVisitHour @ 0x1FF44;
u16 pioneerBuildPoints @ 0x1FF48;
u8 pioneerMap @ 0x1FF56;
u8 pioneerQuestDifficulty @ 0x1FF57;
u8 pioneerWage @ 0x1FF58;
u16 pioneerPublicMinutes @ 0x1FF5A;

u32 gZenny @ 0x1FF64;
u8 grEntryFlag @ 0x1FF68;
LegendRastaContract legendRastaContract0 @ 0x1FFA6;
u8 onlineMarkExtraIconIds[3] @ 0x1FFC1;
u8 greatSlayingEntryBits @ 0x2000B [[comment("Great Slaying entry (save_image_layout.md, 2026-12-15)")]];
u32 greatSlayingEntryExpireTime @ 0x2000C;
u32 greatSlayingRegistrationEventId @ 0x20010;
u32 hasyuCPoints @ 0x20014;

ArenaPet arenaPets[3] @ 0x20098;
u16 arenaTotalWins @ 0x200EC [[comment("Was arenaCounts[0] (save_image_layout.md arena_total_wins, 2026-12-15); the param_1 == 0 branch also adds to ArenaPetRecord.wins")]];
u16 arenaTotalLosses @ 0x200EE [[comment("Was arenaCounts[1] (arena_total_losses)")]];
u32 arenaTotalMinutes @ 0x200F0;

s32 dojoTrainingPoints @ 0x200F4;
NpcRequestItemRow npcRequestItemRows[16] @ 0x2010C;
s32 dojoBestScores[28] @ 0x20394;
u32 dojoBestTimes[28] @ 0x20438 [[comment("Best clear times in g_dojoQuestTimeLimits (0x11886d60) order: quests 101-109, 201-205, 10001-10009, 10101-10105 (save_image_layout.md, 2026-12-15)")]];
u32 pendingStoryFlagGrantBits @ 0x204BC [[comment("Copied bit by bit into the story flags by quest_sync_post_gr_unlock_flags")]];

u32 cp @ 0x212E4;
u32 famousPoints @ 0x212E8;
u8 reputationRankMax @ 0x212EC;
u32 postBoostTime @ 0x21372 [[comment("0xFFFFFFFF for a new character; sent by lb_post_boost_time_try_send")]];
u8 chestArmorSwayType @ 0x21376;
Halk halk @ 0x2137C;
EquipSetSlots lobbyEquipSet @ 0x21548;
u8 lobbyEquipMode @ 0x21554;
u16 everydayPresentLastDate @ 0x21560 [[comment("Packed Japan-time date of the smithy's daily present")]];

GalleryPiece galleryPieces[50] @ 0x2232C;
RentedToolGrades rentedToolGrades @ 0x22C4C;
u16 loungePoints @ 0x22C54;
u32 gardenFlags @ 0x22C58;
u32 meowkaPotRentedBits @ 0x22C5C;
u32 gardenDirtyFlags @ 0x22C60;
ItemID meowkaPotItems[6] @ 0x22C68;
RentedToolUses rentedToolUses @ 0x22C74;
u8 goocooFarmRemodelRows[3] @ 0x22C84 [[comment("Ground, bed, pool: rows of the mhfdat goocooRemodel tables (save_image_layout.md, 2026-12-15)")]];
u8 meowkaPotStages[6] @ 0x22C96;
GalleryEvaluation galleryEvaluation @ 0x22C9C;
u16 ryoudanPoints @ 0x22D16;
u8 hasUnreadMail @ 0x22D18 [[comment("Non-zero at login turns the mail notice icon on")]];
DivaStory divaStory @ 0x22D58;
u16 huntingMedalClaimedMilestoneBits[171] @ 0x22E0C [[comment("By mhfdat huntingMedalMilestones slot column (save_image_layout.md, 2026-12-15)")]];
u16 selectedTitleId @ 0x23012 [[comment("Was title (client save +0x22FC2 selected_title_id)")]];

LegendRastaStoryFlags legendRastaStory @ 0x2385C;
HunterNavi hunterNavi @ 0x23868;
ResetDate legendRastaStoryResetDate @ 0x23980;
s32 towerDuremudiraArrivalsTier0 @ 0x23A88 [[comment("Arrivals at the Duremudira floor, district 1 (duremudira_tower.md)")]];
PlayerLevel playerLevels[20] @ 0x23A8C;
TranscendEffect transcendEffects[20] @ 0x23B20;
LegendRastaPersonalItems legendRastaContract0Urgent @ 0x23B70;
u8 lockOnCamera @ 0x23BA7;
s32 towerDuremudiraArrivalsTier1 @ 0x23BA8 [[comment("District 2")]];
LegendRastaContract legendRastaContract1 @ 0x23BBA;
LegendRastaPersonalItems legendRastaContract1Urgent @ 0x23BD4;
u32 secretBookSrp[14] @ 0x23C0C;
HidenFlags secretBookFlags[14] @ 0x23C4C;
u8 secretBookEffectBases[14] @ 0x23C5C;

u8 keyQuestFlag[8] @ 0x23D20;
u8 eventFlagWordsHigh[0x80] @ 0x23D2C [[comment("Was questCompletedGr: the event flag words of ids from 0x380 up, word at 0x23D2C + (id >> 4) * 2, so only the bytes from 0x23D9C (ids 0x380-0x38F, town_event_gate_flags) are reached that way (save_image_layout.md)")]];
u16 secretBookMissionClearCount @ 0x23DAC;
u8 myMissionKills @ 0x23DAE;
u16 divaSkill @ 0x23DB8;
s16 divaSkillUses @ 0x23DBA;
LegendRastaContract legendRastaContract2 @ 0x23DDA;
LegendRastaPersonalItems legendRastaContract2Urgent @ 0x23DF4;
u8 storageGuideExtreme @ 0x23E41;
u8 itemBoxExtraPages @ 0x23E42;
u8 equipBoxExtraPages @ 0x23E43;
// Spawns, not kills (hunting_road.md, save_image_layout.md, 2026-12-15)
u32 roadDure1Spawns @ 0x23E64 [[comment("Was duremudiraSlays")]];
u32 roadDure2Spawns @ 0x23E68 [[comment("Was monster91Slays")]];
u32 whiteFatalisSpawns @ 0x23E6C [[comment("Was whiteFatalisSlays")]];

ItemStack pouchItems[20] @ 0x23E78;
ItemStack pouchAmmo[10] @ 0x23F18;
PresetName presetNames[24] @ 0x23F68;
PresetItems presetItems[24] @ 0x24148;
PresetQuantities presetQuantities[24] @ 0x246E8;

