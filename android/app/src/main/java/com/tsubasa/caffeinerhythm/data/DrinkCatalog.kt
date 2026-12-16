package com.tsubasa.caffeinerhythm.data

import com.tsubasa.caffeinerhythm.R
import com.tsubasa.caffeinerhythm.model.DrinkPreset
import com.tsubasa.caffeinerhythm.model.QuickDrinkFamily
import com.tsubasa.caffeinerhythm.model.QuickDrinkOption

object DrinkPickerKeys {
    fun frequent(id: String) = "frequent-$id"
    fun custom(id: String) = "custom-$id"
    fun preset(id: String) = "preset-$id"
    fun family(id: String) = "family-$id"
    fun packaged(id: String) = "packaged-$id"
}

object DrinkCatalog {
    val presets = listOf(
        DrinkPreset("brewed-coffee", R.string.drink_brewed, caffeineMg = 95.0, volumeMl = 240.0),
        DrinkPreset("latte", R.string.drink_latte, caffeineMg = 75.0, volumeMl = 350.0),
        DrinkPreset("espresso", R.string.drink_espresso, caffeineMg = 63.0, volumeMl = 30.0),
        DrinkPreset("cold-brew", R.string.drink_cold_brew, caffeineMg = 150.0, volumeMl = 350.0),
        DrinkPreset("black-tea", R.string.drink_black_tea, caffeineMg = 47.0, volumeMl = 240.0),
        DrinkPreset("green-tea", R.string.drink_green_tea, caffeineMg = 30.0, volumeMl = 240.0),
        DrinkPreset("cola", R.string.drink_cola, caffeineMg = 34.0, volumeMl = 355.0),
        DrinkPreset("energy-drink", R.string.drink_energy, caffeineMg = 80.0, volumeMl = 250.0),
    )

    private fun option(
        family: String,
        nameRes: Int,
        size: String,
        caffeineMg: Double,
        volumeMl: Double,
    ) = QuickDrinkOption(
        size,
        DrinkPreset(
            id = "estimate-common-$family-${size.lowercase()}",
            nameRes = nameRes,
            caffeineMg = caffeineMg,
            volumeMl = volumeMl,
            size = size,
        )
    )

    val quickEstimateFamilies = listOf(
        QuickDrinkFamily("brewed-coffee", R.string.family_brewed, listOf(
            option("brewed-coffee", R.string.family_brewed, "S", 120.0, 200.0),
            option("brewed-coffee", R.string.family_brewed, "M", 180.0, 300.0),
            option("brewed-coffee", R.string.family_brewed, "L", 240.0, 400.0),
        )),
        QuickDrinkFamily("americano", R.string.family_americano, listOf(
            option("americano", R.string.family_americano, "S", 80.0, 200.0),
            option("americano", R.string.family_americano, "M", 120.0, 300.0),
            option("americano", R.string.family_americano, "L", 200.0, 400.0),
        )),
        QuickDrinkFamily("milk-coffee", R.string.family_milk_coffee, listOf(
            option("milk-coffee", R.string.family_milk_coffee, "S", 80.0, 200.0),
            option("milk-coffee", R.string.family_milk_coffee, "M", 120.0, 300.0),
            option("milk-coffee", R.string.family_milk_coffee, "L", 200.0, 400.0),
        )),
        QuickDrinkFamily("mocha", R.string.family_mocha, listOf(
            option("mocha", R.string.family_mocha, "S", 90.0, 200.0),
            option("mocha", R.string.family_mocha, "M", 130.0, 300.0),
            option("mocha", R.string.family_mocha, "L", 210.0, 400.0),
        )),
        QuickDrinkFamily("cola", R.string.family_cola, listOf(
            option("cola", R.string.family_cola, "S", 20.0, 200.0),
            option("cola", R.string.family_cola, "M", 30.0, 300.0),
            option("cola", R.string.family_cola, "L", 40.0, 400.0),
        )),
        QuickDrinkFamily("black-tea", R.string.family_black_tea, listOf(
            option("black-tea", R.string.family_black_tea, "S", 60.0, 200.0),
            option("black-tea", R.string.family_black_tea, "M", 90.0, 300.0),
            option("black-tea", R.string.family_black_tea, "L", 120.0, 400.0),
        )),
        QuickDrinkFamily("green-oolong-tea", R.string.family_green_oolong, listOf(
            option("green-oolong-tea", R.string.family_green_oolong, "S", 40.0, 200.0),
            option("green-oolong-tea", R.string.family_green_oolong, "M", 60.0, 300.0),
            option("green-oolong-tea", R.string.family_green_oolong, "L", 80.0, 400.0),
        )),
        QuickDrinkFamily("milk-tea", R.string.family_milk_tea, listOf(
            option("milk-tea", R.string.family_milk_tea, "S", 50.0, 200.0),
            option("milk-tea", R.string.family_milk_tea, "M", 75.0, 300.0),
            option("milk-tea", R.string.family_milk_tea, "L", 100.0, 400.0),
        )),
        QuickDrinkFamily("matcha-latte", R.string.family_matcha_latte, listOf(
            option("matcha-latte", R.string.family_matcha_latte, "S", 40.0, 200.0),
            option("matcha-latte", R.string.family_matcha_latte, "M", 60.0, 300.0),
            option("matcha-latte", R.string.family_matcha_latte, "L", 80.0, 400.0),
        )),
    )

    val commonPackagedDrinkPresets = listOf(
        DrinkPreset("estimate-generic-cola-can-bottle-350", R.string.packaged_cola_350, caffeineMg = 35.0, volumeMl = 350.0),
        DrinkPreset("estimate-generic-cola-can-bottle-500", R.string.packaged_cola_500, caffeineMg = 50.0, volumeMl = 500.0),
    )

    val japanPackagedDrinkPresets = listOf(
        DrinkPreset("official-monster-energy-jp-355", customName = "モンスターエナジー 355 ml", caffeineMg = 142.0, volumeMl = 355.0),
        DrinkPreset("official-monster-energy-jp-500", customName = "モンスターエナジー 500 ml", caffeineMg = 200.0, volumeMl = 500.0),
        DrinkPreset("official-red-bull-jp-250", customName = "レッドブル 250 ml", caffeineMg = 80.0, volumeMl = 250.0),
        DrinkPreset("official-craft-boss-black-jp-500", customName = "クラフトボス ブラック 500 ml", caffeineMg = 200.0, volumeMl = 500.0),
        DrinkPreset("official-craft-boss-latte-jp-500", customName = "クラフトボス ラテ 500 ml", caffeineMg = 150.0, volumeMl = 500.0),
        DrinkPreset("official-craft-boss-mocha-jp-500", customName = "クラフトボス カフェモカ 500 ml", caffeineMg = 200.0, volumeMl = 500.0),
        DrinkPreset("official-kirin-gogo-straight-tea-jp-500", customName = "午後の紅茶 ストレートティー 500 ml", caffeineMg = 50.0, volumeMl = 500.0),
        DrinkPreset("official-itoen-oi-ocha-green-tea-jp-460", customName = "伊藤園 お〜いお茶 緑茶 460 ml", caffeineMg = 60.0, volumeMl = 460.0),
        DrinkPreset("official-suntory-oolong-tea-otpp-jp-600", customName = "サントリー烏龍茶 OTPP 600 ml", caffeineMg = 60.0, volumeMl = 600.0),
    )

    // Same exact mainland SKUs and doses as iOS Build 13. The eight tea entries
    // are rounded September 2023 measured-sample estimates (density ~1 kg/L),
    // not current manufacturer guarantees or values for other sizes/flavors.
    // Evidence: outputs/research/2026-09-05-china-drinks.md.
    val chinaPackagedDrinkPresets = listOf(
        DrinkPreset("estimate-nescafe-cn-instant-coffee-150", customName = "雀巢速溶咖啡 150 ml", caffeineMg = 55.0, volumeMl = 150.0),
        DrinkPreset("official-red-bull-cn-250", customName = "红牛 维生素功能饮料 250 ml", caffeineMg = 50.0, volumeMl = 250.0),
        DrinkPreset("estimate-cn-tea-oriental-leaf-jasmine-500", customName = "东方树叶 茉莉花茶 500 ml", caffeineMg = 45.0, volumeMl = 500.0),
        DrinkPreset("estimate-cn-tea-suntory-oolong-500", customName = "三得利 乌龙茶（无糖）500 ml", caffeineMg = 69.0, volumeMl = 500.0),
        DrinkPreset("estimate-cn-tea-itoen-green-500", customName = "伊藤园 原味绿茶 500 ml", caffeineMg = 59.0, volumeMl = 500.0),
        DrinkPreset("estimate-cn-tea-master-kong-jasmine-500", customName = "康师傅 纯萃零糖茉莉花茶 500 ml", caffeineMg = 21.0, volumeMl = 500.0),
        DrinkPreset("estimate-cn-tea-vita-jasmine-500", customName = "维他 无糖茉莉花茶 500 ml", caffeineMg = 67.0, volumeMl = 500.0),
        DrinkPreset("estimate-cn-tea-cestbon-green-430", customName = "怡宝 佐味茶事绿茶 430 ml", caffeineMg = 70.0, volumeMl = 430.0),
        DrinkPreset("estimate-cn-tea-chun-cha-she-jasmine-480", customName = "淳茶舍 茉莉花茶 480 ml", caffeineMg = 43.0, volumeMl = 480.0),
        DrinkPreset("estimate-cn-tea-rangcha-green-500", customName = "让茶 高山绿茶（无糖）500 ml", caffeineMg = 59.0, volumeMl = 500.0),
        DrinkPreset("official-libaojian-cn-original-100", customName = "力保健 保健饮料 100 ml", caffeineMg = 20.0, volumeMl = 100.0),
        DrinkPreset("official-libaojian-cn-original-150", customName = "力保健 保健饮料 150 ml", caffeineMg = 30.0, volumeMl = 150.0),
    )

    val unitedStatesPackagedDrinkPresets = listOf(
        DrinkPreset("official-coca-cola-us-original-12oz", customName = "Coca-Cola Original 12 fl oz", caffeineMg = 34.0, volumeMl = 355.0),
        DrinkPreset("official-diet-coke-us-12oz", customName = "Diet Coke 12 fl oz", caffeineMg = 46.0, volumeMl = 355.0),
        DrinkPreset("official-monster-energy-us-16oz", customName = "Monster Energy Original 16 fl oz", caffeineMg = 160.0, volumeMl = 473.0),
        DrinkPreset("official-red-bull-us-8-4oz", customName = "Red Bull 8.4 fl oz", caffeineMg = 80.0, volumeMl = 250.0),
        DrinkPreset("official-red-bull-us-12oz", customName = "Red Bull 12 fl oz", caffeineMg = 114.0, volumeMl = 355.0),
        DrinkPreset("official-celsius-us-12oz", customName = "CELSIUS 12 fl oz", caffeineMg = 200.0, volumeMl = 355.0),
    )

    /** Old Eastroc values remain decodable but are not offered as current official data. */
    val legacyChinaPackagedDrinkPresets = listOf(
        DrinkPreset("official-eastroc-cn-energy-250", customName = "东鹏特饮 250 ml", caffeineMg = 50.0, volumeMl = 250.0),
        DrinkPreset("official-eastroc-cn-energy-500", customName = "东鹏特饮 500 ml", caffeineMg = 100.0, volumeMl = 500.0),
    )

    val packagedDrinkPresets = commonPackagedDrinkPresets +
        japanPackagedDrinkPresets +
        chinaPackagedDrinkPresets +
        unitedStatesPackagedDrinkPresets +
        legacyChinaPackagedDrinkPresets

    val japanOnlyDrinkIds: Set<String> by lazy {
        (japanPackagedDrinkPresets + legacyBrandPresets.filterNot {
            it.id.startsWith("estimate-generic-cola-")
        }).mapTo(mutableSetOf()) { it.id }
    }
    val chinaOnlyDrinkIds: Set<String> =
        (chinaPackagedDrinkPresets + legacyChinaPackagedDrinkPresets).mapTo(mutableSetOf()) { it.id }
    val unitedStatesOnlyDrinkIds: Set<String> =
        unitedStatesPackagedDrinkPresets.mapTo(mutableSetOf()) { it.id }

    fun packagedDrinksFor(market: DrinkMarket): List<DrinkPreset> =
        commonPackagedDrinkPresets + countryPackagedDrinksFor(market)

    fun countryPackagedDrinksFor(market: DrinkMarket): List<DrinkPreset> = when (market) {
        DrinkMarket.INTERNATIONAL -> emptyList()
        DrinkMarket.CHINA -> chinaPackagedDrinkPresets
        DrinkMarket.JAPAN -> japanPackagedDrinkPresets
        DrinkMarket.UNITED_STATES -> unitedStatesPackagedDrinkPresets
    }

    fun isVisibleInPicker(drink: DrinkPreset, market: DrinkMarket): Boolean = when {
        drink.id in japanOnlyDrinkIds -> market == DrinkMarket.JAPAN
        drink.id in chinaOnlyDrinkIds -> market == DrinkMarket.CHINA
        drink.id in unitedStatesOnlyDrinkIds -> market == DrinkMarket.UNITED_STATES
        else -> true
    }

    // Kept for records created by the earlier brand catalog, matching iOS history compatibility.
    private val legacyBrandPresets = listOf(
        DrinkPreset("estimate-mcdonalds-jp-hot-coffee-s", R.string.legacy_mcd_hot_s, caffeineMg = 105.0, volumeMl = 175.0),
        DrinkPreset("estimate-mcdonalds-jp-hot-coffee-m", R.string.legacy_mcd_hot_m, caffeineMg = 180.0, volumeMl = 300.0),
        DrinkPreset("estimate-mcdonalds-jp-iced-coffee-s", R.string.legacy_mcd_iced_s, caffeineMg = 90.0, volumeMl = 150.0),
        DrinkPreset("estimate-mcdonalds-jp-iced-coffee-m", R.string.legacy_mcd_iced_m, caffeineMg = 135.0, volumeMl = 225.0),
        DrinkPreset("estimate-mcdonalds-jp-iced-coffee-l", R.string.legacy_mcd_iced_l, caffeineMg = 180.0, volumeMl = 300.0),
        DrinkPreset("estimate-mcdonalds-jp-cola-s", R.string.legacy_mcd_cola_s, caffeineMg = 20.0, volumeMl = 210.0),
        DrinkPreset("estimate-mcdonalds-jp-cola-m", R.string.legacy_mcd_cola_m, caffeineMg = 30.0, volumeMl = 310.0),
        DrinkPreset("estimate-mcdonalds-jp-cola-l", R.string.legacy_mcd_cola_l, caffeineMg = 40.0, volumeMl = 420.0),
        DrinkPreset("official-starbucks-jp-brewed-hot-short", R.string.legacy_starbucks_hot_short, caffeineMg = 189.0, volumeMl = 240.0),
        DrinkPreset("official-starbucks-jp-brewed-hot-tall", R.string.legacy_starbucks_hot_tall, caffeineMg = 276.0, volumeMl = 350.0),
        DrinkPreset("official-starbucks-jp-brewed-hot-grande", R.string.legacy_starbucks_hot_grande, caffeineMg = 362.0, volumeMl = 470.0),
        DrinkPreset("official-starbucks-jp-brewed-hot-venti", R.string.legacy_starbucks_hot_venti, caffeineMg = 464.0, volumeMl = 590.0),
        DrinkPreset("official-starbucks-jp-brewed-iced-short", R.string.legacy_starbucks_iced_short, caffeineMg = 133.0, volumeMl = 240.0),
        DrinkPreset("official-starbucks-jp-brewed-iced-tall", R.string.legacy_starbucks_iced_tall, caffeineMg = 158.0, volumeMl = 350.0),
        DrinkPreset("official-starbucks-jp-brewed-iced-grande", R.string.legacy_starbucks_iced_grande, caffeineMg = 216.0, volumeMl = 470.0),
        DrinkPreset("official-starbucks-jp-brewed-iced-venti", R.string.legacy_starbucks_iced_venti, caffeineMg = 239.0, volumeMl = 590.0),
        DrinkPreset("estimate-kfc-jp-pepsi-s", R.string.legacy_kfc_s, caffeineMg = 10.0, volumeMl = 100.0),
        DrinkPreset("estimate-kfc-jp-pepsi-m", R.string.legacy_kfc_m, caffeineMg = 13.0, volumeMl = 132.0),
        DrinkPreset("estimate-kfc-jp-pepsi-l", R.string.legacy_kfc_l, caffeineMg = 19.0, volumeMl = 189.0),
        DrinkPreset("estimate-generic-cola-can-250", R.string.legacy_cola_250, caffeineMg = 25.0, volumeMl = 250.0),
        DrinkPreset("estimate-generic-cola-bottle-700", R.string.legacy_cola_700, caffeineMg = 70.0, volumeMl = 700.0),
    )

    val allPresets: List<DrinkPreset> = (
        presets + quickEstimateFamilies.flatMap { family -> family.options.map { it.drink } } +
            packagedDrinkPresets + legacyBrandPresets
    ).distinctBy { it.id }

    fun find(id: String): DrinkPreset? = allPresets.firstOrNull { it.id == id }
}
