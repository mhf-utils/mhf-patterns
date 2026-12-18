#include <misc/MapIDs.hexpat>
#include <misc/MonsterIDs.hexpat>
#include <misc/ItemIDs.hexpat>
#include <misc/types.pat>
#include <misc/s32p.pat>

#include <quest/objective.hexpat>
#include <quest/block.hexpat>

struct RewardItem {
    u16 rate;
    ItemID item;
    u16 quantity;
} [[single_color]];

// A supply slot, item 0 = empty. Empty slots stay rows: the client walks all
// 40 slots (FUN_10b74350, tools/questwork_re/questfileheader_structs.tsv), and
// dropping them left an all-empty box with 0 rows (55922d0)
struct SupplyItem {
    ItemID item;
    u16 quantity;
} [[single_color]];

struct GatherItem {
    u16 rate;
    ItemID item;
} [[single_color]];

// The first u16 is the condition that gives the table: quest_generate_reward_item_list
// switches on it (0x8001-0x8008, 0x2E dojo clear time, 0x2F no large monster
// left, 0x30-0x93 / 0xF8-0x10C monsters left, 0x94-0xF7 delivery count)
struct RewardTable {
    u8 rewardCondition [[comment("Was tableId: low byte of the condition; 1: main objective (with conditionHigh 0x80 = 0x8001, quest_objective_is_met(0)), 2: sub A, 3: sub B; 0, 4, 5, 8, 41-47 are rarer")]];
    u8 rewardConditionHigh [[comment("Was flags: high byte of the condition, 0x80 on most (the 0x8000-0x8008 cases)")]];
    u16;
    u32 tableOffset;
    RewardItem items[while(std::mem::read_signed($,2)!=-1)] @ tableOffset;
} [[single_color]];

struct LargeMonsterSpawn {
    MonsterID monster [[comment("A u16, 0xFFFF ends the list")]];
    padding[1];
    u16 variant;
    u32 spawnAmount;
    u32 spawnStage [[comment("A stage id, as the loaded stages name them (not an area index)")]];
    padding[0x10];
    u32 orientation;
    float xPos;
    float yPos;
    float zPos;
    padding[0x10];
};

struct MinionSpawn {
    MonsterID monster;
    padding[1];
    u16 spawnToggle;
    u32 spawnAmount;
    u32;
    padding[0x10];
    u32;
    float xPos;
    float yPos;
    float zPos;
    padding[0x10];
};

// One row per player: quest_player_spawn_position_init reads the start stage at
// header+4 + playerIndex*0x10 when randomStartTableIndex is 0 (4 rows, the same
// stage, on every sample quest). Night variants (n0-n2) use other stage ids for
// the same areas, but their doors still name the day ids.
struct PlayerStartStage { // Was Stage
    u32 stageID;
    padding[12];
};

// quest_lookup_area_transition_entry matches stageId, then follows +8 or +0xC
struct StageSpawnTable { // Was mapSection
    u32 loadedStage;
    u32;
    ptr spawnTypes;
    ptr spawnsPtr [[comment("Was spawnStats: the 0x3C-byte spawn records (quest_file_sections_byteswap walks them by 0x3C until -1)")]];

    varPaddT<MonsterID,3> monsterIDs[while(std::mem::read_signed($,2)!=-1)]
        @ spawnTypes [[comment("Was monsterSpawns: the monster ids, like the large monsters' monsterIDs")]];

    MinionSpawn minionSpawns[while(std::mem::read_signed($,2)!=-1)]
        @ spawnsPtr;
};

// The spawn tables of one map zone (QuestWork.mapZone, raised by the zone
// unlock conditions)
struct ZoneSpawnTable { // Was ptMapSection
    ptr stagesPtr [[comment("Was ptr")]];
    StageSpawnTable stages[while(std::mem::read_unsigned($,4)!=0)] @ stagesPtr [[comment("Was section")]];
    u16 unk @ (addressof(stages) + sizeof(stages) + 4);
};

// Small monsters (QuestWork.areaSpawnTables, quest_get_area_spawn_list): one
// table per map zone, indexed by QuestWork.mapZone
// (quest_area_monsters_spawn_for_stage -> quest_lookup_area_transition_entry).
// 3 zones (or none); they often point to the same tables, and tables may share
// their spawn lists
struct AreaSpawnTables { // Was MapZones
    ZoneSpawnTable zones[while(std::mem::read_unsigned($,4)!=0)] [[comment("Was mapSections")]];
};

// Both lists end with 0xFFFF. The quest dump always has 5 ids but 0 to 5
// spawns (checked on 2,750 quests); edited quests (55922d0) have 1 id and 1
// spawn, so reading a fixed 5 ran past the end of the file.
// Client struct LargeMonsters (was largeMonsterPointers)
struct LargeMonsters{
    padding[8];
    ptr largeMonsterIDs;
    ptr largeMonsterSpawns;

    varPaddT<MonsterID,3> monsterIDs[while(std::mem::read_signed($,2)!=-1)] @ largeMonsterIDs;
    LargeMonsterSpawn monsterSpawns[while(std::mem::read_signed($,2)!=-1)] @ largeMonsterSpawns;
};

// A door: the stage it leads to (doors go both ways, which tells which area
// row is which stage when the rows don't follow the stage ids' order: forest
// and hills, snowy mountains). Client struct AreaTransition (0x34, mhf-client
// names; area_transition_check), was floatSet
struct AreaTransition {
    s16 targetStageId1;
    if (targetStageId1 == -1) {
        break;
    }
    s16 volumeShape [[comment("Was stageVariant: low byte the volume shape, 0x400|0x800 prompt zone, bit 11 floor exit (area_transition_check)")]];
    float This_xPos;
    float This_yPos;
    float This_zPos;
    float radius [[comment("Was transitionBox[0]")]];
    float height [[comment("Was transitionBox[1]")]];
    float unk18[3] [[comment("Was transitionBox[2..4]: padding in the client struct")]];
    float Target_xPos;
    float Target_yPos;
    float Target_zPos;
    s16 spawnFacing [[comment("Was Target_rotation[0]: degrees * 65536 / 360 (AreaTransition.spawnFacing, FUN_101d10f0)")]];
    s16 unk32 [[comment("Was Target_rotation[1]: padding in the client struct")]];
};

struct AreaTransitionList { // Was playerAreaChange
    ptr transitionsPtr [[comment("Was floatsPtr")]];

    // Don't place transitions if pointer is null
    if (transitionsPtr) {
        AreaTransition transitions[while(std::mem::read_signed($,4)!=-1)] @ transitionsPtr [[comment("Was floats")]];
    }
};

// One row per area, row 0 being the start area; they end where the
// transitions start (header 0x1C). The rows follow the stage ids in increasing
// order on most maps.
struct AreaMappings {
    float Area_xPos;
    float Area_zPos;
    padding[8];
    float Base_xPos;
    float Base_zPos;
    float groundHeight [[comment("Was kn_Pos: +0x18 of the 0x20-byte row is the ground height (collision_resolve_ground_height_for_entity, quest_work.md QuestWork+0x6C)")]];
    padding[4];
};

// questfile_bin_format.md 5.2 (quest_iter_gathering_points_for_stage)
enum GatherType : u16 {
    Normal = 0,
    Carving = 2,
    Mining = 3,
    BugNet = 4,
    Treasure = 7
};

struct gatheringPoint{
    // I'm not aware of another way of reading a float without placing a pat
    // If xPos would be float(-1.0), don't place anything
    if (std::mem::read_unsigned($,4) == 0xBF800000) {
        return;
    } 
    float xPos;
    float yPos;
    float zPos;
    float range;
    u16 gatheringID;
    u16 maxCount;
    GatherType gatherType [[comment("Was padding: the prompt kind (questfile_bin_format.md 5.2); 0, 3 and 4 seen on the quest dump")]];
    u16 minCount;
};

// an area row's gathering points, until an X of -1.0 (0 to 6 on the quest dump)
struct ptGatheringPoint {
    ptr pointsPtr [[comment("Was ptr")]];

    // Ignore null pointers
    if (pointsPtr != 0) {
        gatheringPoint points[while(std::mem::read_unsigned($, 4) != 0xBF800000)] @ pointsPtr [[comment("Was point")]];
    }
};

// The facility (prompt) kind (questfile_bin_format.md 5.3), was SpecAc
enum FacilityType : u16 {
    cooking = 1,
    fishing = 2,
    bluebox = 3,
    digging = 4,
    bed = 5,
    ballista = 6, // Ballista Prep. prompt (questfile_bin_format.md 5.3)
    redbox = 7,
    cannon = 8 // Cannon Prep prompt (questfile_bin_format.md 5.3)
};

struct facPoint {
    padding[2];
    FacilityType type;
    float xPos;
    float yPos;
    float zPos;
    float range;
    u16 spotId [[comment("ID / fishing code: player_find_nearby_prop_interact returns it as out_id (questfile_bin_format.md 5.3)")]];
    padding[2];
};

struct facPointBlock {
    facPoint points [while(std::mem::read_unsigned($+4,4) != 0xBF800000)] 
        [[inline]];
    padding[0xC];
    float;
    float;
} [[inline]];

struct gatheringTable {
    GatherItem items[while(std::mem::read_signed($,2)!=-1)];
} [[inline]];

// From the client (tools/questwork_re/questfileheader_structs.tsv, 2026-11-21)
struct ZoneUnlockCondition {
    u32 conditionKind [[comment("Was kind: 0 none, 1 kill targetId (supp_mask_kill_sub), 2 hold the item (quest_item_zone_unlock_check), 3 an event (quest_work.md QuestWork+0x1CC; client ZoneUnlockCondition.conditionKind)")]];
    u16 targetId;
    s8 amount;
    u8 [[hidden]]; // not read
};

// Bytes 0x44-0x88 of the client's QuestFileHeader (0xC0, the header and this
// are one struct in the client: tools/questwork_re/questfileheader_structs.tsv),
// was generalQuestProperties
struct QuestFileHeaderTail {
    u16 questSizeMulti
        [[name("Quest Monster size multiplier"),
        comment("% of normal size. Decimal 100 = 100%")]];
    u8 sizeRandomRange [[comment("quest_em_rnd_scl_sub: clamped to 4, picks the random scale row")]];
    u8 unk47 [[hidden]];
    u32 monsterStatRow [[comment("The row of mhfemd's stat blocks the monsters use (HP, attack...): 0-80 in the quest dump. The client copies only the low byte (QuestWork+0x142)")]]; //MonsStatTable1
    u32 mainRankPoints;
    u32 failRankPoints [[comment("Was unk50: rank points when the quest is not cleared (quest_result_hrp_calc / grp_calc)")]];
    u32 subARankPoints;
    u32 subBRankPoints;
    u8 hagiLv [[comment("gGetHagiLv; ud_reward_quest_tier_caravan compares it with the monster class")]];
    s8 randomStartTableIndex [[comment("0: start at the first loaded stage, else 1-based row of the map's weighted random start table (quest_player_spawn_position_init)")]];
    u8 supplyDeliveryCondition [[comment("When the quest delivers its supplies: 1 timed roll, 2 after supplyDeliveryKills kills of supplyDeliveryMonster, 3 on an event, 0 none / done (quest_work.md QuestWork+0x155). Probably supply boxes 2/3 (not traced)")]];
    MonsterID supplyDeliveryMonster [[comment("Condition 2: the monster to kill (QuestWork+0x156)")]];
    s8 supplyDeliveryKills [[comment("Condition 2: kills needed (QuestWork+0x157)")]];
    u8 statTable2;
    s16 monsterSizeCtrl [[comment("!= 0 turns the size-ctrl gates on (53 readers of file+0x62)")]];
    ZoneUnlockCondition zoneUnlockConditions[2] [[comment("quest_zone_unlock_conditions_load")]];

    u16 conditionsMode [[comment("Was questKn2: 3 or 4 copies conditions (0x88) to QuestWork+0xB00")]];
    u16 questKn3;

    u16 gatheringTablesQty;
    u16 unk7A [[hidden]];
    // The client sizes each per-area list from its own count
    // (quest_file_sections_byteswap); 157 of 2,200 dump quests have unequal counts
    u8 area1zones [[comment("Never read by the client")]];
    u8 facilityAreaCount [[comment("Was area2zones: number of facility rows (header 0x2C, quest_file_sections_byteswap)")]];
    u8 gatheringAreaCount [[comment("Was area3zones: number of gathering point rows (header 0x28)")]];
    u8 transitionAreaCount [[comment("Was area4zones: number of area transition rows (header 0x1C)")]];

    u16 secretObjectiveType [[comment("Was unk80; != 0 turns the secret objective on. 1/10 need count+1, 5/9/0xE any progress, 2/3 captures (quest_secret_objective_met_check)")]];
    u16 secretObjectiveTarget [[comment("Was unk82; a monster id for types 2/3 (Quest_enemy_capture)")]];
    u16 secretObjectiveCount [[comment("Was unk84 (quest_secret_objective_met_check)")]];
    padding[2];
    u32 conditions[6] [[comment("2 x 3 dwords, read only when conditionsMode is 3 or 4 (QuestCondition, QuestWork+0xB00)")]];
};

struct QuestFileHeader {
    ptr questBlockPtr [[comment("Was questTypeFlagsPtr: the quest's main block (client mainQuestPropOffset -> QuestWork.pQuestInfo)")]];
    ptr playerStartStagesPtr [[comment("Was loadedStagesPtr: client playerStartOffset")]];
    ptr supplyBoxPtr;
    ptr rewardPtr;
    u32 questScriptPtr [[comment("Was subSupplyBoxPtr: the quest script, 8-byte {s16 op, s16 args[3]} entries (QuestWork+0x58). Bit 31 marks it as not yet byte-swapped (set on every dump quest): offset = value & 0x7FFFFFFF")]];
    ptr areaSpawnTablesPtr [[comment("Was questAreaPtr: small monster spawns (client areaSpawnTableOffset -> QuestWork.areaSpawnTables)")]];
    ptr largeMonsterPtr;
    ptr areaTransitionsPtr;
    ptr areaMappingPtr;
    ptr mapInfoPtr;
    ptr gatheringPointsPtr;
    ptr areaFacilitiesPtr;
    ptr scriptMessagePtr [[comment("Was unk30: offsets of the texts the script's op 0xB shows (QuestWork+0x5C)")]];
    ptr randomFixedCoordPtr [[comment("Was unk34: {s16 stage, pad, u32 offset} records, -1 ends (quest_apply_random_fixed_coord_spawn_to_entity)")]];
    ptr gatheringTablesPtr;
    ptr fixedCoordPtr [[comment("Was unk3C: {u32 stageId, u32 offset} records, 0 ends (quest_lookup_fixed_coords, QuestWork+0x918)")]];
    ptr variantCoordPtr [[comment("Was unk40: 0xC-byte rows of 3 offsets (quest_lookup_variant_coord_table, QuestWork+0x91C)")]];
};

QuestFileHeader header @ 0x0;

// Right after the header (0x44), placed explicitly: "$" after an "@" placement
// is 0x44 in ImHex but 0 in the editor's interpreter, which then read the area
// counts from the wrong bytes and ran off the file (54584d0: line 135)
QuestFileHeaderTail headerTail @ sizeof(QuestFileHeader) [[comment("Was genQuestProp")]];

// 1.2 The quest's main block
QuestBlock questBlock @ header.questBlockPtr [[comment("Was MainQuestProperties")]];

// 2.0 Player start stages
PlayerStartStage playerStartStages[while($ < header.randomFixedCoordPtr)] @ header.playerStartStagesPtr [[comment("Was loadedStages")]];

// 3.0 Supply Box
// The two 8-item boxes are not tied to the sub objectives (1,044 quests of
// the dump use them without any): box 3 almost only comes with box 2, extra
// supplies most likely delivered during the quest.
SupplyItem supplies[24] @ header.supplyBoxPtr [[name("Supply box")]];
SupplyItem supplyBox2[8] @ (header.supplyBoxPtr + 0x60) [[name("Supply box 2")]];
SupplyItem supplyBox3[8] @ (header.supplyBoxPtr + 0x80) [[name("Supply box 3")]];

// 4.0 Reward
RewardTable rewards[while(std::mem::read_signed($,2)!=-1)] 
    @ header.rewardPtr;

// 6.0 Small monster spawns
AreaSpawnTables areaSpawnTables @ header.areaSpawnTablesPtr [[comment("Was mapZones")]];

// 7.0 Large Monster
LargeMonsters largeMonsters @ header.largeMonsterPtr [[comment("Was largeMonsterPointers")]];

// 8.0 Area Change
AreaTransitionList PlayerAreaChange[headerTail.transitionAreaCount] 
    @ header.areaTransitionsPtr;

// 9.0 AreaMappingFloats

// This while loop probably isn't the best way to do this,
// but it's what the 010 pattern does.
AreaMappings areaMappings[while($<header.areaTransitionsPtr)] 
    @ header.areaMappingPtr;

// 10.0 Map Information
qMapID mapID @ header.mapInfoPtr;
u32 returnBC_ID @ header.mapInfoPtr + sizeof(qMapID);

// 11.0 Gathering Points per Area

// One list per area row, in the area mappings' order, in the area's
// coordinates like the monsters (checked on the quest dump: placed on the
// maps' plans with the rows' stages, they fall on the drawn areas)
ptGatheringPoint gatheringPerArea[headerTail.gatheringAreaCount] 
    @ header.gatheringPointsPtr;

// 12.0 Facilities per Area

// One list per area row, as the gathering points (types 3, 5 and 7 come once
// a quest: blue box, bed, red box)
ptVar<facPointBlock> facilities[headerTail.facilityAreaCount] 
    @ header.areaFacilitiesPtr;

// 13.0 Script messages: the first two entries of the table of text offsets
// that the quest script's op 0xB shows by index (QuestWork.scriptMessageOffsets)
ptr scriptMessage0Ptr @ header.scriptMessagePtr [[comment("Was someStringPtr: message 0")]];
ptr scriptMessage1Ptr @ header.scriptMessagePtr + 4 [[comment("Was questTypePtr: message 1, not a quest type")]];

// 14.0 

// 15.0 Gathering Tables

ptVar<gatheringTable> gatheringTables[headerTail.gatheringTablesQty] 
    @ header.gatheringTablesPtr;
