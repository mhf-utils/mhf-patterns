#pragma once

#include <mhfemd/utils/index.pat>

struct EmDamageRateRow {
    u16 rate[8] [[comment("Percent (50 / 100 / 200). Column from the damage-source bits (em_damage_rate_by_flags, last set bit wins): 0x2 -> 0, 0x1 -> 1, 0x100 -> 2, 0x4 -> 3, 0x10 -> 4, 0x80 -> 5, 0x40 -> 6, 0x20 -> 7")]];
    u16 monsterId [[comment("Low byte matched with the target's byte +3 (em_damage_rate_get 0x10AFA590); no row = 100, ids 0x85-0x87, 0x89, 0x8A always 99")]];
};

EmDamageRateRow damageRates[counts.damageRateRowCount] @ header.pDamageRates [[name("Damage Rates")]];
