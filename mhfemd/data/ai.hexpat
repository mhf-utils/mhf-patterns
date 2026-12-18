#pragma once

#include <mhfemd/utils/index.pat>
#include <mhfemd/utils/ai.pat>

struct EmAiStatusRow {
    u32 pad00;
    u32 statusKind [[comment("Matched with EnemyWork +0x95A (Monster_FindStatPackIndexBy95A)")]];
    u32 unk08 [[comment("11, no reader")]];
    u16 actionCat;
    u16 actionSub;
    u16 monsterId [[comment("Row 0 picks the pack")]];
    s16 stage [[comment("Matched with EnemyWork +0x964")]];
    s16 departTimer [[comment("Kept in GameWork +0x3D10 when the monster is sent away (ai_status_depart_timer_save 0x10841610); then the paralysis / KO state timer")]];
    s16 pad16;
    u32 pad18[2];
};

/// Row count of pack i is pAiStatusPackRowCounts[i]
struct AiPackRef {
    u32 i = ($ - header.pAiStatusPacks) / 4;
    EmAiStatusRow *statusActions[rd16(header.pAiStatusPackRowCounts + 2 * i)] : u32 [[comment("Action started for each AI status kind / stage (Monster_AI_InvokePhase_FromStatPack) (was rows)")]];
};

struct EmAiOverride {
    MonsterID monsterId;
    u8 mode [[comment("EnemyWork +0xD3D (em_ai_override_script_get 0x10AFA530)")]];
    u8 aiCommandSlot [[comment("AI command slot the tower / special-map em*_cmd_set asks for (emd_structs.py) (was slot)")]];
    u8 pad03;
    if (rd32($) != 0)
        AiScript *script : u32;
    else
        u32 scriptNone;
};

AiScriptRef aiContents[counts.aiContentsCount] @ header.pAiContents [[name("AI Contents")]];
u16 aiStatusPackRowCounts[counts.aiStatusPackCount] @ header.pAiStatusPackRowCounts [[name("AI Status Pack Row Counts")]];
AiPackRef aiStatusPacks[counts.aiStatusPackCount] @ header.pAiStatusPacks [[name("AI Status Packs")]];
EmAiOverride aiOverrideScripts[counts.aiOverrideCount] @ header.pAiOverrideScripts [[name("AI Override Scripts")]];
