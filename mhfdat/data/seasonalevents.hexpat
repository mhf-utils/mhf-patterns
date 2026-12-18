#pragma once

#include <type/time.pat>
#include <mhfdat/data/equipment_counts.hexpat>

/// Seasonal event timing (header 0x54C): important numbers + 0x1DA rows (136 on
/// ZZ), an event id (0 to 17) and its start and end as Unix times
struct SeasonalEventPeriod {
    u32 event;
    type::time_t start;
    type::time_t end;
} [[static]];

SeasonalEventPeriod seasonalEvents[importantNums.numSeasonalEvents] @ header.ptrs.seasonalEventTiming [[comment("Header 0x54C: one event id with its start and end (type was Event_Time)")]];
