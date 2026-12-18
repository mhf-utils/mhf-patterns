#pragma once

#include <mhfsqd/utils/index.pat>

struct Section14Entry {
    u32 unk00;
    Str pData1;
    Str pData2;
};

u8 activeMonsters[counts.activeMonsters] @ header.pActiveMonsters [[name("Active Monsters"), comment("Monster ids labelled pDivaDefenseRewardTexts[9] by ud_monster_list_label")]];
u16 section13[counts.section13] @ header.pSection13 [[name("Section 13"), comment("No reader (mhfsqd.md phase 4)")]];
Section14Entry section14[counts.section14] @ header.pSection14 [[name("Section 14"), comment("No reader (mhfsqd.md phase 4); name / effect-text rows")]];
