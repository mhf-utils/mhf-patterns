// was strings.hexpat
#pragma once

#include <mhfrcc/utils/index.pat>

// Rotation Contents menu texts, read by index: 1 / 3 the mode label (mhfrcc_get_mode_string), 4 the warp prompt,
// 7 the same line in the Novice Lobby for banners 1 and 5, 5 / 6 the detail-mode arrows (mhfrcc_render_entry_strings);
// 0 a dash, 2 not read (was stringDataPtrs)
RString menuTexts[header.menuTextCount] @ header.pMenuTexts [[name("Menu Texts")]];
