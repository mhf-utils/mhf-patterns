// was shell_kind_owners.pat (was kind_owner.pat)
#pragma once

// Owner of a group of shells: the descriptor id (slot +4 of a shell, key of mhfsdt_find_descriptor_by_id),
// i.e. the player weapon code or monster code that spawns those attacks / projectiles. Values not listed
// here show as numbers (was the s16 kind)
enum ShellOwner : s16 {
    GenericMelee                 = 0, // Player: generic melee weapon hits (rows 4 / 5 / 0x60 / 0x61 = kicks)
    BowgunAmmo                   = 6, // Player: bowgun ammo (only owner looked up by weapon_type, offset_get: WeaponType 1 HBG / 5 LBG)
    BowArrows                    = 24, // Player: Bow arrow shell (row = arrow / shot type)
    LongSwordSpiritRelease       = 85, // Player: Long Sword Spirit Release / sword crystal blast
    Rukodiora                    = 99, // Rukodiora (em99)
    Tonfa                        = 100, // Player: Tonfa shells
    SwitchAxeFAttacks            = 106, // Player: Switch Axe F attack shells
    SwitchAxeFSecondary          = 107, // Player: Switch Axe F secondary shells
    SharedEffectShells           = 108, // Player: shared effect shells (Bow Rising Dragon, wide-area items, LS / GS extra shells)
    Hyujikiki                    = 110, // Hyujikiki (em110)
    MidogaronFamily              = 111, // Midogaron family (em91 Kamu/Nono Orugaron, em111)
    AbioruguFamily               = 112, // Abiorugu family (em104 Abiorugu / Giaorugu)
    MiRu                         = 113, // Mi-Ru (em113)
    MagnetSpikeAttacks           = 120, // Player: Magnet Spike attack shells
    MagnetSpikeMagnets           = 121, // Player: Magnet Spike magnet shells (also ended / reacted on the magnetized monster)
    Forokururu                   = 125, // Forokururu (em125)
    Diorex                       = 127, // Diorex (em127)
    GarubaDaora                  = 128, // Garuba Daora (em128)
    Varusaburosu                 = 130, // Varusaburosu (em130)
    Gureadomosu                  = 139, // Gureadomosu (em139)
    GlobalTuningHarudomerugu     = 140, // Global Table D (owner_tuning) values (monster hit frame windows, stagger, part break, transcend...), also Harudomerugu (em140)
    Toridcless                   = 141, // Toridcless (em141)
    Gasurabazura                 = 142, // Gasurabazura (em142)
    DuremudiraBlock2             = 145, // Duremudira Block 2 (em145)
    Zinogre                      = 146, // Zinogre / Stygian Zinogre (em146, em153)
    Deviljho                     = 147, // Deviljho / Savage Deviljho (em147, em155)
    Brachydios                   = 148, // Brachydios (em148)
    ToaTesukatora                = 150, // Toa Tesukatora (em150)
    Barioth                      = 151, // Barioth (em151)
    Uragaan                      = 152, // Uragaan (em152)
    SharedMonsterShells          = 154, // Shared monster shell (mostly Guanzorumu em154; also White Fatalis, Inagami, Egyurasu...)
    Voljang                      = 158, // Voljang (em158)
    Nargacuga                    = 159, // Nargacuga / Blinking Nargacuga (em159, em163)
    Keoaruboru                   = 160, // Keoaruboru (em160)
    Zenaserisu                   = 161, // Zenaserisu (em161)
    GoreMagala                   = 162, // Gore Magala (em162)
    ShagaruMagala                = 164, // Shagaru Magala (em164)
    Amatsu                       = 165, // Amatsu (em165)
    Eruzerion                    = 166, // Eruzerion (em166)
    MusouDuremudira              = 167, // Musou Duremudira (em167)
    Seregios                     = 169, // Seregios (em169)
    Bogabadorumu                 = 170, // Bogabadorumu / Musou Bogabadorumu (em170, em172)
    BlueBarrel                   = 171, // Blue Barrel (em171, act set shared with em157)
    MusouBogabadorumu            = 172, // Musou Bogabadorumu (em172)
    MusouZerureusu               = 174, // Musou Zerureusu (em174)
    Rappy                        = 175, // Rappy (id 175, get_hzv_info only)
    SharedMonsterShells300       = 300, // Shared monster shell (Daimyo Hermitaur, Rukodiora, Pariapuria, Lavasioth...)
    Kirin                        = 302, // Kirin (em33)
    SharedRathFamilyShells       = 303, // Shared monster shell (Rathian/Rathalos family, Odibatorasu, Gypceros, Chameleos...)
    Hypnocatrice                 = 304, // Hypnocatrice (em74)
    SharedEspinasBlangongaShells = 305, // Shared monster shell (Espinas, Blangonga...)
    AkuraVashimu                 = 306, // Akura Vashimu (em83)
    Tigrex                       = 307, // Tigrex (em76)
    Khezu                        = 315, // Khezu (em15)
    Gravios                      = 317, // Gravios (em17)
    Plesioth                     = 321, // Plesioth (em21)
    WhiteFatalis                 = 371, // White Fatalis (em71)
    Doragyurosu                  = 395, // Doragyurosu (em95)
    TaikunZamuza                 = 403, // Taikun Zamuza (em103)
    Anorupatisu                  = 409, // Anorupatisu (em109)
    Baruragaru                   = 421, // Baruragaru (em121)
    Inagami                      = 429, // Inagami (em129)
    Harudomerugu                 = 440, // Harudomerugu (em140)
    ToridclessZenith             = 441, // Toridcless (em141), Zenith/D7C code
    GasurabazuraZenith           = 442, // Gasurabazura (em142), Zenith
    TowerGimmick00               = 500, // Tower gimmick object (em133 object slot, objEmSubType 0, spawned from code 0x111A-0x111D) (was ObjectSubType0)
    TowerGimmick02               = 502, // Tower gimmick object (em133 object slot, objEmSubType 2, spawned from code 0x111A-0x111D) (was ObjectSubType2)
    TowerGimmick03               = 503, // Tower gimmick object (em133 object slot, objEmSubType 3, spawned from code 0x111A-0x111D) (was ObjectSubType3)
    TowerGimmick04               = 504, // Tower gimmick object (em133 object slot, objEmSubType 4, spawned from code 0x111A-0x111D) (was ObjectSubType4)
    TowerGimmick05               = 505, // Tower gimmick object (em133 object slot, objEmSubType 5, spawned from code 0x111A-0x111D) (was ObjectSubType5)
    TowerHazardEmitters          = 506, // Tower gimmick object (em133 object slot, objEmSubType 6, spawned from code 0x111A-0x111D); em133_obj06_emitters_fire_update / emitter_fire (was ObjectSubType6)
    TowerGimmick07               = 507, // Tower gimmick object (em133 object slot, objEmSubType 7, spawned from code 0x111A-0x111D) (was ObjectSubType7)
    TowerGimmick08               = 508, // Tower gimmick object (em133 object slot, objEmSubType 8, spawned from code 0x111A-0x111D) (was ObjectSubType8)
    TowerGimmick09               = 509, // Tower gimmick object (em133 object slot, objEmSubType 9, spawned from code 0x111A-0x111D) (was ObjectSubType9)
    TowerGimmick10               = 510, // Tower gimmick object (em133 object slot, objEmSubType 10, spawned from code 0x111A-0x111D) (was ObjectSubType10)
    TowerGimmick11               = 511, // Tower gimmick object (em133 object slot, objEmSubType 11, spawned from code 0x111A-0x111D) (was ObjectSubType11)
    TowerGimmick12               = 512, // Tower gimmick object (em133 object slot, objEmSubType 12, spawned from code 0x111A-0x111D) (was ObjectSubType12)
    TowerGimmick13               = 513, // Tower gimmick object (em133 object slot, objEmSubType 13, spawned from code 0x111A-0x111D) (was ObjectSubType13)
    TowerSiegeCannon             = 514, // Tower gimmick object (em133 object slot, objEmSubType 14, spawned from code 0x111A-0x111D); em133_obj14_cannon_fire; used through player acts 0xD8 / 0xD9 (em133_obj14_user_act_d8_d9_check, em133_siege_aim_angles_clamp) (was ObjectSubType14)
    TowerAimedSiegeWeapon        = 515, // Tower gimmick object (em133 object slot, objEmSubType 15, spawned from code 0x111A-0x111D); em133_obj15_aim_angle_lerp; used through player acts 0xE6-0xE8 (was ObjectSubType15)
    TowerGimmick16               = 516, // Tower gimmick object (em133 object slot, objEmSubType 16, spawned from code 0x111A-0x111D) (was ObjectSubType16)
    TowerGimmick18               = 518, // Tower gimmick object (em133 object slot, objEmSubType 18, spawned from code 0x111A-0x111D) (was ObjectSubType18)
    TowerGimmick19               = 519, // Tower gimmick object (em133 object slot, objEmSubType 19, spawned from code 0x111A-0x111D) (was ObjectSubType19)
    TowerGimmick20               = 520, // Tower gimmick object (em133 object slot, objEmSubType 20, spawned from code 0x111A-0x111D) (was ObjectSubType20)
    TowerGimmick22               = 522, // Tower gimmick object (em133 object slot, objEmSubType 22, spawned from code 0x111A-0x111D) (was ObjectSubType22)
    TowerGimmick24               = 524, // Tower gimmick object (em133 object slot, objEmSubType 24, spawned from code 0x111A-0x111D) (was ObjectSubType24)
    TowerGimmick28               = 528, // Tower gimmick object (em133 object slot, objEmSubType 28, spawned from code 0x111A-0x111D) (was ObjectSubType28)
    TowerPulseEmitter            = 529, // Tower gimmick object (em133 object slot, objEmSubType 29, spawned from code 0x111A-0x111D); em133_obj29_cb_countdown / cb_fire: fires a pulse on a countdown, sends tower messages (was ObjectSubType29)
    TowerGimmick31               = 531, // Tower gimmick object (em133 object slot, objEmSubType 31, spawned from code 0x111A-0x111D) (was ObjectSubType31)
    TowerGimmick32               = 532, // Tower gimmick object (em133 object slot, objEmSubType 32, spawned from code 0x111A-0x111D) (was ObjectSubType32)
    TowerGimmick33               = 533, // Tower gimmick object (em133 object slot, objEmSubType 33, spawned from code 0x111A-0x111D) (was ObjectSubType33)
    TowerGimmick34               = 534, // Tower gimmick object (em133 object slot, objEmSubType 34, spawned from code 0x111A-0x111D) (was ObjectSubType34)
    TowerGimmick35               = 535, // Tower gimmick object (em133 object slot, objEmSubType 35, spawned from code 0x111A-0x111D) (was ObjectSubType35)
    TowerGimmick36               = 536, // Tower gimmick object (em133 object slot, objEmSubType 36, spawned from code 0x111A-0x111D) (was ObjectSubType36)
    TowerGimmick37               = 537, // Tower gimmick object (em133 object slot, objEmSubType 37, spawned from code 0x111A-0x111D) (was ObjectSubType37)
    TowerEventGimmick            = 539, // Tower gimmick object (em133 object slot, objEmSubType 39, spawned from code 0x111A-0x111D); em133_obj39_tower_event_check (was ObjectSubType39)
    TowerMonsterPresenceZone     = 541, // Tower gimmick object (em133 object slot, objEmSubType 41, spawned from code 0x111A-0x111D); em133_obj41_large_monster_inside_check / point_in_cylinder_check / presence_toggle_update (was ObjectSubType41)
    TowerGimmick42               = 542, // Tower gimmick object (em133 object slot, objEmSubType 42, spawned from code 0x111A-0x111D) (was ObjectSubType42)
    TowerGimmick46               = 546, // Tower gimmick object (em133 object slot, objEmSubType 46, spawned from code 0x111A-0x111D) (was ObjectSubType46)
    TowerGimmick47               = 547, // Tower gimmick object (em133 object slot, objEmSubType 47, spawned from code 0x111A-0x111D) (was ObjectSubType47)
    TowerGimmick49               = 549, // Tower gimmick object (em133 object slot, objEmSubType 49, spawned from code 0x111A-0x111D) (was ObjectSubType49)
    TowerGimmick53               = 553, // Tower gimmick object (em133 object slot, objEmSubType 53, spawned from code 0x111A-0x111D) (was ObjectSubType53)
    PlayerStatus                 = 999  // Player status table D (blights, frenzy, seals, sharpness drain...) and player-attached effect shells (blind fog...)
};

/// Description of a shell owner, as reverse engineered (was kind_owner)
fn owner_desc(s16 k) {
    match (k) {
        (0): return "Player: generic melee weapon hits (rows 4 / 5 / 0x60 / 0x61 = kicks)";
        (6): return "Player: bowgun ammo (only owner looked up by weapon_type, offset_get: WeaponType 1 HBG / 5 LBG)";
        (24): return "Player: Bow arrow shell (row = arrow / shot type)";
        (85): return "Player: Long Sword Spirit Release / sword crystal blast";
        (99): return "Rukodiora (em99)";
        (100): return "Player: Tonfa shells";
        (106): return "Player: Switch Axe F attack shells";
        (107): return "Player: Switch Axe F secondary shells";
        (108): return "Player: shared effect shells (Bow Rising Dragon, wide-area items, LS / GS extra shells)";
        (110): return "Hyujikiki (em110)";
        (111): return "Midogaron family (em91 Kamu/Nono Orugaron, em111)";
        (112): return "Abiorugu family (em104 Abiorugu / Giaorugu)";
        (113): return "Mi-Ru (em113)";
        (120): return "Player: Magnet Spike attack shells";
        (121): return "Player: Magnet Spike magnet shells (also ended / reacted on the magnetized monster)";
        (125): return "Forokururu (em125)";
        (127): return "Diorex (em127)";
        (128): return "Garuba Daora (em128)";
        (130): return "Varusaburosu (em130)";
        (139): return "Gureadomosu (em139)";
        (140): return "Global Table D (owner_tuning) values (monster hit frame windows, stagger, part break, transcend...), also Harudomerugu (em140)";
        (141): return "Toridcless (em141)";
        (142): return "Gasurabazura (em142)";
        (145): return "Duremudira Block 2 (em145)";
        (146): return "Zinogre / Stygian Zinogre (em146, em153)";
        (147): return "Deviljho / Savage Deviljho (em147, em155)";
        (148): return "Brachydios (em148)";
        (150): return "Toa Tesukatora (em150)";
        (151): return "Barioth (em151)";
        (152): return "Uragaan (em152)";
        (154): return "Shared monster shell (mostly Guanzorumu em154; also White Fatalis, Inagami, Egyurasu...)";
        (158): return "Voljang (em158)";
        (159): return "Nargacuga / Blinking Nargacuga (em159, em163)";
        (160): return "Keoaruboru (em160)";
        (161): return "Zenaserisu (em161)";
        (162): return "Gore Magala (em162)";
        (164): return "Shagaru Magala (em164)";
        (165): return "Amatsu (em165)";
        (166): return "Eruzerion (em166)";
        (167): return "Musou Duremudira (em167)";
        (169): return "Seregios (em169)";
        (170): return "Bogabadorumu / Musou Bogabadorumu (em170, em172)";
        (171): return "Blue Barrel (em171, act set shared with em157)";
        (172): return "Musou Bogabadorumu (em172)";
        (174): return "Musou Zerureusu (em174)";
        (175): return "Rappy (id 175, get_hzv_info only)";
        (300): return "Shared monster shell (Daimyo Hermitaur, Rukodiora, Pariapuria, Lavasioth...)";
        (302): return "Kirin (em33)";
        (303): return "Shared monster shell (Rathian/Rathalos family, Odibatorasu, Gypceros, Chameleos...)";
        (304): return "Hypnocatrice (em74)";
        (305): return "Shared monster shell (Espinas, Blangonga...)";
        (306): return "Akura Vashimu (em83)";
        (307): return "Tigrex (em76)";
        (315): return "Khezu (em15)";
        (317): return "Gravios (em17)";
        (321): return "Plesioth (em21)";
        (371): return "White Fatalis (em71)";
        (395): return "Doragyurosu (em95)";
        (403): return "Taikun Zamuza (em103)";
        (409): return "Anorupatisu (em109)";
        (421): return "Baruragaru (em121)";
        (429): return "Inagami (em129)";
        (440): return "Harudomerugu (em140)";
        (441): return "Toridcless (em141), Zenith/D7C code";
        (442): return "Gasurabazura (em142), Zenith";
        (500 | 502 | 503 | 504 | 505 | 506 | 507 | 508 | 509 | 510 | 511 | 512 | 513 | 514 | 515 | 516 | 518 | 519 | 520 | 522 | 524 | 528 | 529 | 531 | 532 | 533 | 534 | 535 | 536 | 537 | 539 | 541 | 542 | 546 | 547 | 549 | 553): return std::format("Object entity: 500 + objEmSubType {} of the monster-133 object slot (spawned from code 0x111A-0x111D)", k - 500);
        (999): return "Player status table D (blights, frenzy, seals, sharpness drain...) and player-attached effect shells (blind fog...)";
        (_): return "?";
    }
};

fn owner_fmt(s16 k) { return std::format("owner {} = {}", k, owner_desc(k)); }; // (was kind_fmt)
fn desc_fmt(ref auto d) { return owner_fmt(d.owner); };
