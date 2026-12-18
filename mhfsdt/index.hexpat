// Include standard system and I/O patterns
#include <std/sys.pat>
#include <std/io.pat>

#include <mhfsdt/utils/index.pat>

// Type definitions for the tables the descriptors point to. They are included
// before the descriptor table, which links to them when the flag is enabled
#ifdef __DATA_SHELL_ATTACKS
#include <mhfsdt/data/shell_attacks.hexpat>
#endif

#ifdef __DATA_SHELL_TUNING
#include <mhfsdt/data/shell_tuning.hexpat>
#endif

#ifdef __DATA_HIT_VOLUMES
#include <mhfsdt/data/hit_volumes.hexpat>
#endif

#ifdef __DATA_OWNER_TUNING
#include <mhfsdt/data/owner_tuning.hexpat>
#endif

// DEFAULT DISPLAY: the shell owner table
#include <mhfsdt/descriptors.hexpat>

#ifdef __DATA_SINGLE_OWNER_VIEW
#include <mhfsdt/data/single_owner_view.hexpat>
#endif
