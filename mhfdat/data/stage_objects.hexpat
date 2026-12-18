#pragma once

#include <std/mem.pat>
#include <mhfdat/utils/index.pat>
#include <mhfdat/data/equipment_counts.hexpat>

// =======================
// Stage objects placed at quest start (ExcuteLayoutCreate, from gGame11 through
// stage_objects_layout_init / FUN_1139B750). Header 0x2BC gives each stage its object budget
// and its range of points in header 0x2B0. Categories are placed in the order
// 1, 2, 0: category 1 places 2 objects (6 tries each, its own random seed),
// category 2 one object (3 tries), category 0 a random share of the budget left
// (stage_objects_common_share). A point of the category is drawn with a weight of its box area
// (FixedPoint: once per run), its position is random in the box or the min
// corner, its yaw is yawDegrees +/- 20 degrees (-1: any yaw). Its pickGroup
// draws a result and a variant by weight in header 0x2B8 among the rows that
// pass CheckSom; CheckLayout then checks
// the position, and SetSom adds the object (result, variant, shape,
// category, yaw, position). Header 0x2B4 says how each (result, variant) object
// is spawned. Kinds with pickRange > 0.99 are gather points (Wii U
// CheckSomPick): at most 2 a stage (4 when more than one balloon, results
// 300-303, is placed: Wii U GetSomPickPointMax / GetPickBalloonCount); results
// 300-304 are balloons (Wii U IsBalloonId). Wii U twins (class CMapEdit): 0x2B0
// GetSomLayout, 0x2B4 GetSomCommon, 0x2B8 GetSomPreset, 0x2BC GetStageCommon.
// =======================

struct StageObjectIndexEntry {
    s16 stage [[format("stageIdName")]];
    s16 budget [[comment("Category 1 takes 2, category 2 takes 1, category 0 a random share of the rest")]];
    u16 firstPoint;
    u16 pointCount;
};

struct StageObjectIndex {
    StageObjectIndexEntry entries[while(std::mem::read_signed($, 2) >= 0)];
    s16 end[4];
};

enum StageObjectPointShape : s16 {
    RandomInBox = 0, // random position in the min-max box, weight = box area
    FixedPoint = 1, // the min point, used once per run
    ExclusionBox = 2, // category 0 only: no object inside the box (+ its radius)
    RandomInBox3 = 3 // read as RandomInBox by every reader
};

enum StageObjectCategory : u16 {
    Common = 0, // results 400-409, 1200 and 1208 are checked against the objects already placed (stage_objects_count_result counts)
    StageState = 1, // balloons: result 299 + v allowed when the stage's server value v (stage_server_value_get) is 1-5
    ScoreLevel = 2 // result 305 + s allowed when s = stage_objects_score_level (a score / 8 or 10) is 0-5
};

struct StageObjectPoint {
    StageObjectPointShape shape;
    StageObjectCategory category;
    u16 yawDegrees [[comment("0xFFFF: any yaw; else read unsigned, +/- 20 degrees (GetDataToDir)")]];
    u16 pickGroup;
    float min[3];
    float max[3];
};

struct StageObjectPick {
    s16 group [[comment("A point's pickGroup")]];
    s16 result;
    u8 weight;
    u8 variant [[comment("With result, the key of the object kind (header 0x2B4); stored on the object")]];
};

struct StageObjectPicks {
    StageObjectPick picks[while(std::mem::read_signed($, 2) >= 0)];
    s16 end[3];
};

// How each (result, variant) object is spawned (header 0x2B4,
// GetSomCommon, Wii U GetSomCommon); ends at a negative result.
// ExcuteLayoutLoad (Wii U ExcuteLayoutLoad): a tilt to the ground slope
// (alignToGround), a random color (each channel in its range, then scaled by
// the stage light color when there is one) and a random scale.
// CheckLayout rejects a position (x / z distance) closer
// than radius + the other object's radius to a placed object, closer than
// pickRange + 200 when pickRange > 1.0, inside an exclusion box (+ radius) or a
// quest file area.
bitfield StageObjectKindFlags {
    alignToGround : 1 [[comment("Rotations from the ground normal at the point (acos of its y, atan2 of x / z)")]];
    randomColor : 1;
    randomColorAlt : 1 [[comment("Tested with randomColor (mask 6); not set in the data")]];
    padding : 5;
};

struct StageObjectKind {
    s16 result;
    StageObjectKindFlags flags;
    u8 variant;
    float pickRange [[comment("Gather reach in x / z (player_find_nearby_gather_interact); > 0.99: a gather point, capped per stage")]];
    float radius;
    s16 red[2] [[comment("min, max; -1: none")]];
    s16 green[2];
    s16 blue[2];
    float scaleMin [[comment("> 0: random scale up to scaleMax; -1: none")]];
    float scaleMax;
};

struct StageObjectKinds {
    StageObjectKind kinds[while(std::mem::read_signed($, 2) >= 0)];
    s16 end[16];
};

StageObjectIndex stageObjectIndex @ header.ptrs.stageObjectIndex [[name("Stage Object Index")]];
StageObjectPoint stageObjectPoints[1419] @ header.ptrs.stageObjectPoints [[name("Stage Object Points"), comment("1419 = the end of the last index range on the 3 files")]];
StageObjectPicks stageObjectPicks @ header.ptrs.stageObjectPicks [[name("Stage Object Picks")]];

// Companion stage points (header 0x8C8): where an entity tied to an owner
// player (entity +0x522; one of the kinds run by npc_quest_ending_actor_tick, not identified)
// is put in the owner's stage, facing lookAt. companion_place_by_state
// (owner state 2-7) and companion_place_by_index (state 0xE + n: the n-th
// point of the stage) pick a point of the stage; companion_stage_point_count
// counts them.
struct CompanionStagePoint {
    float position[3];
    float lookAt[3];
    s16 stage [[format("stageIdName")]];
    padding[2];
};

CompanionStagePoint companionStagePoints[importantNums.numCompanionStagePoints] @ header.ptrs.companionStagePoints [[name("Companion Stage Points")]];

// Base camp NPC points (header 0x8CC): where the quest host's base camp NPC
// (entity types 0xE-0x10, model npc\npc_14 / 15 / 16 by the host's per-player
// block byte +5) stands. base_camp_npc_spawn (from stage_load_npc_spawn_all at quest start)
// spawns it only when base_camp_npc_is_disabled is 0 (not a sleep, arcade,
// tutorial, weapon-restriction or special quest), the current stage has a row
// and that byte is set; base_camp_npc_init (npc_entity_init_state, types
// 0xE-0x10) copies the row's position and rotation, scale 1.0 / 0.94 / 0.88 by
// kind. It is unloaded on the first area change (stage_npc_spawn_slots_release). Every listed
// stage is a base camp. Which NPC it is in game is not traced. Ends at stage -1.
struct BaseCampNpcPoint {
    s16 stage [[format("stageIdName"), comment("Compared with GameWork +0x14 (current stage)")]];
    u16 rotation [[comment("Copied to entity +0xA4")]];
    float position[3] [[comment("Copied to entity +0xAC / +0xB0 / +0xB4")]];
};

struct BaseCampNpcPoints {
    BaseCampNpcPoint points[while(std::mem::read_signed($, 2) >= 0)];
    s16 end;
    padding[14];
};

BaseCampNpcPoints baseCampNpcPoints @ header.ptrs.baseCampNpcPoints [[name("Base Camp NPC Points")]];
StageObjectKinds stageObjectKinds @ header.ptrs.stageObjectKinds [[name("Stage Object Kinds")]];

// Stage object level 3 chances (header 0xA24; HD only, the Wii U SetSom tests
// quest bytes instead): SetSom gives a pick point the level GetSomLv returns;
// a level 2 point becomes level 3 when the Pioneer map level ((total base
// level - 1) / 10, / 8 on map 3) is 5 or more and the quest random % oneIn is
// 0. Row = quest info +0x97 bit 8 (G quest). The level picks the point's row
// in the per-map DLL tables of GetSomPickItem.
struct StageObjectLevel3Chance {
    u8 oneIn;
    u8 unk01 [[comment("no reader")]];
};

StageObjectLevel3Chance stageObjectLevel3Chances[2] @ header.ptrs.stageObjectLevel3Chances [[name("Stage Object Level 3 Chances"), comment("[0] not G, [1] G")]];

// Loading screen wallpaper colours (header 0x610): one D3DCOLOR per map id
// (GameWork +0x34, no bounds check). DispWholeMap (Wii U
// DispWholeMap, from quest_update) passes [slot + mapId x 4] to
// DispLoadingWallPaper (Wii U DispLoadingWallPaper), which fills the
// screen with 512 x 512 quads of that vertex colour, then draws a white centred
// quad; disp_whole_map2 (Wii U disp_whole_map2) then draws the whole map.
// No count: 98 rows (map ids 0-97) are non-zero, then 0x18 zero bytes.
struct StageMapBackgroundColor {
    u8 blue;
    u8 green;
    u8 red;
    u8 alpha [[comment("0xFF in every row")]];
};

StageMapBackgroundColor stageMapBackgroundColors[98] @ header.ptrs.stageMapBackgroundColors [[name("Loading Wallpaper Colors"), comment("Index = map id")]];
