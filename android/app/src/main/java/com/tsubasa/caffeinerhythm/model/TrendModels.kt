package com.tsubasa.caffeinerhythm.model

import java.time.Instant
import java.time.LocalDate
import java.time.LocalTime
import java.time.ZoneId

enum class TrendPeriod(val dayCount: Int) {
    WEEK(7),
    MONTH(30),
}

enum class IntakeTimeBand {
    MORNING,
    LATE_MORNING,
    AFTERNOON,
    EVENING,
    NIGHT,
}

data class DailyCaffeineTrend(
    val date: LocalDate,
    val totalMg: Double,
    val bedtimeResidualMg: Double,
    val recordCount: Int,
)

data class CaffeineTrendSummary(
    val period: TrendPeriod,
    val startDate: LocalDate,
    val endDate: LocalDate,
    val days: List<DailyCaffeineTrend>,
    val averageDailyMg: Double,
    val averageBedtimeResidualMg: Double,
    val mostCommonTimeBand: IntakeTimeBand?,
    val daysAtOrAboveReference: Int,
    val recordedDayCount: Int,
)

object CaffeineTrendEngine {
    fun summarize(
        records: List<CaffeineIntake>,
        profile: CaffeineProfile,
        period: TrendPeriod,
        endDate: LocalDate,
        zoneId: ZoneId = ZoneId.systemDefault(),
    ): CaffeineTrendSummary {
        val startDate = endDate.minusDays((period.dayCount - 1).toLong())
        val inRange = records.filter { record ->
            val date = record.takenAt.atZone(zoneId).toLocalDate()
            !date.isBefore(startDate) && !date.isAfter(endDate)
        }
        val byDate = inRange.groupBy { it.takenAt.atZone(zoneId).toLocalDate() }
        val dailyReference = CaffeineEngine.referenceLimits(profile).dailyMg

        val days = (0 until period.dayCount).map { offset ->
            val date = startDate.plusDays(offset.toLong())
            val dayRecords = byDate[date].orEmpty()
            val bedtime = date
                .atTime(LocalTime.of(profile.bedtimeHour, profile.bedtimeMinute))
                .atZone(zoneId)
                .toInstant()
                .toEpochMilli()
            DailyCaffeineTrend(
                date = date,
                totalMg = CaffeineEngine.total(dayRecords),
                bedtimeResidualMg = CaffeineEngine.estimate(dayRecords, bedtime, profile).typical,
                recordCount = dayRecords.size,
            )
        }
        val recordedDays = days.filter { it.recordCount > 0 }
        val commonBand = inRange
            .groupingBy { timeBand(it.takenAt.atZone(zoneId).toLocalTime()) }
            .eachCount()
            .entries
            .sortedWith(compareByDescending<Map.Entry<IntakeTimeBand, Int>> { it.value }.thenBy { it.key.ordinal })
            .firstOrNull()
            ?.key

        return CaffeineTrendSummary(
            period = period,
            startDate = startDate,
            endDate = endDate,
            days = days,
            averageDailyMg = days.sumOf { it.totalMg } / period.dayCount,
            averageBedtimeResidualMg = if (recordedDays.isEmpty()) 0.0 else {
                recordedDays.sumOf { it.bedtimeResidualMg } / recordedDays.size
            },
            mostCommonTimeBand = commonBand,
            daysAtOrAboveReference = days.count { it.totalMg >= dailyReference },
            recordedDayCount = recordedDays.size,
        )
    }

    fun summarize(
        records: List<CaffeineIntake>,
        profile: CaffeineProfile,
        period: TrendPeriod,
        nowEpochMillis: Long = System.currentTimeMillis(),
        zoneId: ZoneId = ZoneId.systemDefault(),
    ): CaffeineTrendSummary = summarize(
        records = records,
        profile = profile,
        period = period,
        endDate = Instant.ofEpochMilli(nowEpochMillis).atZone(zoneId).toLocalDate(),
        zoneId = zoneId,
    )

    fun timeBand(time: LocalTime): IntakeTimeBand = when (time.hour) {
        in 5..8 -> IntakeTimeBand.MORNING
        in 9..11 -> IntakeTimeBand.LATE_MORNING
        in 12..16 -> IntakeTimeBand.AFTERNOON
        in 17..20 -> IntakeTimeBand.EVENING
        else -> IntakeTimeBand.NIGHT
    }
}
