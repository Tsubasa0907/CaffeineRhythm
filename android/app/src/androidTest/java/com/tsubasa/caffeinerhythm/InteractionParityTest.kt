package com.tsubasa.caffeinerhythm

import android.content.Context
import android.content.ContextWrapper
import android.content.SharedPreferences
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.test.assertIsDisplayed
import androidx.compose.ui.test.assertTextContains
import androidx.compose.ui.test.assertTextEquals
import androidx.compose.ui.test.hasTestTag
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.compose.ui.test.onAllNodesWithTag
import androidx.compose.ui.test.onFirst
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performScrollTo
import androidx.compose.ui.test.performScrollToNode
import androidx.compose.ui.test.performTextInput
import androidx.compose.ui.test.performTouchInput
import androidx.compose.ui.test.click
import androidx.test.ext.junit.runners.AndroidJUnit4
import androidx.test.platform.app.InstrumentationRegistry
import com.tsubasa.caffeinerhythm.data.CaffeineStore
import com.tsubasa.caffeinerhythm.data.DrinkCatalog
import com.tsubasa.caffeinerhythm.data.LocalizationPreference
import com.tsubasa.caffeinerhythm.model.CaffeineEngine
import com.tsubasa.caffeinerhythm.model.CaffeineProfile
import com.tsubasa.caffeinerhythm.ui.CaffeineRhythmApp
import com.tsubasa.caffeinerhythm.ui.theme.CaffeineRhythmTheme
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import java.time.Instant
import java.time.ZoneId
import java.time.format.DateTimeFormatter
import java.util.Locale
import java.util.UUID
import java.util.concurrent.atomic.AtomicLong

/** Instrumentation-only fixtures, isolated from the app's real preference file. */
@RunWith(AndroidJUnit4::class)
class InteractionParityTest {
    @get:Rule val compose = createComposeRule()
    private lateinit var context: Context
    private lateinit var store: CaffeineStore
    private val clock = AtomicLong(System.currentTimeMillis())
    private lateinit var prefs: SharedPreferences
    private val greenTea get() = DrinkCatalog.presets.single { it.id == "green-tea" }

    @Before fun prepare() {
        val target = InstrumentationRegistry.getInstrumentation().targetContext
        val testPrefs = "interaction-test-${UUID.randomUUID()}"
        context = object : ContextWrapper(target) {
            override fun getSharedPreferences(name: String?, mode: Int): SharedPreferences =
                target.getSharedPreferences(testPrefs, mode)
        }
        prefs = context.getSharedPreferences("isolated", Context.MODE_PRIVATE)
        clock.set(System.currentTimeMillis())
        store = CaffeineStore(context, clock::get)
    }

    @After fun cleanUp() {
        prefs.edit().clear().commit()
    }

    private fun showApp() {
        compose.setContent { CaffeineRhythmTheme(store.theme) { CaffeineRhythmApp(store) } }
        compose.waitForIdle()
    }

    private fun select(id: String, replacing: Boolean = false) {
        compose.onNodeWithTag(if (replacing) "today.selection" else "today.choose").performClick()
        compose.onNodeWithTag("drink.picker").performScrollToNode(hasTestTag("drink.$id"))
        compose.onAllNodesWithTag("drink.$id").onFirst().performClick()
    }

    private fun assertCurrentMetrics() {
        val now = store.calculationEpochMillis
        val estimate = CaffeineEngine.estimate(store.records, now, store.profile)
        val bedtime = CaffeineEngine.nextBedtime(store.profile, now)
        val atBedtime = CaffeineEngine.estimate(store.records, bedtime, store.profile)
        compose.onNodeWithTag("today.currentRemaining").assertTextEquals(context.getString(R.string.mg_value, estimate.typical))
        compose.onNodeWithTag("today.recordedTotal").assertTextContains(
            context.getString(R.string.total_value, CaffeineEngine.total(store.todayRecords), CaffeineEngine.referenceLimits(store.profile).dailyMg), substring = true)
        if (estimate.slow >= 0.5) {
            compose.onNodeWithTag("today.currentRange").assertTextEquals(context.getString(R.string.estimate_range, estimate.fast, estimate.slow))
            compose.onNodeWithTag("today.curveSelection").assertTextEquals(context.getString(R.string.range_value, estimate.fast, estimate.slow))
            val time = Instant.ofEpochMilli(bedtime).atZone(ZoneId.systemDefault()).format(DateTimeFormatter.ofPattern("HH:mm", Locale.getDefault()))
            compose.onNodeWithTag("today.recordedBedtime").assertTextEquals(context.getString(R.string.recorded_bedtime_residual, time, atBedtime.fast, atBedtime.slow))
        }
    }

    @Test fun firstSecondAndThirdRecordRespondAcrossWholeButtonAndUpdateEveryMetric() {
        showApp()
        assertCurrentMetrics()
        listOf(0.02f, 0.5f, 0.98f).forEachIndexed { index, fraction ->
            select("green-tea")
            assertEquals(index, store.records.size)
            compose.onNodeWithTag("today.selectedDose", useUnmergedTree = true).assertTextEquals(context.getString(R.string.mg_value, 30.0))
            // Advance while preview is visible: the saved time must be fresh, not preview time.
            clock.addAndGet(2_000L)
            compose.onNodeWithTag("today.record").performTouchInput { click(Offset(width * fraction, height / 2f)) }
            compose.runOnIdle {
                assertEquals(index + 1, store.records.size)
                assertEquals(clock.get(), store.records.last().takenAtEpochMillis)
            }
            assertCurrentMetrics()
        }
    }

    @Test fun presetSizesAndCustomSelectionImmediatelyUpdateWithoutSaving() {
        store.updateProfile(CaffeineProfile(ageYears = 30, weightKg = 70.0))
        showApp()
        select("estimate-common-brewed-coffee-s")
        compose.onNodeWithTag("today.selectedDose", useUnmergedTree = true).assertTextEquals(context.getString(R.string.mg_value, 120.0))
        select("estimate-common-brewed-coffee-m", replacing = true)
        compose.onNodeWithTag("today.selectedDose", useUnmergedTree = true).assertTextEquals(context.getString(R.string.mg_value, 180.0))
        compose.onNodeWithTag("today.previewTotal").assertTextEquals(context.getString(R.string.total_value, 180.0, 399.0))
        compose.onNodeWithTag("today.selection").performClick()
        compose.onNodeWithTag("drink.picker").performScrollToNode(hasTestTag("drink.custom"))
        compose.onNodeWithTag("drink.custom").performClick()
        compose.onNodeWithTag("custom.name").performTextInput("My exact drink")
        compose.onNodeWithTag("custom.dose").performTextInput("55")
        compose.onNodeWithTag("custom.save").performClick()
        compose.onNodeWithTag("today.selectedDose", useUnmergedTree = true).assertTextEquals(context.getString(R.string.mg_value, 55.0))
        compose.onNodeWithTag("today.previewBedtime").assertExists()
        assertTrue(store.records.isEmpty())
        assertEquals("My exact drink", store.customDrinks.single().customName)
    }

    @Test fun textDeleteCancelConfirmAndUndoKeepExactRecordIdentity() {
        store.add(greenTea, clock.get() - 10_000L)
        store.add(greenTea, clock.get() - 20_000L)
        val original = store.records.toList()
        val target = original.first()
        showApp()
        compose.onNodeWithTag("tab.history").performClick()
        compose.onNodeWithTag("history.delete.${target.id}").performClick()
        compose.onNodeWithTag("history.cancelDelete").performClick()
        assertEquals(original, store.records)
        compose.onNodeWithTag("history.delete.${target.id}").performClick()
        compose.onNodeWithTag("history.confirmDelete").performClick()
        compose.runOnIdle { assertEquals(listOf(original.last()), store.records) }
        compose.onNodeWithText(context.getString(R.string.undo)).performClick()
        compose.runOnIdle { assertEquals(original, store.records) }
        compose.onNodeWithTag("tab.today").performClick()
        assertCurrentMetrics()
        val reloaded = CaffeineStore(context, clock::get)
        assertEquals(original, reloaded.records)
    }

    @Test fun deletionRechecksOneHourAtConfirmationEvenWithDialogLeftOpen() {
        store.add(greenTea)
        val original = store.records.single()
        showApp()
        compose.onNodeWithTag("tab.history").performClick()
        compose.onNodeWithTag("history.delete.${original.id}").performClick()
        clock.addAndGet(CaffeineStore.RECORD_DELETION_WINDOW_MILLIS + 1L)
        compose.onNodeWithTag("history.confirmDelete").performClick()
        compose.runOnIdle {
            assertEquals(listOf(original), store.records)
            assertFalse(store.canDelete(original))
        }
        compose.onNodeWithText(context.getString(R.string.delete_record_expired)).assertExists()
    }

    @Test fun sharedClockRefreshAtDayRolloverKeepsYesterdayResidualAndRejectsFuture() {
        val midnight = Instant.ofEpochMilli(clock.get()).atZone(ZoneId.systemDefault()).toLocalDate().plusDays(1)
            .atStartOfDay(ZoneId.systemDefault()).toInstant().toEpochMilli()
        clock.set(midnight - 30 * 60_000L)
        store.add(greenTea)
        store.add(greenTea, midnight + 3_600_000L)
        showApp()
        assertEquals(1, store.todayRecords.size)
        clock.set(midnight + 1L)
        compose.runOnIdle { store.refreshCalculations() }
        assertTrue(store.todayRecords.isEmpty())
        assertCurrentMetrics()
        assertTrue(CaffeineEngine.estimate(store.records, clock.get(), store.profile).typical in 20.0..30.0)
        assertFalse(store.canDelete(store.records.last()))
    }

    @Test fun unchangedProfileSavePreservesFractionalWeightAndReferencesAfterReload() {
        val original = CaffeineProfile(ageYears = 42, weightKg = 58.5)
        store.updateProfile(original)
        val originalLimits = CaffeineEngine.referenceLimits(original)
        showApp()
        compose.onNodeWithTag("tab.profile").performClick()
        compose.onNodeWithTag("profile.weight").assertTextContains("58.5")
        // Save the displayed fields unchanged, exactly as the reported regression.
        compose.onNodeWithTag("profile.save").performScrollTo().performClick()
        compose.onNodeWithTag("profile.saved").assertExists()
        compose.runOnIdle {
            assertEquals(original, store.profile)
            assertEquals(originalLimits, CaffeineEngine.referenceLimits(store.profile))
        }
        val reloaded = CaffeineStore(context, clock::get)
        assertEquals(58.5, reloaded.profile.weightKg!!, 0.0)
        assertEquals(original, reloaded.profile)
        assertEquals(originalLimits, CaffeineEngine.referenceLimits(reloaded.profile))
    }

    @Test fun profileCustomDrinkAndLocalePersistAndRestoreIsIdempotent() {
        val profile = CaffeineProfile(ageYears = 42, weightKg = 58.0, bedtimeHour = 22, bedtimeMinute = 35, usesEstrogenMedication = true)
        store.updateProfile(profile)
        store.updateLocalizationPreference(LocalizationPreference.JAPAN)
        val drink = store.saveCustomDrink("Exact saved name", 64.5)!!
        store.add(drink)
        val original = store.records.single()
        val deleted = store.delete(original)
        assertNotNull(deleted)
        store.restore(deleted!!)
        store.restore(deleted)
        val reloaded = CaffeineStore(context, clock::get)
        assertEquals(profile, reloaded.profile)
        assertEquals(LocalizationPreference.JAPAN, reloaded.localizationPreference)
        assertEquals(drink, reloaded.customDrinks.single())
        assertEquals(original, reloaded.records.single())
        assertNull(reloaded.delete(original.copy(id = "not-a-record")))
    }

    @Test fun newInstallOpensTodayAndAllowsRecordingBeforeAnyProfileSetup() {
        assertTrue(prefs.all.isEmpty())
        showApp()
        compose.onNodeWithTag("today.choose").assertIsDisplayed()
        compose.onNodeWithTag("tab.trends").performClick()
        compose.onNodeWithText(context.getString(R.string.trend_empty)).assertExists()
        compose.onNodeWithTag("tab.history").performClick()
        compose.onNodeWithText(context.getString(R.string.history_empty)).assertExists()
        compose.onNodeWithTag("tab.today").performClick()
        select("green-tea")
        compose.onNodeWithTag("today.record").performClick()
        assertCurrentMetrics()
        val reloaded = CaffeineStore(context, clock::get)
        assertEquals(CaffeineProfile(), reloaded.profile)
        assertEquals("green-tea", reloaded.records.single().drinkId)
        assertEquals(store.records, reloaded.records)
    }

    @Test fun optionalProfileAndLocalResetReturnToAnImmediatelyUsableHome() {
        store.add(greenTea)
        showApp()
        compose.onNodeWithTag("tab.profile").performClick()
        compose.onNodeWithTag("profile.save").performScrollTo().performClick()
        compose.onNodeWithTag("profile.saved").assertExists()
        compose.onNodeWithText(context.getString(R.string.delete_all)).performScrollTo().performClick()
        compose.onNodeWithText(context.getString(R.string.cancel)).performClick()
        assertEquals("green-tea", store.records.single().drinkId)
        compose.onNodeWithText(context.getString(R.string.delete_all)).performScrollTo().performClick()
        compose.onNodeWithText(context.getString(R.string.delete_forever)).performClick()
        compose.onNodeWithTag("today.choose").assertIsDisplayed()
        assertCurrentMetrics()
        assertTrue(CaffeineStore(context, clock::get).records.isEmpty())
    }
}
