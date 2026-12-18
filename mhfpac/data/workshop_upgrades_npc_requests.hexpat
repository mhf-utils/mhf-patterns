// was crafting.hexpat
#pragma once

#include <mhfpac/utils/index.pat>

struct WorkshopUpgradeRow {
    u8 materials[0x1C];
    Str title;
    Str text;
};

// One item an NPC can ask for. request_candidate_rows_use (0x106C2210) picks 1-3 of the 9, then one of the two
// count / points pairs at random, and writes the item and count to the save npc_request_item_rows (+0x200BC)
struct RequestCandidate {
    u16 itemId [[comment("(was id)")]];
    u16 smallCount [[comment("Count of the first pair; never above largeCount in the file (was countA)")]];
    u16 smallCountPoints [[comment("Points added to the request with smallCount (was pointsA)")]];
    u16 largeCount [[comment("(was countB)")]];
    u16 largeCountPoints [[comment("Points added to the request with largeCount (was pointsB)")]];
};

// The item requests of one NPC kind (row picked from a DLL table by the NPC)
struct RequestCandidateRow {
    RequestCandidate candidates[9];
    u16 unk5A;
    Str texts[6];
};

Rows<WorkshopUpgradeRow,count(0x00)> pWorkshopUpgradeRows @ header.ptrs.pWorkshopUpgradeRows;
Rows<RequestCandidateRow,count(0x01)> pRequestCandidateRows @ header.ptrs.pRequestCandidateRows;
