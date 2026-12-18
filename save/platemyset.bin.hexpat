#pragma endian big
#pragma pattern_limit 65536

#include <save/plate.hexpat>

struct PlateMySet {
    SigilSlot sigils[3] [[comment("Was rows: the set's 3 sigils (plate_myset_system.md PlateMySetEntry)")]];
};

PlateMySet platemyset[40] @ 0x00;
