#pragma once

#include <mhfemd/utils/index.pat>

// Monster family; the species slayer sigils map 1-9 to their sigil ids (sigil_effects.md)
enum SpeciesClass : s8 {
    Unk0 = 0, // no slayer sigil (small monsters and others)
    BirdWyvern = 1,
    FlyingWyvern = 2,
    Pelagus = 3,
    Piscine = 4,
    BruteWyvern = 5,
    Leviathan = 6,
    Carapaceon = 7,
    ElderDragon = 8,
    FangedWyvern = 9
};

struct EmSpeciesRow {
    u16 respawnSizeMaxPct [[comment("Respawn adds 5 to the size % and caps it here (Monster_Coop_Handler)")]];
    s16 rewardPoints [[comment("quest_result_compute_rewards_and_monster_bonus")]];
    SpeciesClass speciesClass [[comment("search_species, sigil_species_slayer_attack (was s8)")]];
    u8 pad05;
};

EmSpeciesRow species[counts.speciesCount] @ header.pSpecies [[name("Species Table")]];
