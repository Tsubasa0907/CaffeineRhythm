package com.tsubasa.caffeinerhythm.model

import androidx.annotation.StringRes
import com.tsubasa.caffeinerhythm.R
import java.time.Instant
import java.time.LocalDate
import java.time.ZoneId
import java.time.ZonedDateTime
import kotlin.math.ln
import kotlin.math.max
import kotlin.math.min
import kotlin.math.pow

data class DrinkPreset(
    val id: String,
    @StringRes val nameRes: Int? = null,
    val customName: String? = null,
    val caffeineMg: Double,
    val volumeMl: Double? = null,
    val size: String? = null,
) {
    val usesEstimatedCaffeine: Boolean
        get() = id.startsWith("estimate-") || id.startsWith("official-eastroc-cn-")
}

data class QuickDrinkOption(val size: String, val drink: DrinkPreset)

data class QuickDrinkFamily(
    val id: String,
    @StringRes val titleRes: Int,
    val options: List<QuickDrinkOption>,
)

data class CaffeineIntake(
    val id: String,
    val drinkId: String,
    val name: String,
    val caffeineMg: Double,
    val volumeMl: Double?,
    val takenAtEpochMillis: Long,
) {
    val usesEstimatedCaffeine: Boolean
        get() = drinkId.startsWith("estimate-") || drinkId.startsWith("official-eastroc-cn-")
    val takenAt: Instant get() = Instant.ofEpochMilli(takenAtEpochMillis)
}

enum class SmokingLevel(@StringRes val titleRes: Int, val clearanceMultiplier: Double) {
    NONE(R.string.smoking_none, 1.0),
    ONE_TO_FIVE(R.string.smoking_1_5, 1.22),
    SIX_TO_TEN(R.string.smoking_6_10, 1.47),
    ELEVEN_TO_TWENTY(R.string.smoking_11_20, 1.66),
    MORE_THAN_TWENTY(R.string.smoking_20_plus, 1.72),
}

enum class ReproductiveStatus(
    @StringRes val titleRes: Int,
    val clearanceMultiplier: Double = 1.0,
    val usesLowerDailyReference: Boolean = false,
) {
    NOT_APPLICABLE(R.string.reproductive_not_applicable),
    NOT_PREGNANT(R.string.reproductive_not_pregnant),
    FIRST_TRIMESTER(R.string.reproductive_first, usesLowerDailyReference = true),
    SECOND_TRIMESTER(R.string.reproductive_second, 0.50, true),
    THIRD_TRIMESTER(R.string.reproductive_third, 0.35, true),
    BREASTFEEDING(R.string.reproductive_breastfeeding, usesLowerDailyReference = true),
}

data class CaffeineProfile(
    val ageYears: Int? = null,
    val bedtimeHour: Int = 23,
    val bedtimeMinute: Int = 0,
    val wakeHour: Int = 7,
    val wakeMinute: Int = 0,
    val weightKg: Double? = null,
    val smokingLevel: SmokingLevel = SmokingLevel.NONE,
    val usesEstrogenMedication: Boolean = false,
    val reproductiveStatus: ReproductiveStatus = ReproductiveStatus.NOT_APPLICABLE,
    val hasLiverCondition: Boolean = false,
    val usesKnownInteractingMedication: Boolean = false,
) {
    val requiresProfessionalGuidance: Boolean
        get() = hasLiverCondition || usesKnownInteractingMedication

    fun withMeasurements(age: String, weight: String): CaffeineProfile? {
        val years = age.toIntOrNull()
        val kilograms = weight.toDoubleOrNull()
        if (age.isNotBlank() && years !in 18..100) return null
        if (weight.isNotBlank() && (kilograms == null || kilograms !in 30.0..300.0)) return null
        return copy(ageYears = years, weightKg = kilograms)
    }
}

data class CaffeineEstimate(val fast: Double, val typical: Double, val slow: Double)
data class CaffeineCurvePoint(val epochMillis: Long, val estimate: CaffeineEstimate)
data class CaffeineHalfLifeProfile(val fast: Double, val typical: Double, val slow: Double)
data class CaffeineReferenceLimits(val singleDoseMg: Double, val dailyMg: Double) {
    val earlyReminderMg: Double get() = dailyMg * 0.75
}

enum class DailyStatus { BELOW, APPROACHING, REACHED }

object CaffeineEngine {
    const val FAST_HALF_LIFE = 2.0
    const val TYPICAL_HALF_LIFE = 4.0
    const val SLOW_HALF_LIFE = 8.0
    const val BEDTIME_REFERENCE_MG = 50.0
    const val SINGLE_DOSE_REFERENCE_MG = 200.0
    const val DAILY_REFERENCE_MG = 400.0

    fun remaining(doseMg: Double, elapsedHours: Double, halfLifeHours: Double): Double {
        if (doseMg <= 0) return 0.0
        if (elapsedHours <= 0) return doseMg
        return doseMg * 0.5.pow(elapsedHours / halfLifeHours)
    }

    fun halfLives(profile: CaffeineProfile? = null): CaffeineHalfLifeProfile {
        if (profile == null) {
            return CaffeineHalfLifeProfile(FAST_HALF_LIFE, TYPICAL_HALF_LIFE, SLOW_HALF_LIFE)
        }
        var clearance = profile.smokingLevel.clearanceMultiplier
        if (profile.usesEstrogenMedication) clearance *= 0.72
        clearance *= profile.reproductiveStatus.clearanceMultiplier
        val adjustment = 1.0 / clearance
        val slowCeiling = if (profile.requiresProfessionalGuidance) 24.0 else 18.0
        return CaffeineHalfLifeProfile(
            fast = max(1.5, FAST_HALF_LIFE * adjustment),
            typical = min(12.0, max(1.5, TYPICAL_HALF_LIFE * adjustment)),
            slow = min(slowCeiling, SLOW_HALF_LIFE * adjustment),
        )
    }

    fun referenceLimits(profile: CaffeineProfile? = null): CaffeineReferenceLimits {
        val single = profile?.weightKg?.times(3.0) ?: SINGLE_DOSE_REFERENCE_MG
        val dailyByWeight = profile?.weightKg?.times(5.7) ?: DAILY_REFERENCE_MG
        val populationDaily = if (profile?.reproductiveStatus?.usesLowerDailyReference == true) {
            200.0
        } else {
            DAILY_REFERENCE_MG
        }
        return CaffeineReferenceLimits(
            singleDoseMg = min(SINGLE_DOSE_REFERENCE_MG, single),
            dailyMg = min(populationDaily, dailyByWeight),
        )
    }

    fun estimate(
        intakes: List<CaffeineIntake>,
        atEpochMillis: Long,
        profile: CaffeineProfile? = null,
    ): CaffeineEstimate {
        val lives = halfLives(profile)
        fun total(halfLife: Double): Double = intakes.sumOf { intake ->
            if (intake.takenAtEpochMillis > atEpochMillis) 0.0
            else remaining(
                intake.caffeineMg,
                (atEpochMillis - intake.takenAtEpochMillis) / 3_600_000.0,
                halfLife,
            )
        }
        return CaffeineEstimate(total(lives.fast), total(lives.typical), total(lives.slow))
    }

    fun curve(
        intakes: List<CaffeineIntake>,
        startEpochMillis: Long,
        endEpochMillis: Long,
        profile: CaffeineProfile? = null,
        intervalMinutes: Int = 30,
        includingEpochMillis: List<Long> = emptyList(),
    ): List<CaffeineCurvePoint> {
        if (endEpochMillis < startEpochMillis) return emptyList()
        val step = max(1, intervalMinutes) * 60_000L
        val samples = sortedSetOf(startEpochMillis, endEpochMillis)
        var cursor = startEpochMillis
        while (cursor < endEpochMillis) {
            samples += cursor
            cursor += step
        }
        intakes.forEach { intake ->
            if (intake.takenAtEpochMillis in startEpochMillis..endEpochMillis) {
                samples += intake.takenAtEpochMillis
                if (intake.takenAtEpochMillis > startEpochMillis) samples += intake.takenAtEpochMillis - 1L
            }
        }
        samples += includingEpochMillis.filter { it in startEpochMillis..endEpochMillis }
        return samples.map { CaffeineCurvePoint(it, estimate(intakes, it, profile)) }
    }

    fun total(intakes: List<CaffeineIntake>): Double = intakes.sumOf { it.caffeineMg }

    fun dailyStatus(totalMg: Double, referenceMg: Double = DAILY_REFERENCE_MG): DailyStatus = when {
        totalMg >= referenceMg -> DailyStatus.REACHED
        totalMg >= referenceMg * 0.75 -> DailyStatus.APPROACHING
        else -> DailyStatus.BELOW
    }

    fun reachesSingleDoseReference(
        caffeineMg: Double,
        referenceMg: Double = SINGLE_DOSE_REFERENCE_MG,
    ): Boolean = caffeineMg >= referenceMg

    fun nextBedtime(
        profile: CaffeineProfile,
        fromEpochMillis: Long = System.currentTimeMillis(),
        zoneId: ZoneId = ZoneId.systemDefault(),
    ): Long {
        val now = Instant.ofEpochMilli(fromEpochMillis).atZone(zoneId)
        var bedtime = ZonedDateTime.of(
            LocalDate.from(now),
            java.time.LocalTime.of(profile.bedtimeHour, profile.bedtimeMinute),
            zoneId,
        )
        if (!bedtime.isAfter(now)) bedtime = bedtime.plusDays(1)
        return bedtime.toInstant().toEpochMilli()
    }

    fun hoursToReference(
        doseMg: Double,
        halfLifeHours: Double,
        referenceMg: Double = BEDTIME_REFERENCE_MG,
    ): Double {
        if (doseMg <= referenceMg) return 0.0
        return halfLifeHours * (ln(doseMg / referenceMg) / ln(2.0))
    }

    fun typicalCutoff(
        bedtimeEpochMillis: Long,
        doseMg: Double,
        profile: CaffeineProfile? = null,
    ): Long = bedtimeEpochMillis - (
        hoursToReference(doseMg, halfLives(profile).typical) * 3_600_000
    ).toLong()
}
