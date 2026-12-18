#pragma once

#include <std/core.pat>
#include <std/mem.pat>
#include <mhfpac/utils/reads_counts_arrays.pat>

struct CStr {
    char s[while(std::mem::read_unsigned($, 1) != 0)];
    padding[1];
} [[sealed, format("fmt_cstr")]];

fn fmt_cstr(ref CStr c) { return c.s; };

struct Str {
    if (valid(rd32($)))
        CStr *s : u32;
    else
        u32 none;
} [[sealed, format("fmt_str")]];

fn fmt_str(ref Str x) {
    if (std::core::has_member(x, "s"))
        return x.s.s;
    return "";
};

// A list of texts ended by a 0 pointer; the game reads it by index (was StrList)
struct TextList {
    Str texts[while(rd32($) != 0)] [[comment("(was e)")]];
    u32 end;
};

// was StrListRef
struct TextListRef {
    if (valid(rd32($)))
        TextList *textList : u32 [[comment("(was list)")]];
    else
        u32 none;
};

// A list of TextList pointers ended by a 0 pointer (was Group)
struct TextListGroup {
    TextListRef textLists[while(rd32($) != 0)] [[comment("(was e)")]];
    u32 end;
};

// was GroupRef
struct TextListGroupRef {
    if (valid(rd32($)))
        TextListGroup *textListGroup : u32 [[comment("(was group)")]];
    else
        u32 none;
};

// A list of TextListGroup pointers ended by a 0 pointer (was Group3)
struct TextListGroupList {
    TextListGroupRef textListGroups[while(rd32($) != 0)] [[comment("(was e)")]];
    u32 end;
};

// N texts read together (was StrRow)
struct TextRow<auto N> {
    Str texts[N] [[comment("(was e)")]];
};

// Rows of N texts ended by a row starting with a 0 pointer (was StrRows)
struct TextRows<auto N> {
    TextRow<N> textRows[while(rd32($) != 0)] [[comment("(was r)")]];
    u32 end;
};
