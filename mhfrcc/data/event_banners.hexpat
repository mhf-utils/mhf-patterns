// was entries.hexpat
#pragma once

#include <mhfrcc/utils/index.pat>

// Read through the selected banner by mhfrcc_selected_entry_warp_allowed (0x113F8B00) and mhfrcc_render_entry_strings (0x113F8F20) (was flags)
bitfield BannerFlags {
    noWarp : 1 [[comment("Confirm cannot warp to this event (error sound) and the '{k03}Return to the Reception' line is not drawn")]];
    unkBits1to31 : 31 [[comment("No reader; 0 in the sample")]];
};

// One Rotation Contents banner per event: Pallone, Conquest, Festa, tournament, Tower, Diva Defense, MezFes
// (mhfrcc_bin_format.md, sample titles). The game hardcodes two indexes: 1 (Conquest: countdown, detail mode,
// blocked in the Novice Lobby) and 5 (Diva Defense: alternate warp point, blocked in the Novice Lobby) (was Entry)
struct EventBanner {
    BannerFlags flags;
    s16      diva_x;
    s16      diva_y;
    s16      diva_z;
    s16      diva_rot;
    s16      player_pos_x;
    s16      player_pos_y;
    s16      player_pos_z;
    s16      player_rot;
    RString  pTitle;
    RString  pDescription;
    RString  pDetailTitle [[comment("Event detail mode title (mhfrcc_render_conquest_entry); only banner 1 can enter that mode, its text is the guild Conquest title; the others hold a dash (was pExtend1, pGuildConquestTitle)")]];
    RString  pDetailText [[comment("Event detail mode body; on banner 1 the countdown format (time left, target monster, support condition) (was pExtend2, pConquestCountdownFormat)")]];
};

EventBanner eventBanners[header.eventBannerCount] @ header.pEventBanners [[name("Event Banners"), comment("Was entries")]];
