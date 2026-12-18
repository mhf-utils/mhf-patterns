#pragma once

#include <mhfnav/utils/index.pat>
#include <mhfnav/header.hexpat>

// hunterNavi_claim_task_reward (mhfnav.md "RewardItem types"): Item up to 64 per claim, Zenny via Gold_add (cap 9 999 999),
// GZenny via zenny_gz_add_clamped but only inside the zenny-total block, so a list with type 3 and no type 2 grants nothing
enum RewardType : u16 {
    End = 0,
    Item = 1,
    Zenny = 2,
    GZenny = 3
};

enum ProgressType : u16 {
    None = 0, // inactive, skipped by every reader
    Quest = 1
};

bitfield TabFlags {
    disabled : 1;
    retired : 1 [[comment("Old SR tab: left out of the group overview, no tab-complete message, banner pHunterNaviTexts[0x1F] 'No longer valid.' (mhfnav.md lot C)")]];
    unkBits2to31 : 30 [[comment("No reader (was unk)")]];
};

// How the task's tile is drawn on the tab's board (hunterNavi_draw_task_row_states 0x115A8690 -> hunterNavi_draw_task_row 0x115A8210,
// tiles laid left to right) and whether the task is retired. Sample: first task 0x11, last 0x32 / 0x72 / 0x20, others 0x04 / 0x08
bitfield TaskFlags {
    unkBit0 : 1 [[comment("No reader (mhfnav.md lot A); set on the first task of every tab (was unk0)")]];
    unkBit1 : 1 [[comment("No reader; set on the last task of most tabs (was unk1)")]];
    colourCycleTile : 1 [[comment("Tile drawn in one of 4 frames that cycle with the task position (frames 6 + task % 4) (was rowFrameByIndex)")]];
    unkTileStyle : 1 [[comment("Tile drawn in fixed frame 5 instead of the cycling ones; which tasks get it in game is not identified (was rowFrame5)")]];
    startOrGoalTile : 1 [[comment("Set on the first and last task of every tab; draws frame 4, the same as no style bit (was rowFrame4)")]];
    noLinkToNext : 1 [[comment("No connector drawn after this tile: the end of the tab's chain, set on every tab's last task (row state 0x80, tested as (char)state >= 0) (was rowState80)")]];
    retired : 1 [[comment("0x40: autocompleted, action disabled, no toast, detail shows pHunterNaviTexts[0x1E]")]];
    unkBit7 : 1 [[comment("No reader (was unk7)")]];
};

// Task illustration lookup row: mhfnav_load_task_illustration walks the tab list to the selected task (mhfnav.md) (was NaviCharEntry)
struct TaskIllustrationEntry {
    s8 taskIndex [[comment("-1 ends the list; a lookup list, so a tab can have more entries than tasks")]];
    u8 illustrationOffset [[comment("Illustration archive index = HunterNaviTask.steps[page] +2 word + this (mhfnav_load_task_illustration) (was sefIndexOfs)")]];
};

struct ProgressListEntry {
    u16 taskIndex [[comment("Task whose save byte must have bit 8 set and bit 1 clear")]];
    ProgressType type;
    u16 questId [[comment("Handed to the quest hall filter (mhfnav_progress_list_get_quest_id)")]];
    u16 pad06 [[comment("No reader")]];
};

struct RewardItem {
    u16 pad00;
    RewardType rewardType;
    if (rewardType == RewardType::Item) {
        u16 itemId;
        u16 quantity;
    } else if (rewardType == RewardType::End) {
        u16 unk04;
        u16 unk06;
    } else {
        u16 unused04;
        u16 amount;
    }
};

struct RewardList {
    RewardItem items[while(rd16($ + 2) != 0)];
    RewardItem end;
};

struct RewardRef {
    if (rd32($) != 0)
        RewardList *list : u32;
    else
        u32 none;
};

// Was NaviCharList
struct TaskIllustrationList {
    TaskIllustrationEntry illustrations[while(std::mem::read_signed($, 1) != -1)];
    TaskIllustrationEntry end;
};

struct ArmorParams {
    float headId;
    float bodyId;
    float armId;
    float waistId;
    u32 legId;
    u32 familyStep;
    u32 unused20;
    u32 unk24;
};

struct ArmorDecoParams {
    float headId;
    float bodyId;
    float armId;
    float waistId;
    u32 legId;
    u32 familyStep;
    u32 decoItemId;
    u32 unk24;
};

struct DecoCountParams {
    float decoItemId;
    float unused0C[3];
    u32 unused18;
    u32 unused1C;
    u32 unused20;
    u32 unk24;
};

struct HrParams {
    float unused08[4];
    u32 hrMin;
    u32 unused1C;
    u32 unused20;
    u32 unk24;
};

struct SrParams {
    float unused08[4];
    u32 srMin;
    u32 unused1C;
    u32 unused20;
    u32 unk24;
};

struct GrParams {
    float unused08[4];
    u32 grMin;
    u32 unused1C;
    u32 unused20;
    u32 unk24;
};

struct MonsterParams {
    float unused08[4];
    u32 monsterId;
    u32 unused1C;
    u32 unused20;
    u32 unk24;
};

struct DivaChapterParams {
    float unused08[4];
    u32 storyBit;
    u32 unused1C;
    u32 unused20;
    u32 unk24;
};

struct SrHrParams {
    float unused08[4];
    u32 srMin;
    u32 hrMin;
    u32 unused20;
    u32 unk24;
};

// Tasks whose checker reads no task field (tabs 5 and 9 included, mhfnav.md phase 3): every value here is unread (was RawParams)
struct UnreadTaskParams {
    float unk08[4] [[comment("Was fparams")]];
    u32 unk18 [[comment("Tab 5: 10-200, tab 9: a copy of tab 8's monster ids; no reader (was iparam)")]];
    u32 unk1C [[comment("Was iparam2")]];
    u32 unk20 [[comment("Was itemOrDeco")]];
    u32 unk24;
};

/// Task row; the layout of params depends on the tab and the task index in the pool
struct TaskEntry<auto Tab, auto Pool> {
    u32 task = (addressof(this) - Pool) / 0x28;
    TaskFlags flags;
    u8 pad01;
    u16 pad02;
    u16 unk04 [[comment("No HD reader (mhfnav.md lot A); equals the task index except in tab 3")]];
    u16 rewardIndex [[comment("mhfnav_naviTab_get_task_reward; equals the task index on all 164 tasks")]];
    match (Tab, task) {
        (3, 1 | 2 | 5 | 6): ArmorParams params;
        (11, 3 | 4 | 5 | 6 | 12): ArmorParams params;
        (12, 3 | 6 | 10): ArmorParams params;
        (3, 7 | 8): ArmorDecoParams params;
        (11, 2): DecoCountParams params;
        (1, 6 | 8 | 13 | 14 | 15): HrParams params;
        (2, 7 | 9 | 12 | 14): SrParams params;
        (2, 15): SrHrParams params;
        (12, 8 | 12 | 13): GrParams params;
        (3, 4): MonsterParams params;
        (8, 2 | 3 | 5 | 6 | 8 | 9 | 10 | 12 | 14): MonsterParams params;
        (11, 7 | 8 | 9 | 10 | 11): MonsterParams params;
        (12, 2 | 5 | 9): MonsterParams params;
        (6, 1 | 2 | 5 | 6): DivaChapterParams params;
        (_, _): UnreadTaskParams params;
    }
};

struct NaviTab {
    u32 tab = (addressof(this) - header.pTabs) / 0x24;
    TabFlags flags;
    u32 unk04 [[comment("No reader (was progressTab; equals the tab index)")]];
    u32 nTaskPool = rd32($ + 4);
    u32 pool = rd32($);
    TaskEntry<tab, pool> *pTaskPool[nTaskPool] : u32;
    u32 taskPoolCount;
    u32 nTaskReward = rd32($ + 4);
    RewardRef *pTaskRewardPtrs[nTaskReward] : u32;
    u32 taskRewardCount;
    TaskIllustrationList *pTaskIllustrations : u32 [[comment("Read by mhfnav_load_task_illustration (mhfnav.md) (was pAvailableChars)")]];
    u32 nProgress = rd32($ + 4);
    if (nProgress != 0 && rd32($) != 0)
        ProgressListEntry *pProgressList[nProgress] : u32;
    else
        u32 pProgressListNone;
    u32 progressListCount;
};

/// The 14 tabs are stored contiguously at header.pTabs
NaviTab tabs[14] @ header.pTabs [[name("Navi Tabs")]];
