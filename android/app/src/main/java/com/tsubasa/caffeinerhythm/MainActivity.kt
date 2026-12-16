package com.tsubasa.caffeinerhythm

import android.graphics.Color
import android.os.Bundle
import androidx.activity.SystemBarStyle
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.appcompat.app.AppCompatActivity
import androidx.appcompat.app.AppCompatDelegate
import androidx.core.os.LocaleListCompat
import com.tsubasa.caffeinerhythm.data.CaffeineStore
import com.tsubasa.caffeinerhythm.data.LocalizationPreference
import com.tsubasa.caffeinerhythm.ui.CaffeineRhythmApp
import com.tsubasa.caffeinerhythm.ui.theme.CaffeineRhythmTheme

class MainActivity : AppCompatActivity() {
    private lateinit var store: CaffeineStore

    override fun onCreate(savedInstanceState: Bundle?) {
        store = CaffeineStore(applicationContext)
        val locales = if (store.localizationPreference == LocalizationPreference.SYSTEM) {
            LocaleListCompat.getEmptyLocaleList()
        } else {
            LocaleListCompat.forLanguageTags(store.localization.languageTag)
        }
        AppCompatDelegate.setApplicationLocales(locales)
        super.onCreate(savedInstanceState)
        enableEdgeToEdge(
            statusBarStyle = SystemBarStyle.light(Color.TRANSPARENT, Color.TRANSPARENT),
        )
        setContent {
            CaffeineRhythmTheme(store.theme) {
                CaffeineRhythmApp(store)
            }
        }
    }

    override fun onResume() {
        super.onResume()
        if (::store.isInitialized) {
            store.refreshCalculations()
        }
    }
}
