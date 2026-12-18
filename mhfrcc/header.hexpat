#pragma once

#include <misc/types.pat>

struct mhfrcc_header {
    ptr pEventBanners [[name("Event Banners Pointer"), comment("Was pData")]];
    u32 eventBannerCount [[name("Number of event banners"), comment("Was lenData")]];
    ptr pMenuTexts    [[name("Menu Texts Pointer"), comment("Was pStrings")]];
    u32 menuTextCount [[name("Number of menu texts"), comment("Was lenStrings")]];
    ptr pBannerOrder  [[name("Banner Display Order Pointer"), comment("Was pOrder")]];
};

mhfrcc_header header @ 0x00 [[name("mhfrcc Header")]];
