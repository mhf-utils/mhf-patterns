// was guide_topics.hexpat
#pragma once

#include <mhfpac/utils/index.pat>

struct GuideTopic {
    u32 conditionCase;
    u16 altConditionCase;
    u16 unk06;
    u16 bodyPageCount;
    u16 unk0A;
    u32 bodyTextIndex;
    Str title;
};

struct GuideTopics {
    GuideTopic topics[while(rd32($ + 0x10) != 0)] [[comment("(was t)")]];
    u8 end[0x14];
};

struct GuideTopicsRef {
    GuideTopics *topics : u32;
};

struct GuideTopicTables {
    GuideTopicsRef tables[while(rd32($) != 0)] [[inline]];
    u32 end;
};

// Listed by jumbo_board_build_page (0x1049A8C0) when both condition and flag hold, 8 per page (jumbo_board.md 2)
struct JumboArticle {
    u32 questConditionCase [[comment("0: always; < 0x59 quest_flag_condition_by_case, >= 0x59 quest_flag_condition_special (0x103fe3f0) (was condition)")]];
    u32 eventFlag [[comment("0: always; else a save event-flag bit (< 0x380 flag_0x64 array, higher ctx 0x23B58 + 0x184); hidden with gIgnoreSaveOptionFlags (was flag)")]];
    Str title;
    Str text;
};

struct JumboArticleTableRef {
    u32 index = ($ - header.ptrs.pJumboArticleTables) / 4;
    u32 n = rd16(header.ptrs.pJumboArticleCounts + index * 2);
    Rows<JumboArticle, n> *articles : u32 [[comment("(was table)")]];
};

Rows<JumboArticleTableRef,6> pJumboArticleTables @ header.ptrs.pJumboArticleTables;
GuideTopicTables pGuideTopicTables @ header.ptrs.pGuideTopicTables;
GuideTopicTables pFacilityGuideTopicTables @ header.ptrs.pFacilityGuideTopicTables;
GuideTopicTables pLoreGuideTopicTables @ header.ptrs.pLoreGuideTopicTables;
GuideTopicTables pDailyGuideTopicTables @ header.ptrs.pDailyGuideTopicTables;
