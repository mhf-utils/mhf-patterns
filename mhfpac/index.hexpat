// Include standard system and I/O patterns
#include <std/sys.pat>
#include <std/io.pat>

// DEFAULT DISPLAY: Include header pointer table
#include <mhfpac/header.hexpat>

#ifdef __DECOMPILE
#include <mhfpac/decompile.hexpat>
#endif

// CONDITIONAL DISPLAY: Include specific modules based on defined flags
#ifdef __DATA_CRAFTING
#include <mhfpac/data/workshop_upgrades_npc_requests.hexpat>
#endif

#ifdef __DATA_DIALOGS
#include <mhfpac/data/dialogs_talks_titles_help_navi.hexpat>
#endif

#ifdef __DATA_FIXED_TEXTS
#include <mhfpac/data/menu_rows_and_labels.hexpat>
#endif

#ifdef __DATA_GUIDE_TOPICS
#include <mhfpac/data/guide_topics_jumbo_articles.hexpat>
#endif

#ifdef __DATA_KEY_CONFIG
#include <mhfpac/data/key_config.hexpat>
#endif

#ifdef __DATA_PLAYER
#include <mhfpac/data/appearance_notices_recipes.hexpat>
#endif

#ifdef __DATA_TEXT_GROUPS
#include <mhfpac/data/text_list_groups.hexpat>
#endif

#ifdef __DATA_TEXT_LISTS
#include <mhfpac/data/text_lists.hexpat>
#endif

#ifdef __DATA_UI_TABLES
#include <mhfpac/data/counts_panels_labels_wallpapers.hexpat>
#endif
