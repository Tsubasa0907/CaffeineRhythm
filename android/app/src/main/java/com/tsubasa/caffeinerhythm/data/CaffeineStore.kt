package com.tsubasa.caffeinerhythm.data

import android.content.Context
import android.content.ComponentName
import android.content.pm.PackageManager
import android.content.res.Resources
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableLongStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import com.tsubasa.caffeinerhythm.model.CaffeineIntake
import com.tsubasa.caffeinerhythm.model.CaffeineProfile
import com.tsubasa.caffeinerhythm.model.DrinkPreset
import com.tsubasa.caffeinerhythm.model.ReproductiveStatus
import com.tsubasa.caffeinerhythm.model.SmokingLevel
import org.json.JSONArray
import org.json.JSONObject
import java.util.UUID

enum class AppTheme {
    PEACH_MILK,
    GRAPEFRUIT,
    APRICOT,
    MIST_BLUE,
    SAGE,
}

private object AppIconManager {
    private val aliases = mapOf(
        AppTheme.PEACH_MILK to "icon.PeachMilk",
        AppTheme.GRAPEFRUIT to "icon.Grapefruit",
        AppTheme.APRICOT to "icon.Apricot",
        AppTheme.MIST_BLUE to "icon.MistBlue",
        AppTheme.SAGE to "icon.Sage",
    )

    fun apply(context: Context, theme: AppTheme) {
        val manager = context.packageManager
        val selected = aliases.getValue(theme)
        aliases.values.forEach { alias ->
            manager.setComponentEnabledSetting(
                ComponentName(context.packageName, "${context.packageName}.$alias"),
                if (alias == selected) PackageManager.COMPONENT_ENABLED_STATE_ENABLED
                else PackageManager.COMPONENT_ENABLED_STATE_DISABLED,
                PackageManager.DONT_KILL_APP,
            )
        }
    }
}

class CaffeineStore(
    private val context: Context,
    private val clock: () -> Long = System::currentTimeMillis,
) {
    data class DeletedRecord(val intake: CaffeineIntake, val index: Int)

    companion object {
        const val RECORD_DELETION_WINDOW_MILLIS = 60 * 60 * 1_000L
        private const val PREFS = "caffeine-rhythm.android"
        private const val RECORDS = "records"
        private const val CUSTOM_DRINKS = "custom-drinks"
        private const val PROFILE = "profile"
        private const val THEME = "theme"
        private const val LOCALIZATION_PREFERENCE = "localization-preference"
    }

    private val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    /** A single observable time snapshot shared by totals and forecasts. */
    var calculationEpochMillis by mutableLongStateOf(clock())
        private set

    fun refreshCalculations(atEpochMillis: Long = clock()) {
        calculationEpochMillis = atEpochMillis
    }

    var records by mutableStateOf(loadRecords())
        private set
    var customDrinks by mutableStateOf(loadCustomDrinks())
        private set
    var profile by mutableStateOf(loadProfile())
        private set
    var theme by mutableStateOf(loadTheme())
        private set
    var localizationPreference by mutableStateOf(loadLocalizationPreference())
        private set

    init {
        AppIconManager.apply(context, theme)
    }

    val todayRecords: List<CaffeineIntake>
        get() {
            val zone = java.time.ZoneId.systemDefault()
            val today = java.time.Instant.ofEpochMilli(calculationEpochMillis).atZone(zone).toLocalDate()
            return records.filter {
                it.takenAtEpochMillis <= calculationEpochMillis && it.takenAt.atZone(zone).toLocalDate() == today
            }.sortedByDescending { it.takenAtEpochMillis }
        }

    val allRecords: List<CaffeineIntake> get() = records.sortedByDescending { it.takenAtEpochMillis }

    val localization: LocalizationResolution
        get() = localizationPreference.resolve(Resources.getSystem().configuration.locales[0])

    fun add(
        drink: DrinkPreset,
        atEpochMillis: Long = clock(),
        localizedName: String? = null,
    ) {
        val baseName = localizedName
            ?: drink.nameRes?.let(context::getString)
            ?: drink.customName.orEmpty()
        val name = if (localizedName == null) drink.size?.let { "$baseName $it" } ?: baseName else baseName
        records = records + CaffeineIntake(
            id = UUID.randomUUID().toString(),
            drinkId = drink.id,
            name = name,
            caffeineMg = drink.caffeineMg,
            volumeMl = drink.volumeMl,
            takenAtEpochMillis = atEpochMillis,
        )
        saveRecords()
    }

    fun saveCustomDrink(name: String, caffeineMg: Double): DrinkPreset? {
        val normalized = name.trim()
        if (normalized.isEmpty() || caffeineMg <= 0 || caffeineMg > 1_000) return null
        customDrinks.firstOrNull {
            it.customName.equals(normalized, ignoreCase = true) &&
                kotlin.math.abs(it.caffeineMg - caffeineMg) < 0.01
        }?.let { return it }

        val drink = DrinkPreset(
            id = "custom-${UUID.randomUUID()}",
            customName = normalized,
            caffeineMg = caffeineMg,
        )
        customDrinks = listOf(drink) + customDrinks
        saveCustomDrinks()
        return drink
    }

    fun deleteCustomDrink(drink: DrinkPreset) {
        customDrinks = customDrinks.filterNot { it.id == drink.id }
        saveCustomDrinks()
    }

    fun frequentDrinks(limit: Int = 5): List<DrinkPreset> {
        if (limit <= 0) return emptyList()
        val available = (DrinkCatalog.allPresets + customDrinks).associateBy { it.id }
        data class Usage(val count: Int, val lastAt: Long)
        val usage = mutableMapOf<String, Usage>()
        records.forEach { record ->
            if (available[record.drinkId] != null) {
                val old = usage[record.drinkId]
                usage[record.drinkId] = Usage(
                    count = (old?.count ?: 0) + 1,
                    lastAt = maxOf(old?.lastAt ?: Long.MIN_VALUE, record.takenAtEpochMillis),
                )
            }
        }
        return usage.entries
            .sortedWith(
                compareByDescending<Map.Entry<String, Usage>> { it.value.count }
                    .thenByDescending { it.value.lastAt }
                    .thenBy { it.key }
            )
            .take(limit)
            .mapNotNull { available[it.key] }
    }

    fun canDelete(intake: CaffeineIntake, now: Long = calculationEpochMillis): Boolean {
        val elapsed = now - intake.takenAtEpochMillis
        return elapsed in 0..RECORD_DELETION_WINDOW_MILLIS
    }

    fun delete(intake: CaffeineIntake, now: Long = clock()): DeletedRecord? {
        val index = records.indexOfFirst { it.id == intake.id }
        if (index < 0) return null
        refreshCalculations(now)
        if (!canDelete(records[index], now)) return null
        val deleted = DeletedRecord(records[index], index)
        records = records.toMutableList().also { it.removeAt(index) }
        saveRecords()
        return deleted
    }

    fun restore(deleted: DeletedRecord) {
        if (records.any { it.id == deleted.intake.id }) return
        records = records.toMutableList().also {
            it.add(deleted.index.coerceIn(0, it.size), deleted.intake)
        }
        saveRecords()
    }

    fun updateProfile(next: CaffeineProfile) {
        profile = next
        refreshCalculations()
        prefs.edit().putString(PROFILE, profileToJson(next).toString()).apply()
    }

    fun updateTheme(next: AppTheme) {
        theme = next
        prefs.edit().putString(THEME, next.name).apply()
        AppIconManager.apply(context, next)
    }

    fun updateLocalizationPreference(next: LocalizationPreference) {
        localizationPreference = next
        prefs.edit().putString(LOCALIZATION_PREFERENCE, next.name).apply()
    }

    fun deleteAllLocalData() {
        val retainedLocalization = localizationPreference
        records = emptyList()
        customDrinks = emptyList()
        profile = CaffeineProfile()
        theme = AppTheme.MIST_BLUE
        AppIconManager.apply(context, AppTheme.MIST_BLUE)
        prefs.edit()
            .clear()
            .putString(LOCALIZATION_PREFERENCE, retainedLocalization.name)
            .apply()
        refreshCalculations()
    }

    private fun saveRecords() {
        val array = JSONArray()
        records.forEach { intake ->
            array.put(JSONObject().apply {
                put("id", intake.id)
                put("drinkId", intake.drinkId)
                put("name", intake.name)
                put("caffeineMg", intake.caffeineMg)
                put("volumeMl", intake.volumeMl ?: JSONObject.NULL)
                put("takenAt", intake.takenAtEpochMillis)
            })
        }
        prefs.edit().putString(RECORDS, array.toString()).apply()
        refreshCalculations()
    }

    private fun loadRecords(): List<CaffeineIntake> = runCatching {
        val array = JSONArray(prefs.getString(RECORDS, "[]"))
        buildList {
            for (index in 0 until array.length()) {
                val value = array.getJSONObject(index)
                add(CaffeineIntake(
                    id = value.getString("id"),
                    drinkId = value.getString("drinkId"),
                    name = value.optString("name"),
                    caffeineMg = value.getDouble("caffeineMg"),
                    volumeMl = if (value.isNull("volumeMl")) null else value.getDouble("volumeMl"),
                    takenAtEpochMillis = value.getLong("takenAt"),
                ))
            }
        }
    }.getOrDefault(emptyList())

    private fun saveCustomDrinks() {
        val array = JSONArray()
        customDrinks.forEach { drink ->
            array.put(JSONObject().apply {
                put("id", drink.id)
                put("name", drink.customName)
                put("caffeineMg", drink.caffeineMg)
            })
        }
        prefs.edit().putString(CUSTOM_DRINKS, array.toString()).apply()
    }

    private fun loadCustomDrinks(): List<DrinkPreset> = runCatching {
        val array = JSONArray(prefs.getString(CUSTOM_DRINKS, "[]"))
        buildList {
            for (index in 0 until array.length()) {
                val value = array.getJSONObject(index)
                add(DrinkPreset(
                    id = value.getString("id"),
                    customName = value.getString("name"),
                    caffeineMg = value.getDouble("caffeineMg"),
                ))
            }
        }
    }.getOrDefault(emptyList())

    private fun profileToJson(value: CaffeineProfile) = JSONObject().apply {
        put("ageYears", value.ageYears ?: JSONObject.NULL)
        put("bedtimeHour", value.bedtimeHour)
        put("bedtimeMinute", value.bedtimeMinute)
        put("wakeHour", value.wakeHour)
        put("wakeMinute", value.wakeMinute)
        put("weightKg", value.weightKg ?: JSONObject.NULL)
        put("smokingLevel", value.smokingLevel.name)
        put("usesEstrogenMedication", value.usesEstrogenMedication)
        put("reproductiveStatus", value.reproductiveStatus.name)
        put("hasLiverCondition", value.hasLiverCondition)
        put("usesKnownInteractingMedication", value.usesKnownInteractingMedication)
    }

    private fun loadProfile(): CaffeineProfile = runCatching {
        val value = JSONObject(prefs.getString(PROFILE, "{}") ?: "{}")
        CaffeineProfile(
            ageYears = if (value.isNull("ageYears")) null else value.optInt("ageYears"),
            bedtimeHour = value.optInt("bedtimeHour", 23),
            bedtimeMinute = value.optInt("bedtimeMinute", 0),
            wakeHour = value.optInt("wakeHour", 7),
            wakeMinute = value.optInt("wakeMinute", 0),
            weightKg = if (value.isNull("weightKg")) null else value.optDouble("weightKg"),
            smokingLevel = runCatching {
                SmokingLevel.valueOf(value.optString("smokingLevel", SmokingLevel.NONE.name))
            }.getOrDefault(SmokingLevel.NONE),
            usesEstrogenMedication = value.optBoolean("usesEstrogenMedication", false),
            reproductiveStatus = runCatching {
                ReproductiveStatus.valueOf(
                    value.optString("reproductiveStatus", ReproductiveStatus.NOT_APPLICABLE.name)
                )
            }.getOrDefault(ReproductiveStatus.NOT_APPLICABLE),
            hasLiverCondition = value.optBoolean("hasLiverCondition", false),
            usesKnownInteractingMedication = value.optBoolean("usesKnownInteractingMedication", false),
        )
    }.getOrDefault(CaffeineProfile())

    private fun loadTheme(): AppTheme = runCatching {
        AppTheme.valueOf(prefs.getString(THEME, AppTheme.MIST_BLUE.name).orEmpty())
    }.getOrDefault(AppTheme.MIST_BLUE)

    private fun loadLocalizationPreference(): LocalizationPreference = runCatching {
        LocalizationPreference.valueOf(
            prefs.getString(LOCALIZATION_PREFERENCE, LocalizationPreference.SYSTEM.name).orEmpty()
        )
    }.getOrDefault(LocalizationPreference.SYSTEM)
}
