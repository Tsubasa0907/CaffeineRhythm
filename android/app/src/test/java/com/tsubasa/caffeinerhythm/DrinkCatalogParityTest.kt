package com.tsubasa.caffeinerhythm

import com.tsubasa.caffeinerhythm.data.DrinkCatalog
import com.tsubasa.caffeinerhythm.data.DrinkMarket
import org.junit.Assert.*
import org.junit.Test

class DrinkCatalogParityTest {
    @Test fun mainlandExactSkuAmountsAndSizesMatchApprovedBuild13() {
        val expected = mapOf(
            "estimate-nescafe-cn-instant-coffee-150" to (55.0 to 150.0),
            "official-red-bull-cn-250" to (50.0 to 250.0),
            "estimate-cn-tea-oriental-leaf-jasmine-500" to (45.0 to 500.0),
            "estimate-cn-tea-suntory-oolong-500" to (69.0 to 500.0),
            "estimate-cn-tea-itoen-green-500" to (59.0 to 500.0),
            "estimate-cn-tea-master-kong-jasmine-500" to (21.0 to 500.0),
            "estimate-cn-tea-vita-jasmine-500" to (67.0 to 500.0),
            "estimate-cn-tea-cestbon-green-430" to (70.0 to 430.0),
            "estimate-cn-tea-chun-cha-she-jasmine-480" to (43.0 to 480.0),
            "estimate-cn-tea-rangcha-green-500" to (59.0 to 500.0),
            "official-libaojian-cn-original-100" to (20.0 to 100.0),
            "official-libaojian-cn-original-150" to (30.0 to 150.0),
        )
        assertEquals(expected, DrinkCatalog.chinaPackagedDrinkPresets.associate { it.id to (it.caffeineMg to it.volumeMl) })
    }

    @Test fun sharedOptionsRemainAndMarketCatalogsDoNotLeak() {
        assertEquals(8, DrinkCatalog.presets.size)
        assertEquals(27, DrinkCatalog.quickEstimateFamilies.sumOf { it.options.size })
        assertEquals(2, DrinkCatalog.commonPackagedDrinkPresets.size)
        for (market in DrinkMarket.entries) {
            val local = DrinkCatalog.countryPackagedDrinksFor(market)
            assertEquals(DrinkCatalog.commonPackagedDrinkPresets + local,
                DrinkCatalog.packagedDrinksFor(market))
            for (other in DrinkMarket.entries.filter { it != market }) {
                DrinkCatalog.countryPackagedDrinksFor(other).forEach {
                    assertFalse("${it.id} leaked into $market", DrinkCatalog.isVisibleInPicker(it, market))
                }
            }
        }
        assertTrue(DrinkCatalog.countryPackagedDrinksFor(DrinkMarket.INTERNATIONAL).isEmpty())
    }

    @Test fun measuredTeasStayEstimatesAndLegacyRecordsRemainDecodable() {
        val teas = DrinkCatalog.chinaPackagedDrinkPresets.filter { it.id.startsWith("estimate-cn-tea-") }
        assertEquals(8, teas.size)
        teas.forEach { assertTrue(it.usesEstimatedCaffeine) }
        DrinkCatalog.legacyChinaPackagedDrinkPresets.forEach {
            assertNotNull(DrinkCatalog.find(it.id))
            assertFalse(DrinkCatalog.countryPackagedDrinksFor(DrinkMarket.CHINA).contains(it))
        }
        assertEquals(DrinkCatalog.allPresets.size, DrinkCatalog.allPresets.map { it.id }.toSet().size)
    }
}
