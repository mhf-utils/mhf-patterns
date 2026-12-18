#pragma once

#include <mhfpac/utils/index.pat>

struct KeyNameEntry {
    Str name;
    u32 inputCode [[comment("The pad button bit or key code this name is shown for; keyconfig_key_name_find searches table 1 by it (was value)")]];
};

struct KeyNameTable<auto N> {
    KeyNameEntry keyNames[N] [[comment("(was e)")]];
};

struct KeyNameTableRef {
    u32 index = ($ - header.ptrs.pKeyNameTables) / 4;
    u32 n = rd16(header.ptrs.pKeyNameCounts + index * 2);
    KeyNameTable<n> *keyNames : u32 [[comment("(was table)")]];
};

struct KeyNameTables {
    KeyNameTableRef tables[while(rd32($) != 0)] [[inline]];
    u32 end;
};

bitfield KeyConfigTreeRowFlags {
    skipDefaultPadMatch : 1 [[comment("Set: the default pad binding is not matched nor highlighted (pac_structs.py)")]];
    unkBits1_7 : 7;
};

struct KeyConfigTreeRow {
    Str name;
    u32 padInput;
    u32 unk08;
    u32 unk0C;
    u8 unk10;
    KeyConfigTreeRowFlags defaultPadMatch [[comment("(was skipPadBind)")]];
    u16 selectId;
    u32 actionKeyId [[comment("Natural input key id of the action (0..0x15B, NaturalInputKeyBlock index): keyconfig_menu_pressed_action_scan polls gGetMHFNaturalInputSubFunction with it (was id)")]];
};

struct KeyConfigTreeRows {
    KeyConfigTreeRow actions[while(rd32($) != 0)] [[comment("(was r)")]];
    u32 end;
};

struct KeyConfigTreeRowsRef {
    if (valid(rd32($)))
        KeyConfigTreeRows *actions : u32 [[comment("(was rows)")]];
    else
        u32 none;
};

// keyconfig_select_action_tree reads tree[categoryRow]
struct KeyConfigTree {
    KeyConfigTreeRowsRef actionsByCategory[count(0x10)] [[comment("(was tables)")]];
};

struct KeyConfigTreeRef {
    if (valid(rd32($)))
        KeyConfigTree *tree : u32;
    else
        u32 none;
};

struct KeyConfigRow {
    Str name;
    s16 actionGroup;
    s16 iconIndex;
    s16 iconX;
    u16 unk0A [[comment("No reader found (was id)")]];
    u16 typeId [[comment("Id of the keyboard layout / control type / pad layout / category the row stands for: the key config edit work keeps it, keyconfig_find_row_by_type_id searches it; layouts index pKeyboardKeyConfigTrees / pKeyConfigTrees with it")]];
    u16 menuEnable;
};

// No HD reader: the values are described, the meanings are unknown
struct KeyConfigRecord {
    u32 unk00 [[comment("A bit: 0x04000000; the movement table also 0x08000000 / 0x02000000 (was category)")]];
    u32 unk04 [[comment("One bit, 0x01-0x80 (was flag)")]];
    u32 unk08;
    u32 unk0C [[comment("Always 3 (was constant3)")]];
    u32 unk10;
    u32 unk14;
    u32 padInput;
};

// No HD reader: the values are described, the meanings are unknown
struct KeyConfigWideRecord {
    u32 unk00 [[comment("Always 0x10")]];
    u32 unk04 [[comment("0x04000000 (was category)")]];
    u32 unk08 [[comment("0xFF6, 0x800 or 0x3F6 (was bits08)")]];
    u32 unk0C [[comment("(was number0C)")]];
    u32 unk10;
    u32 unk14;
    u32 unk18 [[comment("0x1800, 0x400 or 0xA000 (was bits18)")]];
    u32 unk1C;
    u32 unk20;
};

struct KeyConfigRecordTableRef {
    u32 index = ($ - header.ptrs.pKeyConfigRecordTables) / 4;
    u32 n = rd8(header.ptrs.pKeyConfigRecordCounts + index);
    Rows<KeyConfigRecord, n> *records : u32 [[comment("(was table)")]];
};

struct InputSequenceRow {
    u8 inputs[16];
};

struct InputSequenceTableRef {
    u32 index = ($ - header.ptrs.pInputSequenceTables) / 4;
    u32 n = rd8(header.ptrs.pInputSequenceRowCounts + index);
    Rows<InputSequenceRow, n> *sequences : u32 [[comment("(was table)")]];
};

KeyNameTables pKeyNameTables @ header.ptrs.pKeyNameTables;
TextRows<2> pKeyActionTexts @ header.ptrs.pKeyActionTexts;
TextRows<2> pKeyActionTextsNoAutoCamera @ header.ptrs.pKeyActionTextsNoAutoCamera [[comment("(was pKeyActionTexts2)")]];
Rows<KeyConfigTreeRef,5> pKeyConfigTrees @ header.ptrs.pKeyConfigTrees;
Rows<KeyConfigTreeRef,8> pKeyboardKeyConfigTrees @ header.ptrs.pKeyboardKeyConfigTrees [[comment("(was pKeyConfigTrees2)")]];
Rows<KeyConfigRow,count(0x11)> pKeyLayoutRows @ header.ptrs.pKeyLayoutRows;
Rows<KeyConfigRow,count(0x12)> pControlTypeRows @ header.ptrs.pControlTypeRows;
Rows<KeyConfigRow,count(0x13)> pPadLayoutRows @ header.ptrs.pPadLayoutRows;
Rows<KeyConfigRow,count(0x14)> pKeyConfigCategoryRows @ header.ptrs.pKeyConfigCategoryRows;
Rows<KeyConfigRecordTableRef,count(0x15)> pKeyConfigRecordTables @ header.ptrs.pKeyConfigRecordTables;
U8s<count(0x15)> pKeyConfigRecordCounts @ header.ptrs.pKeyConfigRecordCounts;
Rows<KeyConfigWideRecord,12> pKeyConfigRecords @ header.ptrs.pKeyConfigRecords;
Rows<InputSequenceTableRef,count(0x18)> pInputSequenceTables @ header.ptrs.pInputSequenceTables;
U8s<count(0x18)> pInputSequenceRowCounts @ header.ptrs.pInputSequenceRowCounts;
TextListGroupList pKeyBindingNameGroups @ header.ptrs.pKeyBindingNameGroups;
