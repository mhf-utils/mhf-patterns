#pragma once

#include <mhfemd/utils/index.pat>

struct EmSndEntry {
    u16 frame;
    s16 seId;
    s8 joint;
    u8 motionLayer [[comment("0-2 = EnemyWork +0x32C / +0x32E / +0x330")]];
    u8 chancePct [[comment("1-100 = percent chance, else always")]];
    u8 playAtJointPosition [[comment("Non-zero: a layer-0 cue plays through em_sound_call2 / Em_se_req3 at the joint's world position instead of em_sound_call (em99 / em100 / em114) (was useSoundCall2)")]];
    s16 monsterFilter [[comment("Read only by the per-monster cases: the monster state the cue needs (mode em104/105/112-114, em103 part, em105 day/night, em166 Musou variant 6/9; em164_snd_phase_ck, em166_snd_atr_ck test it); 0 = any (was emParam1)")]];
    s16 unk0A [[comment("Read only by some per-monster cases, each its own way (mhfemd.md EmSndEntry); no shared meaning (was emParam2)")]];
    s16 altSeId [[comment("Played instead of seId by the em95 case when EnemyWork +0xC9F is set")]];
    s16 useMonsterChannel [[comment("Per-monster cases: 1 = play the cue with se_req2 on the monster's own channel (em_mot_snd_req_at_bone), else the cue is skipped (was emChannelFlag)")]];
};

struct EmSndMot {
    u32 n = rd32($ + 4);
    if (rd32($) != 0 && n > 0)
        EmSndEntry *cues[n] : u32 [[comment("Sound cues of this motion (was entries)")]];
    else
        u32 cuesNone [[comment("Was entriesNone")]];
    u32 cueCount [[comment("Was count")]];
};
