#pragma once

#include <mhfsqd/utils/index.pat>

struct PrayerStringEntry {
    Str pNameStr;
    Str pDescriptionStr;
    u16 unk08 [[comment("No reader (mhfsqd.md phase 4); index x 10 in the sample")]];
    u16 flags [[comment("mhfsqd_prayer_flag_test; bit 1 traced in kiju_draw_prayer_detail_screen, meaning not established")]];
};

struct SkillShopEntry {
    u16 skill_id;
    u16 unk02 [[comment("No reader (mhfsqd.md phase 4)")]];
    Str skill_name;
    Str skill_description;
    u32 flags [[comment("Bit 0: the entry requires the hunter online (ud_skill_shop_entry_online_check, sqd_structs.py)")]];
};

PrayerStringEntry prayers[counts.prayers] @ header.pPrayers [[name("Prayers")]];
SkillShopEntry skillShop[counts.skillShop] @ header.pSkillShop [[name("Skill Shop")]];
