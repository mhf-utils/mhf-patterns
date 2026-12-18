// was dialogs.hexpat
#pragma once

#include <mhfpac/utils/index.pat>

// The callers of gSetDialogDataCom pass the low byte as type_flags
bitfield DialogBoxStyle {
    boxType : 7 [[comment("g_dialogue_type: 4, 6, 0x15, 0x16, 0x19 reset the choice cursor; those and 5, 0x13, 0x14, 0x17, 0x1B add 2 lines for the choices")]];
    noLineBreak : 1 [[comment("Set: gDialogBreakOnLF = 0")]];
    unkBits8_31 : 24 [[comment("Not read (the callers pass a byte)")]];
};

// One dialog box text, read by id (gSetDialogData, dialogue_show_message_by_id...)
struct DialogTextEntry {
    DialogBoxStyle style [[comment("(was type)")]];
    Str text;
};

struct MessageRow {
    u8 speaker;
    u8 nextIndex;
    u8 altIndex;
    u8 windowKind;
    Str text;
};

struct MessageRows {
    MessageRow messages[while(rd8($) != 0xFF)] [[comment("(was r)")]];
    u8 end;
};

struct TitlePair {
    Str name;
    Str text;
};

// TalkRow +4 (pac_structs.py: 0 ends, 1 two choices, 2 next row; shown as 2 when 0)
enum TalkFlow : u8 {
    End = 0,
    TwoChoices = 1,
    NextRow = 2
};

struct TalkRow {
    Str text;
    TalkFlow flow [[comment("(was kind)")]];
    u8 nextIndex;
    u8 altIndex;
    u8 unk07;
    u32 unk08;
};

struct QuestScenarioTalk {
    u32 speaker;
    Str text;
};

struct QuestScenarioTalkTable {
    QuestScenarioTalk lines[while(rd32($ + 4) != 0)] [[comment("(was e)")]];
    u32 endSpeaker;
    u32 end;
};

struct QuestScenarioTalkRef {
    if (valid(rd32($)))
        QuestScenarioTalkTable *talk : u32 [[comment("(was table)")]];
    else
        u32 none;
};

struct ClanHallHelpRow {
    Str title;
    TextListRef items;
    TextListRef texts;
    u32 unk0C;
    Str text;
    u32 urlIndex;
    u32 unk18;
};

// Switch on Em10TalkRow +0 in em10_cfc5_talk_row_process
enum Em10TalkFlow : u8 {
    NextRow = 0, // em10_talk_row_set(nextRow) then em10_cfc5_talk_row_select_by_progress
    YesNoChoice = 1, // first choice: nextRow, em action 3 or 4 by choiceForAction3
    AutoNext = 2,
    NextRowSameAs0 = 3, // handled like NextRow
    EndingAction5 = 6, // pac_structs.py: ending; the processor comment: em action 5
    EndingAction6 = 7 // pac_structs.py: ending; the processor comment: em action 6
};

struct Em10TalkRow {
    Em10TalkFlow flow [[comment("(was type)")]];
    u8 nextRow [[comment("Next row of NextRow / AutoNext and of the first choice; written to em10 +0x594 (was value)")]];
    u8 secondChoiceRow [[comment("(was nextRow2)")]];
    u8 action3Branch;
    u8 textKind;
    u8 wait;
    u8 unk06;
    u8 unk07;
    Str text;
};

// One page of a help section (help_page_body_draw 0x10349770) (was HelpSubItem)
struct HelpPage {
    u16 unk00 [[comment("0 in 126 of 127 pages; no reader found (was the low half of unk00)")]];
    s16 imageIndex [[comment("Image of the page, -1: none; added to the section's first image (help_page_image_archive_index_get) (was the high half of unk00)")]];
    Str description [[comment("Printed above the separator line (was a)")]];
    Str textInsteadOfImage [[comment("When not empty, printed instead of the image (help_page_content_kind_get) (was b)")]];
};

// One section of a help book, 0x0C bytes (help_page_section_entry_get) (was HelpItem)
struct HelpSection {
    u32 n = rd32($ + 8);
    Str title [[comment("(was name)")]];
    Rows<HelpPage, n> *pages : u32 [[comment("(was subs)")]];
    u32 pageCount [[comment("(was subCount)")]];
};

// was HelpItems
struct HelpSections {
    HelpSection sections[while(rd32($) != 0)] [[comment("(was i)")]];
    u32 end;
};

bitfield HelpSectionImageStart {
    section : 8;
    firstImage : 8 [[comment("Index of the section's first image in imageArchive; the next entry's firstImage bounds it")]];
};

// help_page_image_archive_index_get: byte pairs, 0xFF ends (was U16ListFF)
struct HelpSectionImageStarts {
    HelpSectionImageStart starts[while(rd8($) != 0xFF)] [[comment("(was v)")]];
    u8 end;
};

// One help book (help_page_table_use 0x103486D0, help_page_viewer_*)
struct HelpPageRow {
    Str title [[comment("Drawn by help_page_viewer_title_window_draw (was file)")]];
    Str unk04 [[comment("Empty in all 14 rows; no reader found (was title)")]];
    HelpSections *sections : u32 [[comment("(was items)")]];
    Str imageArchive [[comment("dat/extend/hlp_*.txb, read by help_page_image_load through GetDataFromSimpleArchive (was extra)")]];
    HelpSectionImageStarts *sectionImageStarts : u32 [[comment("(was pages)")]];
    u32 urlIndex;
};

struct HunterNaviStep {
    u32 unk00;
    Str text;
};

struct HunterNaviTask {
    u32 stepN = rd32($ + 12);
    Str title;
    Str text;
    Rows<HunterNaviStep, stepN> *steps : u32;
    u32 stepCount;
};

struct HunterNaviTasks {
    HunterNaviTask tasks[while(rd32($) != 0)] [[comment("(was t)")]];
    u32 end;
};

struct HunterNaviCourseRow {
    Str name;
    Str title;
    HunterNaviTasks *tasks : u32;
};

Rows<DialogTextEntry,count(0x02)> pDialogTexts @ header.ptrs.pDialogTexts;
Rows<MessageRow,count(0x03)> pEm10MessageRows @ header.ptrs.pEm10MessageRows;
if (valid(header.ptrs.pQuestNpcMessageRows_0))
    MessageRows pQuestNpcMessageRows_0 @ header.ptrs.pQuestNpcMessageRows_0;
if (valid(header.ptrs.pQuestNpcMessageRows_1))
    MessageRows pQuestNpcMessageRows_1 @ header.ptrs.pQuestNpcMessageRows_1;
if (valid(header.ptrs.pQuestNpcMessageRows_2))
    MessageRows pQuestNpcMessageRows_2 @ header.ptrs.pQuestNpcMessageRows_2;
if (valid(header.ptrs.pQuestNpcMessageRows_3))
    MessageRows pQuestNpcMessageRows_3 @ header.ptrs.pQuestNpcMessageRows_3;
if (valid(header.ptrs.pQuestNpcMessageRows_4))
    MessageRows pQuestNpcMessageRows_4 @ header.ptrs.pQuestNpcMessageRows_4;
if (valid(header.ptrs.pNpcPartyMessageRows_0))
    MessageRows pNpcPartyMessageRows_0 @ header.ptrs.pNpcPartyMessageRows_0;
if (valid(header.ptrs.pNpcPartyMessageRows_1))
    MessageRows pNpcPartyMessageRows_1 @ header.ptrs.pNpcPartyMessageRows_1;
if (valid(header.ptrs.pNpcPartyMessageRows_2))
    MessageRows pNpcPartyMessageRows_2 @ header.ptrs.pNpcPartyMessageRows_2;
if (valid(header.ptrs.pNpcPartyMessageRows_3))
    MessageRows pNpcPartyMessageRows_3 @ header.ptrs.pNpcPartyMessageRows_3;
if (valid(header.ptrs.pNpcPartyMessageRows_4))
    MessageRows pNpcPartyMessageRows_4 @ header.ptrs.pNpcPartyMessageRows_4;
if (valid(header.ptrs.pNpcPartyMessageRows_5))
    MessageRows pNpcPartyMessageRows_5 @ header.ptrs.pNpcPartyMessageRows_5;
if (valid(header.ptrs.pNpcPartyMessageRows_6))
    MessageRows pNpcPartyMessageRows_6 @ header.ptrs.pNpcPartyMessageRows_6;
if (valid(header.ptrs.pNpcPartyMessageRows_7))
    MessageRows pNpcPartyMessageRows_7 @ header.ptrs.pNpcPartyMessageRows_7;
if (valid(header.ptrs.pNpcPartyMessageRows_8))
    MessageRows pNpcPartyMessageRows_8 @ header.ptrs.pNpcPartyMessageRows_8;
if (valid(header.ptrs.pNpcPartyMessageRows_9))
    MessageRows pNpcPartyMessageRows_9 @ header.ptrs.pNpcPartyMessageRows_9;
if (valid(header.ptrs.pNpcPartyMessageRows_10))
    MessageRows pNpcPartyMessageRows_10 @ header.ptrs.pNpcPartyMessageRows_10;
if (valid(header.ptrs.pNpcPartyMessageRows_11))
    MessageRows pNpcPartyMessageRows_11 @ header.ptrs.pNpcPartyMessageRows_11;
if (valid(header.ptrs.pNpcPartyMessageRows_12))
    MessageRows pNpcPartyMessageRows_12 @ header.ptrs.pNpcPartyMessageRows_12;
if (valid(header.ptrs.pNpcPartyMessageRows_13))
    MessageRows pNpcPartyMessageRows_13 @ header.ptrs.pNpcPartyMessageRows_13;
if (valid(header.ptrs.pNpcPartyMessageRows_14))
    MessageRows pNpcPartyMessageRows_14 @ header.ptrs.pNpcPartyMessageRows_14;
if (valid(header.ptrs.pNpcPartyMessageRows_15))
    MessageRows pNpcPartyMessageRows_15 @ header.ptrs.pNpcPartyMessageRows_15;
if (valid(header.ptrs.pNpcPartyMessageRows_16))
    MessageRows pNpcPartyMessageRows_16 @ header.ptrs.pNpcPartyMessageRows_16;
if (valid(header.ptrs.pNpcPartyMessageRows_17))
    MessageRows pNpcPartyMessageRows_17 @ header.ptrs.pNpcPartyMessageRows_17;
if (valid(header.ptrs.pNpcPartyMessageRows_18))
    MessageRows pNpcPartyMessageRows_18 @ header.ptrs.pNpcPartyMessageRows_18;
if (valid(header.ptrs.pNpcPartyMessageRows_19))
    MessageRows pNpcPartyMessageRows_19 @ header.ptrs.pNpcPartyMessageRows_19;
if (valid(header.ptrs.pNpcPartyMessageRows_20))
    MessageRows pNpcPartyMessageRows_20 @ header.ptrs.pNpcPartyMessageRows_20;
if (valid(header.ptrs.pNpcPartyMessageRows_21))
    MessageRows pNpcPartyMessageRows_21 @ header.ptrs.pNpcPartyMessageRows_21;
if (valid(header.ptrs.pNpcPartyMessageRows_22))
    MessageRows pNpcPartyMessageRows_22 @ header.ptrs.pNpcPartyMessageRows_22;
if (valid(header.ptrs.pNpcPartyMessageRows_23))
    MessageRows pNpcPartyMessageRows_23 @ header.ptrs.pNpcPartyMessageRows_23;
if (valid(header.ptrs.pNpcPartyMessageRows_24))
    MessageRows pNpcPartyMessageRows_24 @ header.ptrs.pNpcPartyMessageRows_24;
if (valid(header.ptrs.pNpcPartyMessageRows_25))
    MessageRows pNpcPartyMessageRows_25 @ header.ptrs.pNpcPartyMessageRows_25;
if (valid(header.ptrs.pNpcPartyMessageRows_26))
    MessageRows pNpcPartyMessageRows_26 @ header.ptrs.pNpcPartyMessageRows_26;
if (valid(header.ptrs.pNpcPartyMessageRows_27))
    MessageRows pNpcPartyMessageRows_27 @ header.ptrs.pNpcPartyMessageRows_27;
if (valid(header.ptrs.pNpcPartyMessageRows_28))
    MessageRows pNpcPartyMessageRows_28 @ header.ptrs.pNpcPartyMessageRows_28;
if (valid(header.ptrs.pNpcPartyMessageRows_29))
    MessageRows pNpcPartyMessageRows_29 @ header.ptrs.pNpcPartyMessageRows_29;
if (valid(header.ptrs.pNpcPartyMessageRows_30))
    MessageRows pNpcPartyMessageRows_30 @ header.ptrs.pNpcPartyMessageRows_30;
if (valid(header.ptrs.pNpcPartyMessageRows_31))
    MessageRows pNpcPartyMessageRows_31 @ header.ptrs.pNpcPartyMessageRows_31;
if (valid(header.ptrs.pNpcPartyMessageRows_32))
    MessageRows pNpcPartyMessageRows_32 @ header.ptrs.pNpcPartyMessageRows_32;
if (valid(header.ptrs.pNpcPartyMessageRows_33))
    MessageRows pNpcPartyMessageRows_33 @ header.ptrs.pNpcPartyMessageRows_33;
if (valid(header.ptrs.pNpcPartyMessageRows_34))
    MessageRows pNpcPartyMessageRows_34 @ header.ptrs.pNpcPartyMessageRows_34;
if (valid(header.ptrs.pNpcPartyMessageRows_35))
    MessageRows pNpcPartyMessageRows_35 @ header.ptrs.pNpcPartyMessageRows_35;
if (valid(header.ptrs.pNpcPartyMessageRows_36))
    MessageRows pNpcPartyMessageRows_36 @ header.ptrs.pNpcPartyMessageRows_36;
if (valid(header.ptrs.pNpcPartyMessageRows_37))
    MessageRows pNpcPartyMessageRows_37 @ header.ptrs.pNpcPartyMessageRows_37;
if (valid(header.ptrs.pNpcPartyMessageRows_38))
    MessageRows pNpcPartyMessageRows_38 @ header.ptrs.pNpcPartyMessageRows_38;
if (valid(header.ptrs.pNpcPartyMessageRows_39))
    MessageRows pNpcPartyMessageRows_39 @ header.ptrs.pNpcPartyMessageRows_39;
if (valid(header.ptrs.pNpcPartyMessageRows_40))
    MessageRows pNpcPartyMessageRows_40 @ header.ptrs.pNpcPartyMessageRows_40;
if (valid(header.ptrs.pNpcPartyMessageRows_41))
    MessageRows pNpcPartyMessageRows_41 @ header.ptrs.pNpcPartyMessageRows_41;
if (valid(header.ptrs.pNpcPartyMessageRows_42))
    MessageRows pNpcPartyMessageRows_42 @ header.ptrs.pNpcPartyMessageRows_42;
if (valid(header.ptrs.pNpcPartyMessageRows_43))
    MessageRows pNpcPartyMessageRows_43 @ header.ptrs.pNpcPartyMessageRows_43;
Rows<TitlePair,0x1A7> pTitleTexts @ header.ptrs.pTitleTexts;
Rows<HunterNaviCourseRow,14> pHunterNaviCourseRows @ header.ptrs.pHunterNaviCourseRows;
Rows<TextRow<3>,count(0x35)> pHunterNaviRankTexts @ header.ptrs.pHunterNaviRankTexts;
Rows<TalkRow,count(0x29)> pGuideFelyneTalkRows @ header.ptrs.pGuideFelyneTalkRows;
Rows<TalkRow,count(0x2A)> pArrivalTalkRows @ header.ptrs.pArrivalTalkRows;
Rows<TalkRow,count(0x2D)> pTowerLoreTalkRows @ header.ptrs.pTowerLoreTalkRows;
Rows<TalkRow,count(0x2E)> pRescuedFelyneTalkRows @ header.ptrs.pRescuedFelyneTalkRows;
Rows<QuestScenarioTalkRef,count(0x30)> pQuestScenarioTalkTables @ header.ptrs.pQuestScenarioTalkTables;
Rows<TalkRow,count(0x31)> pMasterTalkRows @ header.ptrs.pMasterTalkRows;
Rows<ClanHallHelpRow,count(0x32)> pClanHallHelpRows @ header.ptrs.pClanHallHelpRows;
Rows<Em10TalkRow,count(0x33)> pEm10TalkRowsMale @ header.ptrs.pEm10TalkRowsMale;
Rows<Em10TalkRow,count(0x34)> pEm10TalkRowsFemale @ header.ptrs.pEm10TalkRowsFemale;
Rows<TalkRow,count(0x36)> pFelyneThanksTalkRows @ header.ptrs.pFelyneThanksTalkRows;
Rows<HelpPageRow,count(0x37)> pHelpPages @ header.ptrs.pHelpPages [[comment("(was pHelpPageTable)")]];
