// was order.hexpat
#pragma once

// Banner indexes in display order: mhfrcc_build_visible_entry_list (0x113F93A0) walks the first 7 and keeps, up to 4,
// those whose event is running (was order)
u8 bannerOrder[header.eventBannerCount] @ header.pBannerOrder [[name("Banner Display Order")]];
