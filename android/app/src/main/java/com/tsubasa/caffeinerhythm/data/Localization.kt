package com.tsubasa.caffeinerhythm.data

import java.util.Locale

enum class DrinkMarket {
    INTERNATIONAL,
    CHINA,
    JAPAN,
    UNITED_STATES,
}

data class LocalizationResolution(
    val languageTag: String,
    val market: DrinkMarket,
)

enum class LocalizationPreference {
    SYSTEM,
    CHINA,
    JAPAN,
    UNITED_STATES,
    INTERNATIONAL_ENGLISH;

    fun resolve(systemLocale: Locale): LocalizationResolution = when (this) {
        CHINA -> LocalizationResolution("zh-Hans-CN", DrinkMarket.CHINA)
        JAPAN -> LocalizationResolution("ja-JP", DrinkMarket.JAPAN)
        UNITED_STATES -> LocalizationResolution("en-US", DrinkMarket.UNITED_STATES)
        INTERNATIONAL_ENGLISH -> LocalizationResolution("en-001", DrinkMarket.INTERNATIONAL)
        SYSTEM -> resolveSystemLocale(systemLocale)
    }

    companion object {
        private fun resolveSystemLocale(locale: Locale): LocalizationResolution {
            val language = locale.language.lowercase()
            val region = locale.country.uppercase()
            return when (language) {
                "zh" -> LocalizationResolution(
                    "zh-Hans-${region.ifEmpty { "CN" }}",
                    if (region == "CN") DrinkMarket.CHINA else DrinkMarket.INTERNATIONAL,
                )
                "ja" -> LocalizationResolution(
                    "ja-${region.ifEmpty { "JP" }}",
                    if (region == "JP" || region.isEmpty()) DrinkMarket.JAPAN else DrinkMarket.INTERNATIONAL,
                )
                "en" -> LocalizationResolution(
                    if (region.isEmpty()) "en-001" else "en-$region",
                    if (region == "US") DrinkMarket.UNITED_STATES else DrinkMarket.INTERNATIONAL,
                )
                else -> LocalizationResolution("en-001", DrinkMarket.INTERNATIONAL)
            }
        }
    }
}
