package com.tsubasa.caffeinerhythm

import com.tsubasa.caffeinerhythm.data.DrinkCatalog
import com.tsubasa.caffeinerhythm.data.DrinkPickerKeys
import com.tsubasa.caffeinerhythm.data.DrinkMarket
import com.tsubasa.caffeinerhythm.data.LocalizationPreference
import com.tsubasa.caffeinerhythm.model.CaffeineEngine
import com.tsubasa.caffeinerhythm.model.CaffeineIntake
import com.tsubasa.caffeinerhythm.model.CaffeineProfile
import com.tsubasa.caffeinerhythm.model.CaffeineTrendEngine
import com.tsubasa.caffeinerhythm.model.CaffeineExport
import com.tsubasa.caffeinerhythm.model.DailyStatus
import com.tsubasa.caffeinerhythm.model.IntakeTimeBand
import com.tsubasa.caffeinerhythm.model.ReproductiveStatus
import com.tsubasa.caffeinerhythm.model.SmokingLevel
import com.tsubasa.caffeinerhythm.model.TrendPeriod
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test
import java.time.LocalDateTime
import java.time.LocalDate
import java.time.LocalTime
import java.time.ZoneId
import java.util.Locale
import kotlin.math.abs

class CaffeineEngineTest {
    private fun intake(mg: Double, at: Long = 0L) = CaffeineIntake(
        id = "record-$mg-$at",
        drinkId = "test",
        name = "Test",
        caffeineMg = mg,
        volumeMl = null,
        takenAtEpochMillis = at,
    )

    @Test fun zeroDoseRemainsZero() = assertEquals(0.0, CaffeineEngine.remaining(0.0, 3.0, 4.0), 0.0001)
    @Test fun doseAtStartIsUnchanged() = assertEquals(100.0, CaffeineEngine.remaining(100.0, 0.0, 4.0), 0.0001)
    @Test fun oneHalfLifeLeavesHalf() = assertEquals(50.0, CaffeineEngine.remaining(100.0, 4.0, 4.0), 0.0001)
    @Test fun twoHalfLivesLeaveQuarter() = assertEquals(25.0, CaffeineEngine.remaining(100.0, 8.0, 4.0), 0.0001)

    @Test fun estimateCombinesMultipleDrinks() {
        val result = CaffeineEngine.estimate(listOf(intake(100.0), intake(50.0)), 4 * 3_600_000L)
        assertEquals(75.0, result.typical, 0.0001)
    }

    @Test fun futureDrinkIsNotCounted() {
        val result = CaffeineEngine.estimate(listOf(intake(100.0, 5_000L)), 1_000L)
        assertEquals(0.0, result.typical, 0.0001)
    }

    @Test fun smokingSpeedsTypicalClearance() {
        val base = CaffeineEngine.halfLives(CaffeineProfile()).typical
        val smoker = CaffeineEngine.halfLives(CaffeineProfile(smokingLevel = SmokingLevel.ELEVEN_TO_TWENTY)).typical
        assertTrue(smoker < base)
    }

    @Test fun estrogenMedicationSlowsTypicalClearance() {
        val base = CaffeineEngine.halfLives(CaffeineProfile()).typical
        val adjusted = CaffeineEngine.halfLives(CaffeineProfile(usesEstrogenMedication = true)).typical
        assertTrue(adjusted > base)
    }

    @Test fun secondTrimesterSlowsTypicalClearance() {
        val adjusted = CaffeineEngine.halfLives(CaffeineProfile(reproductiveStatus = ReproductiveStatus.SECOND_TRIMESTER))
        assertEquals(8.0, adjusted.typical, 0.0001)
    }

    @Test fun highUncertaintyProfileKeepsWideSlowBound() {
        val adjusted = CaffeineEngine.halfLives(CaffeineProfile(hasLiverCondition = true))
        assertTrue(adjusted.slow <= 24.0)
        assertTrue(adjusted.slow >= adjusted.typical)
    }

    @Test fun weightAdjustsSingleDoseReference() {
        assertEquals(150.0, CaffeineEngine.referenceLimits(CaffeineProfile(weightKg = 50.0)).singleDoseMg, 0.0001)
    }

    @Test fun populationCeilingCapsSingleDose() {
        assertEquals(200.0, CaffeineEngine.referenceLimits(CaffeineProfile(weightKg = 100.0)).singleDoseMg, 0.0001)
    }

    @Test fun weightAdjustsDailyReference() {
        assertEquals(285.0, CaffeineEngine.referenceLimits(CaffeineProfile(weightKg = 50.0)).dailyMg, 0.0001)
    }

    @Test fun pregnancyCapsDailyReferenceAtTwoHundred() {
        val limits = CaffeineEngine.referenceLimits(CaffeineProfile(weightKg = 70.0, reproductiveStatus = ReproductiveStatus.THIRD_TRIMESTER))
        assertEquals(200.0, limits.dailyMg, 0.0001)
    }

    @Test fun dailyStatusHasThreeThresholds() {
        assertEquals(DailyStatus.BELOW, CaffeineEngine.dailyStatus(299.0, 400.0))
        assertEquals(DailyStatus.APPROACHING, CaffeineEngine.dailyStatus(300.0, 400.0))
        assertEquals(DailyStatus.REACHED, CaffeineEngine.dailyStatus(400.0, 400.0))
    }

    @Test fun singleDoseReferenceIsInclusive() {
        assertFalse(CaffeineEngine.reachesSingleDoseReference(199.9))
        assertTrue(CaffeineEngine.reachesSingleDoseReference(200.0))
    }

    @Test fun hoursToFiftyMgMatchesOneHalfLifeFromHundred() {
        assertEquals(4.0, CaffeineEngine.hoursToReference(100.0, 4.0), 0.0001)
    }

    @Test fun doseBelowBedtimeReferenceNeedsNoCutoffHours() {
        assertEquals(0.0, CaffeineEngine.hoursToReference(40.0, 4.0), 0.0001)
    }

    @Test fun curveContainsExactStartAndEnd() {
        val curve = CaffeineEngine.curve(listOf(intake(100.0)), 0L, 3_600_000L, intervalMinutes = 30)
        assertEquals(0L, curve.first().epochMillis)
        assertEquals(3_600_000L, curve.last().epochMillis)
        assertEquals(3, curve.size)
    }

    @Test fun nextBedtimeAlwaysFollowsReferenceTime() {
        val zone = ZoneId.of("Asia/Tokyo")
        val from = LocalDateTime.of(2026, 8, 14, 23, 30).atZone(zone).toInstant().toEpochMilli()
        val bedtime = CaffeineEngine.nextBedtime(CaffeineProfile(bedtimeHour = 23), from, zone)
        assertTrue(bedtime > from)
        assertEquals(23, java.time.Instant.ofEpochMilli(bedtime).atZone(zone).hour)
    }

    @Test fun curveAnchorsMatchInstantaneousIntakeWithoutBackdatingTheJump() {
        val takenAt = 7 * 60_000L + 123L
        val now = takenAt + 531L
        val bedtime = 22 * 60_000L + 77L
        val records = listOf(intake(95.0, takenAt))
        val points = CaffeineEngine.curve(records, 0L, 60 * 60_000L,
            includingEpochMillis = listOf(now, bedtime))
        assertEquals(0.0, points.single { it.epochMillis == takenAt - 1L }.estimate.typical, 0.0001)
        assertEquals(95.0, points.single { it.epochMillis == takenAt }.estimate.typical, 0.0001)
        assertEquals(CaffeineEngine.estimate(records, now), points.single { it.epochMillis == now }.estimate)
        assertEquals(CaffeineEngine.estimate(records, bedtime), points.single { it.epochMillis == bedtime }.estimate)
        assertEquals(points.size, points.map { it.epochMillis }.distinct().size)
    }

    @Test fun previousDayResidualSurvivesMidnightAndFutureDoseIsExcluded() {
        val zone = ZoneId.of("Asia/Tokyo")
        val midnight = LocalDate.of(2026, 9, 6).atStartOfDay(zone).toInstant().toEpochMilli()
        val past = intake(100.0, midnight - 3_600_000L)
        val future = intake(200.0, midnight + 3_600_000L)
        assertEquals(CaffeineEngine.remaining(100.0, 1.0, 4.0),
            CaffeineEngine.estimate(listOf(past, future), midnight).typical, 0.0001)
    }

    @Test fun catalogContainsAllCurrentChoiceGroups() {
        assertEquals(8, DrinkCatalog.presets.size)
        assertEquals(9, DrinkCatalog.quickEstimateFamilies.size)
        assertEquals(27, DrinkCatalog.quickEstimateFamilies.sumOf { it.options.size })
        assertEquals(31, DrinkCatalog.packagedDrinkPresets.size)
        assertEquals(87, DrinkCatalog.allPresets.size)
    }

    @Test fun catalogIdsAreUnique() {
        assertEquals(DrinkCatalog.allPresets.size, DrinkCatalog.allPresets.map { it.id }.distinct().size)
    }

    @Test fun packagedPickerUsesMarketCatalogInsteadOfTranslatedJapanProducts() {
        val japanese = DrinkCatalog.packagedDrinksFor(DrinkMarket.JAPAN)
        val chinese = DrinkCatalog.packagedDrinksFor(DrinkMarket.CHINA)
        val american = DrinkCatalog.packagedDrinksFor(DrinkMarket.UNITED_STATES)
        val international = DrinkCatalog.packagedDrinksFor(DrinkMarket.INTERNATIONAL)

        assertEquals(11, japanese.size)
        assertEquals(14, chinese.size)
        assertEquals(8, american.size)
        assertEquals(2, international.size)
        assertTrue(chinese.none { it.id in DrinkCatalog.japanOnlyDrinkIds })
        assertTrue(chinese.none { it.id.startsWith("official-eastroc-cn-") })
        assertTrue(chinese.any { it.id == "official-red-bull-cn-250" })
        assertTrue(chinese.any { it.id.startsWith("estimate-generic-cola") })
        assertTrue(japanese.any { it.id.startsWith("official-craft-boss-") })
        assertTrue(japanese.any { it.id.startsWith("official-kirin-") })
        assertTrue(american.any { it.id == "official-coca-cola-us-original-12oz" })
        assertTrue(american.any { it.id == "official-monster-energy-us-16oz" })
    }

    @Test fun systemLocalizationUsesLanguageAndRegionWithoutBorrowingAnotherMarket() {
        assertEquals(DrinkMarket.CHINA, LocalizationPreference.SYSTEM.resolve(Locale.forLanguageTag("zh-Hans-CN")).market)
        assertEquals(DrinkMarket.JAPAN, LocalizationPreference.SYSTEM.resolve(Locale.JAPAN).market)
        assertEquals(DrinkMarket.UNITED_STATES, LocalizationPreference.SYSTEM.resolve(Locale.US).market)
        val france = LocalizationPreference.SYSTEM.resolve(Locale.FRANCE)
        assertEquals("en-001", france.languageTag)
        assertEquals(DrinkMarket.INTERNATIONAL, france.market)
    }

    @Test fun marketSpecificDrinkNamesRemainInTheLocalLanguage() {
        assertEquals("モンスターエナジー 355 ml", DrinkCatalog.japanPackagedDrinkPresets.first().customName)
        assertEquals("雀巢速溶咖啡 150 ml", DrinkCatalog.chinaPackagedDrinkPresets.first().customName)
        assertEquals("Coca-Cola Original 12 fl oz", DrinkCatalog.unitedStatesPackagedDrinkPresets.first().customName)
    }

    @Test fun drinkPickerKeysStayUniqueAcrossSections() {
        val keys = buildList {
            addAll(DrinkCatalog.presets.map { DrinkPickerKeys.preset(it.id) })
            addAll(DrinkCatalog.quickEstimateFamilies.map { DrinkPickerKeys.family(it.id) })
            addAll(DrinkCatalog.packagedDrinkPresets.map { DrinkPickerKeys.packaged(it.id) })
            addAll(DrinkCatalog.presets.map { DrinkPickerKeys.frequent(it.id) })
            addAll(DrinkCatalog.presets.map { DrinkPickerKeys.custom(it.id) })
        }
        assertEquals(keys.size, keys.distinct().size)
    }

    @Test fun everyRestaurantFamilyHasSmlAndVolumes() {
        DrinkCatalog.quickEstimateFamilies.forEach { family ->
            assertEquals(listOf("S", "M", "L"), family.options.map { it.size })
            assertEquals(listOf(200.0, 300.0, 400.0), family.options.map { it.drink.volumeMl })
        }
    }

    @Test fun bottledTeaReferencesAreNotInflated() {
        val tea = DrinkCatalog.japanPackagedDrinkPresets.filter {
            it.id.startsWith("official-kirin") ||
                it.id.startsWith("official-itoen") ||
                it.id.startsWith("official-suntory")
        }
        assertTrue(tea.isNotEmpty())
        assertTrue(tea.all { it.caffeineMg in 40.0..70.0 })
    }

    @Test fun estimateOrderingRemainsFastTypicalSlow() {
        val result = CaffeineEngine.estimate(listOf(intake(100.0)), 4 * 3_600_000L)
        assertTrue(result.fast <= result.typical)
        assertTrue(result.typical <= result.slow)
        assertTrue(abs(result.typical - 50.0) < 0.001)
    }

    @Test fun weeklyTrendUsesSevenCalendarDaysAndExplicitAverages() {
        val zone = ZoneId.of("Asia/Tokyo")
        val endDate = LocalDate.of(2026, 8, 23)
        fun at(date: LocalDate, hour: Int): Long = date.atTime(hour, 0).atZone(zone).toInstant().toEpochMilli()
        val records = listOf(
            intake(100.0, at(endDate.minusDays(2), 8)),
            intake(100.0, at(endDate.minusDays(2), 14)),
            intake(200.0, at(endDate, 10)),
            intake(200.0, at(endDate, 11)),
        )

        val summary = CaffeineTrendEngine.summarize(
            records,
            CaffeineProfile(bedtimeHour = 23),
            TrendPeriod.WEEK,
            endDate,
            zone,
        )

        assertEquals(7, summary.days.size)
        assertEquals(endDate.minusDays(6), summary.startDate)
        assertEquals(600.0 / 7.0, summary.averageDailyMg, 0.0001)
        assertEquals(2, summary.recordedDayCount)
        assertEquals(1, summary.daysAtOrAboveReference)
        assertEquals(IntakeTimeBand.LATE_MORNING, summary.mostCommonTimeBand)
        assertTrue(summary.averageBedtimeResidualMg > 0)
    }

    @Test fun trendTimeBandsKeepDocumentedBoundaries() {
        assertEquals(IntakeTimeBand.NIGHT, CaffeineTrendEngine.timeBand(LocalTime.of(4, 59)))
        assertEquals(IntakeTimeBand.MORNING, CaffeineTrendEngine.timeBand(LocalTime.of(5, 0)))
        assertEquals(IntakeTimeBand.LATE_MORNING, CaffeineTrendEngine.timeBand(LocalTime.of(9, 0)))
        assertEquals(IntakeTimeBand.AFTERNOON, CaffeineTrendEngine.timeBand(LocalTime.of(12, 0)))
        assertEquals(IntakeTimeBand.EVENING, CaffeineTrendEngine.timeBand(LocalTime.of(17, 0)))
        assertEquals(IntakeTimeBand.NIGHT, CaffeineTrendEngine.timeBand(LocalTime.of(21, 0)))
    }

    @Test fun emptyProfileUsesGeneralReferencesAndDefaultSchedule() {
        val profile = CaffeineProfile()
        val limits = CaffeineEngine.referenceLimits(profile)
        assertEquals(200.0, limits.singleDoseMg, 0.0)
        assertEquals(400.0, limits.dailyMg, 0.0)
        assertEquals(23, profile.bedtimeHour)
        assertEquals(7, profile.wakeHour)
        assertEquals(CaffeineEngine.halfLives(), CaffeineEngine.halfLives(profile))
    }

    @Test fun profileMeasurementsCanBeOmittedIndependentlyOrCleared() {
        val profile = CaffeineProfile(bedtimeHour = 22, hasLiverCondition = true)
        assertEquals(profile, profile.withMeasurements("", ""))
        assertEquals(profile.copy(ageYears = 35), profile.withMeasurements("35", ""))
        assertEquals(profile.copy(weightKg = 58.5), profile.withMeasurements("", "58.5"))
        assertEquals(profile, profile.copy(ageYears = 35, weightKg = 58.5).withMeasurements("", ""))
    }

    @Test fun invalidNonemptyProfileMeasurementsAreStillRejected() {
        val profile = CaffeineProfile()
        for (age in listOf("17", "101", "invalid")) assertNull(profile.withMeasurements(age, ""))
        for (weight in listOf("29.9", "300.1", ".", "NaN")) assertNull(profile.withMeasurements("", weight))
        assertEquals(profile.copy(ageYears = 18, weightKg = 30.0), profile.withMeasurements("18", "30"))
        assertEquals(profile.copy(ageYears = 100, weightKg = 300.0), profile.withMeasurements("100", "300"))
    }

    @Test fun csvExportKeepsNewestFirstAndEscapesUserText() {
        val older = intake(95.0, 100L)
        val newer = CaffeineIntake(
            id = "newer",
            drinkId = "custom",
            name = "Office, \"large\"",
            caffeineMg = 88.0,
            volumeMl = 350.0,
            takenAtEpochMillis = 200L,
        )
        val csv = CaffeineExport.csv(listOf(older, newer))

        assertTrue(csv.startsWith("\uFEFFtaken_at,name,caffeine_mg,volume_ml\n"))
        assertTrue(csv.contains("\"Office, \"\"large\"\"\",88.00,350.00"))
        assertTrue(csv.indexOf("Office") < csv.indexOf("Test"))
    }
}
