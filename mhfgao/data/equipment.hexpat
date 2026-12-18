#pragma once

#include <mhfgao/utils/index.pat>

struct SkillPoint {
    u8 skillId;
    s8 points;
};

/// Weapon type codes (player numbering); Partnyaa weapon rows use these two only (mhfgao.md)
enum PartnyaaWeaponType : u8 {
    GreatSword = 0,
    Hammer = 2
};

struct ArmorData {
    u16 modelIdMale [[comment("-1 in the first s16 ends the table (rd_mhfgao). modelId indexes pArmorModelPartMasks, not the row")]];
    u16 modelIdFemale;
    u8 equipableBy;
    u8 rarity;
    u8 maxLevel;
    u8 unk07;
    u16 motionSoundVariant [[comment("Body rows: sound variant (< 9) of motion sound events of kind 2 (partnyaa_motion_sound_events, mhfgao.md); head rows: no reader (was unk08)")]];
    u16 unk0A;
    u32 zennyCost;
    u16 unk10;
    u16 baseDefense;
    s8 fireRes;
    s8 waterRes;
    s8 thunderRes;
    s8 dragonRes;
    s8 iceRes;
    u8 upgradeCoef;
    u8 upgradeCostRow [[comment("Row of mhfdat armorUpgradeCostPercent (x7 + upgrade level, clamped 15): partnyaa_armor_sell_price (0x10BAB4C0) = (zennyCost + zennyCost * pct / 100) / 2 (mhfgao.md)")]];
    u8 baseSlots;
    u8 maxSlots;
    u8 postFesti;
    u16 showNextLevel;
    u16 equipId;
    u16 unk22;
    u32 unk24;
    u16 unk28;
    SkillPoint skills[5];
    u32 armorType;
    u16 weaponHiden;
    u16 decoItemId;
    u16 towerSlots;
    u8 gRank;
    u8 unk3F;
    u32 appPrice;
    u16 unk44;
    u16 zenithSkill;
};

struct MeleeWeaponData {
    u16 modelId [[comment("-1 ends the table (rd_mhfgao). modelId indexes pWeaponSoundIds and gPartnyaaWeaponTypeByModel, not the row")]];
    u8 rarity;
    PartnyaaWeaponType weaponType [[comment("Packed by modelId into gPartnyaaWeaponTypeByModel (partnyaa_build_weapon_type_table)")]];
    u32 zennyCost;
    u8 sharpnessId;
    u8 sharpnessMax;
    u16 rawDamage;
    u16 defense;
    s8 affinity;
    u8 elementId;
    u8 elementDamage;
    u8 ailmentId;
    u8 ailmentDamage;
    u8 slots;
    u8 weaponAttribute;
    u8 unk15;
    u16 upgradePath;
    u16 otherModelId;
    u8 equipType;
    u8 unk1B;
    u32 length;
    u32 weaponCategory;
    u16 visualEffects;
    u16 g50ParamId;
    u8 gRank;
    u8 unk29;
    u8 unk2A;
    u8 unk2B;
    u32 unk2C;
    u16 zenithSkill;
    padding[2];
};

struct ArmorRows {
    ArmorData pieces[while(rd16($) != 0xFFFF)] [[comment("(was r)")]];
    u16 end;
};

struct WeaponRows {
    MeleeWeaponData weapons[while(rd16($) != 0xFFFF)] [[comment("(was r)")]];
    u16 end;
};

struct PartnyaaDescription {
    Str lines[4] [[comment("Null pointers allowed, but line 0 must not be null: in pArmorDescriptions a null line 0 ends the table (rd_mhfgao rd:84-101)")]];
};

struct WeaponDescriptions<auto N> {
    PartnyaaDescription descriptions[N] [[comment("One per pWeaponRows row, relocated in step with the rows (rd_mhfgao rd:117-133) (was r)")]];
    u32 end;
};

struct Descriptions {
    PartnyaaDescription descriptions[while(rd32($) != 0)] [[comment("(was r)")]];
    u32 end;
};

/// One count per appearance part (was U16s<8>.v)
struct AppearancePartCounts {
    u16 unk00[2];
    u16 head [[comment("partnyaa_build_appearance_parts resets a head index >= it to 0 (was v[2]); equal to the head row count is inferred")]];
    u16 body [[comment("Same for the body index (was v[3]); equal to the body row count is inferred")]];
    u16 unk08[4] [[comment("6, 37 above, then 3, 3, 257, 0: no proven role")]];
};

/// Header 0x030, indexed by equip type (was U32s<6>.v)
struct ArmorRowsByEquipType {
    u32 unk00[2];
    u32 head [[comment("Equip type 2: = pHeadRows (was v[2])")]];
    u32 body [[comment("Equip type 3: = pBodyRows (was v[3])")]];
    u32 unk10[2];
};

/// Header 0x034, indexed by equip type (was U32s<8>.v)
struct NamesByEquipType {
    u32 unk00[2];
    u32 head [[comment("Equip type 2: = pHeadNames (was v[2])")]];
    u32 body [[comment("Equip type 3: = pBodyNames (was v[3])")]];
    u32 unk10[2];
    u32 weapon [[comment("Equip type 6: = pWeaponNames (was v[6])")]];
    u32 unk1C;
};

/// Header 0x038: 5 name-table pointers, no reader (was U32s<5>.v)
struct Unk038NameTables {
    u32 headNames [[comment("= pHeadNames on the file (data check, no reader) (was v[0])")]];
    u32 bodyNames [[comment("= pBodyNames on the file (data check, no reader) (was v[1])")]];
    u32 unk08[3] [[comment("0 on the file")]];
};

AppearancePartCounts pAppearancePartCounts @ header.pAppearancePartCounts;
ArmorRows pHeadRows @ header.pHeadRows;
ArmorRows pBodyRows @ header.pBodyRows;
Str pHeadNames[rows(header.pHeadRows,0x48)] @ header.pHeadNames [[comment("Exactly one pointer per head row, no terminator")]];
Str pBodyNames[rows(header.pBodyRows,0x48)] @ header.pBodyNames [[comment("Exactly one pointer per body row, no terminator")]];
Descriptions pArmorDescriptions @ header.pArmorDescriptions [[comment("All head descriptions, then all body descriptions, then a record whose first pointer is 0 (rd_mhfgao rd:84-101)")]];
WeaponRows pWeaponRows @ header.pWeaponRows;
Str pWeaponNames[rows(header.pWeaponRows,0x34)] @ header.pWeaponNames [[comment("Exactly one pointer per weapon row, no terminator")]];
WeaponDescriptions<rows(header.pWeaponRows,0x34)> pWeaponDescriptions @ header.pWeaponDescriptions;
ArmorRowsByEquipType pArmorRowsByEquipType @ header.pArmorRowsByEquipType;
NamesByEquipType pNamesByEquipType @ header.pNamesByEquipType;
Unk038NameTables unk038 @ header.unk038;
u32 pArmorModelPartMasks[header.armorModelCount] @ header.pArmorModelPartMasks [[comment("Indexed by ArmorData.modelIdMale, not by row. Bit n = mesh part n covered (no fur colour); partnyaa_set_part_color uses head & 0xA131 | body & 0x5ECE")]];
u16 pWeaponSoundIds[header.weaponModelCount] @ header.pWeaponSoundIds [[comment("Indexed by MeleeWeaponData.modelId, not by row: number in sound/o_we%04d.snd (weapon_sound_load_step 0x10b482c0)")]];
u8 pGroundSoundTypes[header.groundSoundCount] @ header.pGroundSoundTypes [[comment("[mapId * 12 + work+0x2009]: sound variant (0 / 5-8) of motion sound events of kind 1 (partnyaa_motion_sound_events)")]];
