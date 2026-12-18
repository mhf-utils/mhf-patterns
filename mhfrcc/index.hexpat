// Include standard system and I/O patterns
#include <std/sys.pat>
#include <std/io.pat>

// DEFAULT DISPLAY: Include header pointers and counts
#include <mhfrcc/header.hexpat>

// CONDITIONAL DISPLAY: Include specific modules based on defined flags
#ifdef __DATA_ENTRIES
#include <mhfrcc/data/event_banners.hexpat>
#endif

#ifdef __DATA_ORDER
#include <mhfrcc/data/banner_order.hexpat>
#endif

#ifdef __DATA_STRINGS
#include <mhfrcc/data/menu_texts.hexpat>
#endif
