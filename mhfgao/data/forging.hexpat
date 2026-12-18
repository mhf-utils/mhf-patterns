#pragma once

#include <mhfgao/utils/index.pat>

struct CraftMaterial {
    u16 itemId;
    u16 count;
    padding[4];
};

/// Player equip type codes used by the Partnyaa tables (mhfgao.md); 0xFF ends a forging table
enum PartnyaaEquipType : u8 {
    Head = 2,
    Body = 3,
    Weapon = 6,
    End = 0xFF
};

struct ForgingRecipe {
    PartnyaaEquipType equipType;
    u8 purchasable;
    u16 equipId;
    CraftMaterial materials[4];
    u16 unk24;
    padding[2];
    u16 hrRequired;
    u16 unk2A;
    u8 previewable;
    padding[3];
    u8 unk30;
    padding[3];
    u8 unk34;
    padding[3];
};

ForgingRecipe pArmorForging[header.armorForgingCount] @ header.pArmorForging;
ForgingRecipe pPremiumArmorForging[header.premiumArmorForgingCount] @ header.pPremiumArmorForging;
ForgingRecipe pWeaponForging[header.weaponForgingCount] @ header.pWeaponForging;
ForgingRecipe pPremiumWeaponForging[header.premiumWeaponForgingCount] @ header.pPremiumWeaponForging;
