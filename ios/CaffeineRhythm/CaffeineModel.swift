import Foundation

struct DrinkPreset: Codable, Hashable, Identifiable {
    let id: String
    let name: String
    let caffeineMg: Double
    let volumeMl: Double?

    var localizedName: String {
        if Self.marketLocalNameIDs.contains(id) {
            return name
        }
        let localized = L10n.text(name)
        guard ProductMarket.current == .china else { return localized }
        for (suffix, label) in [(" S", "小杯"), (" M", "中杯"), (" L", "大杯")]
        where localized.hasSuffix(suffix) {
            return String(localized.dropLast(suffix.count)) + "（\(label)）"
        }
        return localized
    }

    var pickerName: String {
        let brandPrefixes = ["麦当劳 ", "星巴克 ", "肯德基 ", "通用可乐 "]
        for prefix in brandPrefixes where name.hasPrefix(prefix) {
            return L10n.text(String(name.dropFirst(prefix.count)))
        }
        return localizedName
    }

    var usesEstimatedCaffeine: Bool {
        id.hasPrefix("estimate-") || id.hasPrefix("official-eastroc-cn-")
    }

    var caffeineDisplay: String {
        let amount = String(Int(caffeineMg.rounded()))
        return usesEstimatedCaffeine
            ? L10n.format("drink.estimatedMg", amount)
            : L10n.format("drink.mg", amount)
    }

    static let presets: [DrinkPreset] = [
        .init(id: "brewed-coffee", name: "手冲 / 美式", caffeineMg: 95, volumeMl: 240),
        .init(id: "latte", name: "拿铁", caffeineMg: 75, volumeMl: 350),
        .init(id: "espresso", name: "单份浓缩", caffeineMg: 63, volumeMl: 30),
        .init(id: "cold-brew", name: "冷萃", caffeineMg: 150, volumeMl: 350),
        .init(id: "black-tea", name: "红茶", caffeineMg: 47, volumeMl: 240),
        .init(id: "green-tea", name: "绿茶", caffeineMg: 30, volumeMl: 240),
        .init(id: "cola", name: "可乐", caffeineMg: 34, volumeMl: 355),
        .init(id: "energy-drink", name: "能量饮料", caffeineMg: 80, volumeMl: 250),
    ]

    /// McDonald's Japan does not publish caffeine milligrams for these menu items.
    /// These intentionally rounded defaults are cup-size estimates based on the
    /// restaurant's published nutrition data and Japanese reference concentrations.
    static let mcdonaldsJapanPresets: [DrinkPreset] = [
        .init(
            id: "estimate-mcdonalds-jp-hot-coffee-s",
            name: "麦当劳 热咖啡 S",
            caffeineMg: 105,
            volumeMl: 175
        ),
        .init(
            id: "estimate-mcdonalds-jp-hot-coffee-m",
            name: "麦当劳 热咖啡 M",
            caffeineMg: 180,
            volumeMl: 300
        ),
        .init(
            id: "estimate-mcdonalds-jp-iced-coffee-s",
            name: "麦当劳 冰咖啡 S",
            caffeineMg: 90,
            volumeMl: 150
        ),
        .init(
            id: "estimate-mcdonalds-jp-iced-coffee-m",
            name: "麦当劳 冰咖啡 M",
            caffeineMg: 135,
            volumeMl: 225
        ),
        .init(
            id: "estimate-mcdonalds-jp-iced-coffee-l",
            name: "麦当劳 冰咖啡 L",
            caffeineMg: 180,
            volumeMl: 300
        ),
        .init(
            id: "estimate-mcdonalds-jp-cola-s",
            name: "麦当劳 可口可乐 S",
            caffeineMg: 20,
            volumeMl: 210
        ),
        .init(
            id: "estimate-mcdonalds-jp-cola-m",
            name: "麦当劳 可口可乐 M",
            caffeineMg: 30,
            volumeMl: 310
        ),
        .init(
            id: "estimate-mcdonalds-jp-cola-l",
            name: "麦当劳 可口可乐 L",
            caffeineMg: 40,
            volumeMl: 420
        ),
    ]

    /// Starbucks Japan publishes caffeine milligrams for each brewed-coffee
    /// temperature and cup size. Values are the rounded official defaults
    /// checked on 2026-08-14; preparation and the coffee served can still vary.
    static let starbucksJapanPresets: [DrinkPreset] = [
        .init(
            id: "official-starbucks-jp-brewed-hot-short",
            name: "星巴克 热滴滤 Short",
            caffeineMg: 189,
            volumeMl: 240
        ),
        .init(
            id: "official-starbucks-jp-brewed-hot-tall",
            name: "星巴克 热滴滤 Tall",
            caffeineMg: 276,
            volumeMl: 350
        ),
        .init(
            id: "official-starbucks-jp-brewed-hot-grande",
            name: "星巴克 热滴滤 Grande",
            caffeineMg: 362,
            volumeMl: 470
        ),
        .init(
            id: "official-starbucks-jp-brewed-hot-venti",
            name: "星巴克 热滴滤 Venti",
            caffeineMg: 464,
            volumeMl: 590
        ),
        .init(
            id: "official-starbucks-jp-brewed-iced-short",
            name: "星巴克 冰滴滤 Short",
            caffeineMg: 133,
            volumeMl: 240
        ),
        .init(
            id: "official-starbucks-jp-brewed-iced-tall",
            name: "星巴克 冰滴滤 Tall",
            caffeineMg: 158,
            volumeMl: 350
        ),
        .init(
            id: "official-starbucks-jp-brewed-iced-grande",
            name: "星巴克 冰滴滤 Grande",
            caffeineMg: 216,
            volumeMl: 470
        ),
        .init(
            id: "official-starbucks-jp-brewed-iced-venti",
            name: "星巴克 冰滴滤 Venti",
            caffeineMg: 239,
            volumeMl: 590
        ),
    ]

    /// KFC Japan publishes standard serving weights for fountain Pepsi, while
    /// Suntory publishes 10 mg caffeine per 100 ml for Pepsi Cola. These values
    /// combine both official references and remain estimates because ice,
    /// dispenser calibration and the grams-to-millilitres conversion can vary.
    static let kfcJapanPresets: [DrinkPreset] = [
        .init(
            id: "estimate-kfc-jp-pepsi-s",
            name: "肯德基 百事可乐 S",
            caffeineMg: 10,
            volumeMl: 100
        ),
        .init(
            id: "estimate-kfc-jp-pepsi-m",
            name: "肯德基 百事可乐 M",
            caffeineMg: 13,
            volumeMl: 132
        ),
        .init(
            id: "estimate-kfc-jp-pepsi-l",
            name: "肯德基 百事可乐 L",
            caffeineMg: 19,
            volumeMl: 189
        ),
    ]

    /// A quick fallback for regular cola packaging that lists caffeine as an
    /// ingredient but does not state milligrams. The 10 mg / 100 ml reference
    /// is deliberately generic; an exact package value should take precedence.
    static let packagedColaPresets: [DrinkPreset] = [
        .init(
            id: "estimate-generic-cola-can-250",
            name: "通用可乐 罐装 250 ml",
            caffeineMg: 25,
            volumeMl: 250
        ),
        .init(
            id: "estimate-generic-cola-can-bottle-350",
            name: "通用可乐 罐 / 瓶 350 ml",
            caffeineMg: 35,
            volumeMl: 350
        ),
        .init(
            id: "estimate-generic-cola-can-bottle-500",
            name: "通用可乐 罐 / 瓶 500 ml",
            caffeineMg: 50,
            volumeMl: 500
        ),
        .init(
            id: "estimate-generic-cola-bottle-700",
            name: "通用可乐 瓶装 700 ml",
            caffeineMg: 70,
            volumeMl: 700
        ),
    ]

    /// Fast, brand-neutral estimates built from the drink's caffeine-bearing
    /// base instead of a restaurant logo. S/M/L are an app convention rather
    /// than universal store sizes: volume-based drinks use roughly
    /// 200/300/400 ml; espresso drinks use the midpoint of roughly
    /// 1 / 1–2 / 2–3 shots.
    static let quickEstimateFamilies: [QuickDrinkFamily] = [
        .init(
            id: "brewed-coffee",
            title: "普通咖啡",
            subtitle: "滴滤 / 手冲",
            options: [
                .init(size: "S", drink: .init(
                    id: "estimate-common-brewed-coffee-s",
                    name: "普通咖啡 S",
                    caffeineMg: 120,
                    volumeMl: 200
                )),
                .init(size: "M", drink: .init(
                    id: "estimate-common-brewed-coffee-m",
                    name: "普通咖啡 M",
                    caffeineMg: 180,
                    volumeMl: 300
                )),
                .init(size: "L", drink: .init(
                    id: "estimate-common-brewed-coffee-l",
                    name: "普通咖啡 L",
                    caffeineMg: 240,
                    volumeMl: 400
                )),
            ]
        ),
        .init(
            id: "americano",
            title: "美式",
            subtitle: "浓缩加水",
            options: [
                .init(size: "S", drink: .init(
                    id: "estimate-common-americano-s",
                    name: "美式 S",
                    caffeineMg: 80,
                    volumeMl: 200
                )),
                .init(size: "M", drink: .init(
                    id: "estimate-common-americano-m",
                    name: "美式 M",
                    caffeineMg: 120,
                    volumeMl: 300
                )),
                .init(size: "L", drink: .init(
                    id: "estimate-common-americano-l",
                    name: "美式 L",
                    caffeineMg: 200,
                    volumeMl: 400
                )),
            ]
        ),
        .init(
            id: "milk-coffee",
            title: "拿铁 / 卡布奇诺",
            subtitle: "浓缩加奶",
            options: [
                .init(size: "S", drink: .init(
                    id: "estimate-common-milk-coffee-s",
                    name: "拿铁 / 卡布奇诺 S",
                    caffeineMg: 80,
                    volumeMl: 200
                )),
                .init(size: "M", drink: .init(
                    id: "estimate-common-milk-coffee-m",
                    name: "拿铁 / 卡布奇诺 M",
                    caffeineMg: 120,
                    volumeMl: 300
                )),
                .init(size: "L", drink: .init(
                    id: "estimate-common-milk-coffee-l",
                    name: "拿铁 / 卡布奇诺 L",
                    caffeineMg: 200,
                    volumeMl: 400
                )),
            ]
        ),
        .init(
            id: "mocha",
            title: "摩卡",
            subtitle: "浓缩加可可",
            options: [
                .init(size: "S", drink: .init(
                    id: "estimate-common-mocha-s",
                    name: "摩卡 S",
                    caffeineMg: 90,
                    volumeMl: 200
                )),
                .init(size: "M", drink: .init(
                    id: "estimate-common-mocha-m",
                    name: "摩卡 M",
                    caffeineMg: 130,
                    volumeMl: 300
                )),
                .init(size: "L", drink: .init(
                    id: "estimate-common-mocha-l",
                    name: "摩卡 L",
                    caffeineMg: 210,
                    volumeMl: 400
                )),
            ]
        ),
        .init(
            id: "cola",
            title: "可乐",
            subtitle: "普通 / 零糖",
            options: [
                .init(size: "S", drink: .init(
                    id: "estimate-common-cola-s",
                    name: "可乐 S",
                    caffeineMg: 20,
                    volumeMl: 200
                )),
                .init(size: "M", drink: .init(
                    id: "estimate-common-cola-m",
                    name: "可乐 M",
                    caffeineMg: 30,
                    volumeMl: 300
                )),
                .init(size: "L", drink: .init(
                    id: "estimate-common-cola-l",
                    name: "可乐 L",
                    caffeineMg: 40,
                    volumeMl: 400
                )),
            ]
        ),
        .init(
            id: "black-tea",
            title: "红茶 / 伯爵茶",
            subtitle: "茶叶冲泡",
            options: [
                .init(size: "S", drink: .init(
                    id: "estimate-common-black-tea-s",
                    name: "红茶 / 伯爵茶 S",
                    caffeineMg: 60,
                    volumeMl: 200
                )),
                .init(size: "M", drink: .init(
                    id: "estimate-common-black-tea-m",
                    name: "红茶 / 伯爵茶 M",
                    caffeineMg: 90,
                    volumeMl: 300
                )),
                .init(size: "L", drink: .init(
                    id: "estimate-common-black-tea-l",
                    name: "红茶 / 伯爵茶 L",
                    caffeineMg: 120,
                    volumeMl: 400
                )),
            ]
        ),
        .init(
            id: "green-oolong-tea",
            title: "绿茶 / 乌龙茶",
            subtitle: "茶叶冲泡",
            options: [
                .init(size: "S", drink: .init(
                    id: "estimate-common-green-oolong-tea-s",
                    name: "绿茶 / 乌龙茶 S",
                    caffeineMg: 40,
                    volumeMl: 200
                )),
                .init(size: "M", drink: .init(
                    id: "estimate-common-green-oolong-tea-m",
                    name: "绿茶 / 乌龙茶 M",
                    caffeineMg: 60,
                    volumeMl: 300
                )),
                .init(size: "L", drink: .init(
                    id: "estimate-common-green-oolong-tea-l",
                    name: "绿茶 / 乌龙茶 L",
                    caffeineMg: 80,
                    volumeMl: 400
                )),
            ]
        ),
        .init(
            id: "milk-tea",
            title: "奶茶",
            subtitle: "红茶加奶",
            options: [
                .init(size: "S", drink: .init(
                    id: "estimate-common-milk-tea-s",
                    name: "奶茶 S",
                    caffeineMg: 50,
                    volumeMl: 200
                )),
                .init(size: "M", drink: .init(
                    id: "estimate-common-milk-tea-m",
                    name: "奶茶 M",
                    caffeineMg: 75,
                    volumeMl: 300
                )),
                .init(size: "L", drink: .init(
                    id: "estimate-common-milk-tea-l",
                    name: "奶茶 L",
                    caffeineMg: 100,
                    volumeMl: 400
                )),
            ]
        ),
        .init(
            id: "matcha-latte",
            title: "抹茶拿铁",
            subtitle: "抹茶加奶",
            options: [
                .init(size: "S", drink: .init(
                    id: "estimate-common-matcha-latte-s",
                    name: "抹茶拿铁 S",
                    caffeineMg: 40,
                    volumeMl: 200
                )),
                .init(size: "M", drink: .init(
                    id: "estimate-common-matcha-latte-m",
                    name: "抹茶拿铁 M",
                    caffeineMg: 60,
                    volumeMl: 300
                )),
                .init(size: "L", drink: .init(
                    id: "estimate-common-matcha-latte-l",
                    name: "抹茶拿铁 L",
                    caffeineMg: 80,
                    volumeMl: 400
                )),
            ]
        ),
    ]

    /// Brand-neutral fallbacks that are safe to show in every market. A package
    /// label always takes precedence over these deliberately rounded estimates.
    static let commonPackagedDrinkPresets: [DrinkPreset] = [
        packagedColaPresets[1],
        packagedColaPresets[2],
    ]

    /// Japan-market products use manufacturer-published package references.
    static let japanPackagedDrinkPresets: [DrinkPreset] = [
        .init(
            id: "official-monster-energy-jp-355",
            name: "モンスターエナジー 355 ml",
            caffeineMg: 142,
            volumeMl: 355
        ),
        .init(
            id: "official-monster-energy-jp-500",
            name: "モンスターエナジー 500 ml",
            caffeineMg: 200,
            volumeMl: 500
        ),
        .init(
            id: "official-red-bull-jp-250",
            name: "レッドブル 250 ml",
            caffeineMg: 80,
            volumeMl: 250
        ),
        .init(
            id: "official-craft-boss-black-jp-500",
            name: "クラフトボス ブラック 500 ml",
            caffeineMg: 200,
            volumeMl: 500
        ),
        .init(
            id: "official-craft-boss-latte-jp-500",
            name: "クラフトボス ラテ 500 ml",
            caffeineMg: 150,
            volumeMl: 500
        ),
        .init(
            id: "official-craft-boss-mocha-jp-500",
            name: "クラフトボス カフェモカ 500 ml",
            caffeineMg: 200,
            volumeMl: 500
        ),
        .init(
            id: "official-kirin-gogo-straight-tea-jp-500",
            name: "午後の紅茶 ストレートティー 500 ml",
            caffeineMg: 50,
            volumeMl: 500
        ),
        .init(
            id: "official-itoen-oi-ocha-green-tea-jp-460",
            name: "伊藤園 お〜いお茶 緑茶 460 ml",
            caffeineMg: 60,
            volumeMl: 460
        ),
        .init(
            id: "official-suntory-oolong-tea-otpp-jp-600",
            name: "サントリー烏龍茶 OTPP 600 ml",
            caffeineMg: 60,
            volumeMl: 600
        ),
    ]

    /// China-market set, checked on 2026-09-05. Nestlé China publishes
    /// 50–60 mg for a typical 150 ml instant coffee but not an exact value for
    /// every sachet, so the midpoint remains visibly estimated. China Red Bull
    /// publishes 50 mg per 250 ml can. Eastroc remains history-only because its
    /// public product page does not tie an exact caffeine value to each SKU.
    /// Tea entries are rounded 2023 China-market tested-sample estimates:
    /// reported mg/kg × bottle ml / 1000, assuming density near 1 kg/L.
    /// They are not manufacturer guarantees or values for other sizes/flavors.
    /// Source/SKU audit: outputs/research/2026-09-05-china-drinks.md.
    /// Shanghai Taisho directly publishes 20/30 mg for local 100/150 ml bottles.
    static let chinaPackagedDrinkPresets: [DrinkPreset] = [
        .init(
            id: "estimate-nescafe-cn-instant-coffee-150",
            name: "雀巢速溶咖啡 150 ml",
            caffeineMg: 55,
            volumeMl: 150
        ),
        .init(
            id: "official-red-bull-cn-250",
            name: "红牛 维生素功能饮料 250 ml",
            caffeineMg: 50,
            volumeMl: 250
        ),
        .init(
            id: "estimate-cn-tea-oriental-leaf-jasmine-500",
            name: "东方树叶 茉莉花茶 500 ml",
            caffeineMg: 45,
            volumeMl: 500
        ),
        .init(
            id: "estimate-cn-tea-suntory-oolong-500",
            name: "三得利 乌龙茶（无糖）500 ml",
            caffeineMg: 69,
            volumeMl: 500
        ),
        .init(
            id: "estimate-cn-tea-itoen-green-500",
            name: "伊藤园 原味绿茶 500 ml",
            caffeineMg: 59,
            volumeMl: 500
        ),
        .init(
            id: "estimate-cn-tea-master-kong-jasmine-500",
            name: "康师傅 纯萃零糖茉莉花茶 500 ml",
            caffeineMg: 21,
            volumeMl: 500
        ),
        .init(
            id: "estimate-cn-tea-vita-jasmine-500",
            name: "维他 无糖茉莉花茶 500 ml",
            caffeineMg: 67,
            volumeMl: 500
        ),
        .init(
            id: "estimate-cn-tea-cestbon-green-430",
            name: "怡宝 佐味茶事绿茶 430 ml",
            caffeineMg: 70,
            volumeMl: 430
        ),
        .init(
            id: "estimate-cn-tea-chun-cha-she-jasmine-480",
            name: "淳茶舍 茉莉花茶 480 ml",
            caffeineMg: 43,
            volumeMl: 480
        ),
        .init(
            id: "estimate-cn-tea-rangcha-green-500",
            name: "让茶 高山绿茶（无糖）500 ml",
            caffeineMg: 59,
            volumeMl: 500
        ),
        .init(
            id: "official-libaojian-cn-original-100",
            name: "力保健 保健饮料 100 ml",
            caffeineMg: 20,
            volumeMl: 100
        ),
        .init(
            id: "official-libaojian-cn-original-150",
            name: "力保健 保健饮料 150 ml",
            caffeineMg: 30,
            volumeMl: 150
        ),
    ]

    /// US package sizes and caffeine values come from the manufacturers' US
    /// product information. Names intentionally remain in local English.
    static let unitedStatesPackagedDrinkPresets: [DrinkPreset] = [
        .init(
            id: "official-coca-cola-us-original-12oz",
            name: "Coca-Cola Original 12 fl oz",
            caffeineMg: 34,
            volumeMl: 355
        ),
        .init(
            id: "official-diet-coke-us-12oz",
            name: "Diet Coke 12 fl oz",
            caffeineMg: 46,
            volumeMl: 355
        ),
        .init(
            id: "official-monster-energy-us-16oz",
            name: "Monster Energy Original 16 fl oz",
            caffeineMg: 160,
            volumeMl: 473
        ),
        .init(
            id: "official-red-bull-us-8-4oz",
            name: "Red Bull 8.4 fl oz",
            caffeineMg: 80,
            volumeMl: 250
        ),
        .init(
            id: "official-red-bull-us-12oz",
            name: "Red Bull 12 fl oz",
            caffeineMg: 114,
            volumeMl: 355
        ),
        .init(
            id: "official-celsius-us-12oz",
            name: "CELSIUS 12 fl oz",
            caffeineMg: 200,
            volumeMl: 355
        ),
    ]

    /// Previously selectable Eastroc values remain decodable for old records,
    /// but are treated as estimates and are not offered in the current picker.
    static let legacyChinaPackagedDrinkPresets: [DrinkPreset] = [
        .init(
            id: "official-eastroc-cn-energy-250",
            name: "东鹏特饮 250 ml",
            caffeineMg: 50,
            volumeMl: 250
        ),
        .init(
            id: "official-eastroc-cn-energy-500",
            name: "东鹏特饮 500 ml",
            caffeineMg: 100,
            volumeMl: 500
        ),
    ]

    /// Full research catalog remains available for decoding old records. The
    /// picker exposes the shared subset plus only the active app's market set.
    static let packagedDrinkPresets: [DrinkPreset] =
        commonPackagedDrinkPresets
            + japanPackagedDrinkPresets
            + chinaPackagedDrinkPresets
            + unitedStatesPackagedDrinkPresets
            + legacyChinaPackagedDrinkPresets

    static let japanOnlyDrinkIDs: Set<String> = Set(
        (
            mcdonaldsJapanPresets
                + starbucksJapanPresets
                + kfcJapanPresets
                + japanPackagedDrinkPresets
        ).map(\.id)
    )

    static let chinaOnlyDrinkIDs: Set<String> = Set(
        (chinaPackagedDrinkPresets + legacyChinaPackagedDrinkPresets).map(\.id)
    )

    static let unitedStatesOnlyDrinkIDs: Set<String> = Set(
        unitedStatesPackagedDrinkPresets.map(\.id)
    )

    static let marketLocalNameIDs: Set<String> = Set(
        (
            japanPackagedDrinkPresets
                + chinaPackagedDrinkPresets
                + unitedStatesPackagedDrinkPresets
                + legacyChinaPackagedDrinkPresets
        ).map(\.id)
    )

    static func packagedDrinks(for market: ProductMarket) -> [DrinkPreset] {
        switch market {
        case .international:
            commonPackagedDrinkPresets
        case .japan:
            commonPackagedDrinkPresets + japanPackagedDrinkPresets
        case .china:
            commonPackagedDrinkPresets + chinaPackagedDrinkPresets
        case .unitedStates:
            commonPackagedDrinkPresets + unitedStatesPackagedDrinkPresets
        }
    }

    static func countryPackagedDrinks(for market: ProductMarket) -> [DrinkPreset] {
        switch market {
        case .international: []
        case .japan: japanPackagedDrinkPresets
        case .china: chinaPackagedDrinkPresets
        case .unitedStates: unitedStatesPackagedDrinkPresets
        }
    }

    static func isVisibleInPicker(
        _ drink: DrinkPreset,
        market: ProductMarket
    ) -> Bool {
        if japanOnlyDrinkIDs.contains(drink.id) {
            return market == .japan
        }
        if chinaOnlyDrinkIDs.contains(drink.id) {
            return market == .china
        }
        if unitedStatesOnlyDrinkIDs.contains(drink.id) {
            return market == .unitedStates
        }
        return true
    }

    static let brandedGroups: [BrandedDrinkGroup] = [
        .init(
            id: "mcdonalds-japan",
            title: "麦当劳日本",
            summary: "8 个规格 · 目安",
            footer: "日本麦当劳未公布这些饮品的咖啡因毫克数。这里按杯型与公开参考估算；冰量和冲泡会改变实际含量，有明确标示时请以标示为准。",
            systemImage: "m.circle.fill",
            drinks: mcdonaldsJapanPresets
        ),
        .init(
            id: "starbucks-japan",
            title: "星巴克日本",
            summary: "8 个规格 · 官方值",
            footer: "咖啡因来自日本星巴克官方营养信息，杯容量来自官方杯型说明；数值会随咖啡豆与冲泡产生波动。数据核对于 2026-08-14。",
            systemImage: "cup.and.saucer.fill",
            drinks: starbucksJapanPresets
        ),
        .init(
            id: "kfc-japan",
            title: "肯德基日本",
            summary: "3 个规格 · 目安",
            footer: "百事可乐按肯德基官方标准份量与三得利每 100 ml 咖啡因值换算。冰量、出液量和门店设备会令实际值变化。",
            systemImage: "takeoutbag.and.cup.and.straw.fill",
            drinks: kfcJapanPresets
        ),
        .init(
            id: "packaged-cola",
            title: "可乐 · 罐装与瓶装",
            summary: "4 个常见容量 · 目安",
            footer: "仅用于包装只写“含咖啡因”却没有毫克数时。这里按普通可乐 10 mg / 100 ml 估算；品牌和零糖配方可能不同，包装有明确数值时请优先使用。",
            systemImage: "waterbottle.fill",
            drinks: packagedColaPresets
        ),
    ]

    static var allPresets: [DrinkPreset] {
        let candidates = presets
            + quickEstimateFamilies.flatMap { $0.options.map(\.drink) }
            + packagedDrinkPresets
            + brandedGroups.flatMap(\.drinks)

        var seenIDs = Set<String>()
        return candidates.filter { seenIDs.insert($0.id).inserted }
    }
}

enum TrendPeriod: Int, CaseIterable, Identifiable {
    case week = 7
    case month = 30

    var id: Int { rawValue }
    var dayCount: Int { rawValue }
}

enum IntakeTimeBand: Int, CaseIterable {
    case morning
    case lateMorning
    case afternoon
    case evening
    case night
}

struct DailyCaffeineTrend: Identifiable {
    let date: Date
    let totalMg: Double
    let bedtimeResidualMg: Double
    let recordCount: Int

    var id: Date { date }
}

struct CaffeineTrendSummary {
    let period: TrendPeriod
    let startDate: Date
    let endDate: Date
    let days: [DailyCaffeineTrend]
    let averageDailyMg: Double
    let averageBedtimeResidualMg: Double
    let mostCommonTimeBand: IntakeTimeBand?
    let daysAtOrAboveReference: Int
    let recordedDayCount: Int
}

enum CaffeineTrendEngine {
    static func summarize(
        records: [CaffeineIntake],
        profile: CaffeineProfile,
        period: TrendPeriod,
        endDate: Date = .now,
        calendar inputCalendar: Calendar = .current
    ) -> CaffeineTrendSummary {
        let calendar = inputCalendar
        let normalizedEnd = calendar.startOfDay(for: endDate)
        let startDate = calendar.date(
            byAdding: .day,
            value: -(period.dayCount - 1),
            to: normalizedEnd
        ) ?? normalizedEnd
        let nextDay = calendar.date(byAdding: .day, value: 1, to: normalizedEnd) ?? normalizedEnd
        let inRange = records.filter { $0.takenAt >= startDate && $0.takenAt < nextDay }
        let grouped = Dictionary(grouping: inRange) { calendar.startOfDay(for: $0.takenAt) }
        let dailyReference = CaffeineEngine.referenceLimits(for: profile).dailyMg

        let days = (0..<period.dayCount).map { offset in
            let date = calendar.date(byAdding: .day, value: offset, to: startDate) ?? startDate
            let dayRecords = grouped[date] ?? []
            var bedtimeComponents = calendar.dateComponents([.year, .month, .day], from: date)
            bedtimeComponents.hour = profile.bedtimeHour
            bedtimeComponents.minute = profile.bedtimeMinute
            bedtimeComponents.second = 0
            let bedtime = calendar.date(from: bedtimeComponents) ?? date
            return DailyCaffeineTrend(
                date: date,
                totalMg: CaffeineEngine.total(dayRecords),
                bedtimeResidualMg: CaffeineEngine.estimate(
                    dayRecords,
                    at: bedtime,
                    profile: profile
                ).typical,
                recordCount: dayRecords.count
            )
        }
        let recordedDays = days.filter { $0.recordCount > 0 }
        let bandCounts = Dictionary(grouping: inRange) { record in
            timeBand(for: record.takenAt, calendar: calendar)
        }.mapValues(\.count)
        let commonBand = bandCounts.sorted {
            if $0.value != $1.value { return $0.value > $1.value }
            return $0.key.rawValue < $1.key.rawValue
        }.first?.key

        return CaffeineTrendSummary(
            period: period,
            startDate: startDate,
            endDate: normalizedEnd,
            days: days,
            averageDailyMg: days.reduce(0) { $0 + $1.totalMg } / Double(period.dayCount),
            averageBedtimeResidualMg: recordedDays.isEmpty
                ? 0
                : recordedDays.reduce(0) { $0 + $1.bedtimeResidualMg } / Double(recordedDays.count),
            mostCommonTimeBand: commonBand,
            daysAtOrAboveReference: days.filter { $0.totalMg >= dailyReference }.count,
            recordedDayCount: recordedDays.count
        )
    }

    static func timeBand(for date: Date, calendar: Calendar = .current) -> IntakeTimeBand {
        switch calendar.component(.hour, from: date) {
        case 5..<9: .morning
        case 9..<12: .lateMorning
        case 12..<17: .afternoon
        case 17..<21: .evening
        default: .night
        }
    }
}

enum CaffeineExport {
    static func csv(records: [CaffeineIntake]) -> String {
        let formatter = ISO8601DateFormatter()
        let rows = records
            .sorted { $0.takenAt > $1.takenAt }
            .map { intake in
                [
                    formatter.string(from: intake.takenAt),
                    intake.displayName,
                    String(format: "%.2f", locale: Locale(identifier: "en_US_POSIX"), intake.caffeineMg),
                    intake.volumeMl.map {
                        String(format: "%.2f", locale: Locale(identifier: "en_US_POSIX"), $0)
                    } ?? "",
                ]
                .map(escape)
                .joined(separator: ",")
            }
        let body = rows.isEmpty ? "" : rows.joined(separator: "\n") + "\n"
        return "\u{FEFF}taken_at,name,caffeine_mg,volume_ml\n" + body
    }

    private static func escape(_ value: String) -> String {
        let escaped = value.replacingOccurrences(of: "\"", with: "\"\"")
        if value.contains(where: { $0 == "," || $0 == "\"" || $0 == "\n" || $0 == "\r" }) {
            return "\"\(escaped)\""
        }
        return escaped
    }
}

struct QuickDrinkOption: Identifiable {
    let size: String
    let drink: DrinkPreset

    var id: String { drink.id }
}

struct QuickDrinkFamily: Identifiable {
    let id: String
    let title: String
    let subtitle: String
    let options: [QuickDrinkOption]

    var localizedTitle: String { L10n.text(title) }
    var localizedSubtitle: String { L10n.text(subtitle) }
}

struct BrandedDrinkGroup: Identifiable {
    let id: String
    let title: String
    let summary: String
    let footer: String
    let systemImage: String
    let drinks: [DrinkPreset]

    var localizedTitle: String { L10n.text(title) }
    var localizedSummary: String { L10n.text(summary) }
    var localizedFooter: String { L10n.text(footer) }
}

struct CaffeineIntake: Codable, Hashable, Identifiable {
    let id: UUID
    let drinkID: String
    let name: String
    let caffeineMg: Double
    let volumeMl: Double?
    let takenAt: Date

    var displayName: String {
        DrinkPreset.allPresets.first(where: { $0.id == drinkID })?.localizedName ?? name
    }

    var usesEstimatedCaffeine: Bool {
        drinkID.hasPrefix("estimate-")
    }

    var caffeineDisplay: String {
        let amount = String(Int(caffeineMg.rounded()))
        return usesEstimatedCaffeine
            ? L10n.format("drink.estimatedMg", amount)
            : L10n.format("drink.mg", amount)
    }
}

enum SmokingLevel: String, Codable, CaseIterable, Identifiable {
    case none
    case oneToFive
    case sixToTen
    case elevenToTwenty
    case moreThanTwenty

    var id: String { rawValue }

    var title: String {
        switch self {
        case .none: L10n.text("不吸卷烟")
        case .oneToFive: L10n.text("每天 1–5 支")
        case .sixToTen: L10n.text("每天 6–10 支")
        case .elevenToTwenty: L10n.text("每天 11–20 支")
        case .moreThanTwenty: L10n.text("每天 20 支以上")
        }
    }

    var clearanceMultiplier: Double {
        switch self {
        case .none: 1
        case .oneToFive: 1.22
        case .sixToTen: 1.47
        case .elevenToTwenty: 1.66
        case .moreThanTwenty: 1.72
        }
    }
}

enum ReproductiveStatus: String, Codable, CaseIterable, Identifiable {
    case notApplicable
    case notPregnant
    case firstTrimester
    case secondTrimester
    case thirdTrimester
    case breastfeeding

    var id: String { rawValue }

    var title: String {
        switch self {
        case .notApplicable: L10n.text("不适用")
        case .notPregnant: L10n.text("未怀孕 / 未哺乳")
        case .firstTrimester: L10n.text("孕早期")
        case .secondTrimester: L10n.text("孕中期")
        case .thirdTrimester: L10n.text("孕晚期")
        case .breastfeeding: L10n.text("哺乳期")
        }
    }

    var clearanceMultiplier: Double {
        switch self {
        case .secondTrimester: 0.50
        case .thirdTrimester: 0.35
        default: 1
        }
    }

    var usesLowerDailyReference: Bool {
        switch self {
        case .firstTrimester, .secondTrimester, .thirdTrimester, .breastfeeding:
            true
        default:
            false
        }
    }
}

struct CaffeineProfile: Codable, Equatable {
    var ageYears: Int?
    var bedtimeHour: Int
    var bedtimeMinute: Int
    var wakeHour: Int
    var wakeMinute: Int
    var weightKg: Double?
    var smokingLevel: SmokingLevel
    var usesEstrogenMedication: Bool
    var reproductiveStatus: ReproductiveStatus
    var hasLiverCondition: Bool
    var usesKnownInteractingMedication: Bool

    init(
        ageYears: Int? = nil,
        bedtimeHour: Int = 23,
        bedtimeMinute: Int = 0,
        wakeHour: Int = 7,
        wakeMinute: Int = 0,
        weightKg: Double? = nil,
        smokingLevel: SmokingLevel = .none,
        usesEstrogenMedication: Bool = false,
        reproductiveStatus: ReproductiveStatus = .notApplicable,
        hasLiverCondition: Bool = false,
        usesKnownInteractingMedication: Bool = false
    ) {
        self.ageYears = ageYears
        self.bedtimeHour = bedtimeHour
        self.bedtimeMinute = bedtimeMinute
        self.wakeHour = wakeHour
        self.wakeMinute = wakeMinute
        self.weightKg = weightKg
        self.smokingLevel = smokingLevel
        self.usesEstrogenMedication = usesEstrogenMedication
        self.reproductiveStatus = reproductiveStatus
        self.hasLiverCondition = hasLiverCondition
        self.usesKnownInteractingMedication = usesKnownInteractingMedication
    }

    private enum CodingKeys: String, CodingKey {
        case ageYears
        case bedtimeHour
        case bedtimeMinute
        case wakeHour
        case wakeMinute
        case weightKg
        case smokingLevel
        case usesEstrogenMedication
        case reproductiveStatus
        case hasLiverCondition
        case usesKnownInteractingMedication
    }

    init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        ageYears = try values.decodeIfPresent(Int.self, forKey: .ageYears)
        bedtimeHour = try values.decodeIfPresent(Int.self, forKey: .bedtimeHour) ?? 23
        bedtimeMinute = try values.decodeIfPresent(Int.self, forKey: .bedtimeMinute) ?? 0
        wakeHour = try values.decodeIfPresent(Int.self, forKey: .wakeHour) ?? 7
        wakeMinute = try values.decodeIfPresent(Int.self, forKey: .wakeMinute) ?? 0
        weightKg = try values.decodeIfPresent(Double.self, forKey: .weightKg)
        smokingLevel = try values.decodeIfPresent(SmokingLevel.self, forKey: .smokingLevel) ?? .none
        usesEstrogenMedication = try values.decodeIfPresent(Bool.self, forKey: .usesEstrogenMedication) ?? false
        reproductiveStatus = try values.decodeIfPresent(ReproductiveStatus.self, forKey: .reproductiveStatus) ?? .notApplicable
        hasLiverCondition = try values.decodeIfPresent(Bool.self, forKey: .hasLiverCondition) ?? false
        usesKnownInteractingMedication = try values.decodeIfPresent(Bool.self, forKey: .usesKnownInteractingMedication) ?? false
    }

    var hasAdultBaseline: Bool {
        guard let ageYears, let weightKg else { return false }
        return (18...100).contains(ageYears) && (30...300).contains(weightKg)
    }

    var requiresProfessionalGuidance: Bool {
        hasLiverCondition || usesKnownInteractingMedication
    }
}

struct CaffeineEstimate: Equatable {
    let fast: Double
    let typical: Double
    let slow: Double
}

struct CaffeineCurvePoint: Identifiable, Equatable {
    let date: Date
    let estimate: CaffeineEstimate

    var id: Date { date }
}

struct CaffeineHalfLifeProfile: Equatable {
    let fast: Double
    let typical: Double
    let slow: Double
}

struct CaffeineReferenceLimits: Equatable {
    let singleDoseMg: Double
    let dailyMg: Double

    var earlyReminderMg: Double { dailyMg * 0.75 }
}

enum DailyStatus: Equatable {
    case below
    case approaching
    case reached
}

enum CaffeineEngine {
    static let fastHalfLife = 2.0
    static let typicalHalfLife = 4.0
    static let slowHalfLife = 8.0
    static let bedtimeReferenceMg = 50.0
    static let singleDoseReferenceMg = 200.0
    static let dailyEarlyReminderMg = 300.0
    static let dailyReferenceMg = 400.0

    static func remaining(
        doseMg: Double,
        elapsedHours: Double,
        halfLifeHours: Double
    ) -> Double {
        guard doseMg > 0 else { return 0 }
        guard elapsedHours > 0 else { return doseMg }
        return doseMg * pow(0.5, elapsedHours / halfLifeHours)
    }

    static func halfLives(for profile: CaffeineProfile?) -> CaffeineHalfLifeProfile {
        guard let profile else {
            return CaffeineHalfLifeProfile(
                fast: fastHalfLife,
                typical: typicalHalfLife,
                slow: slowHalfLife
            )
        }

        var clearanceMultiplier = profile.smokingLevel.clearanceMultiplier
        if profile.usesEstrogenMedication {
            clearanceMultiplier *= 0.72
        }
        clearanceMultiplier *= profile.reproductiveStatus.clearanceMultiplier

        let adjustment = 1 / clearanceMultiplier
        let typical = min(12, max(1.5, typicalHalfLife * adjustment))
        let slowCeiling = profile.requiresProfessionalGuidance ? 24.0 : 18.0
        return CaffeineHalfLifeProfile(
            fast: max(1.5, fastHalfLife * adjustment),
            typical: typical,
            slow: min(slowCeiling, slowHalfLife * adjustment)
        )
    }

    static func referenceLimits(for profile: CaffeineProfile?) -> CaffeineReferenceLimits {
        let weightAdjustedSingle = profile?.weightKg.map { 3 * $0 } ?? singleDoseReferenceMg
        let weightAdjustedDaily = profile?.weightKg.map { 5.7 * $0 } ?? dailyReferenceMg
        let populationDaily = profile?.reproductiveStatus.usesLowerDailyReference == true
            ? 200.0
            : dailyReferenceMg
        return CaffeineReferenceLimits(
            singleDoseMg: min(singleDoseReferenceMg, weightAdjustedSingle),
            dailyMg: min(populationDaily, weightAdjustedDaily)
        )
    }

    static func estimate(
        _ intakes: [CaffeineIntake],
        at date: Date,
        profile: CaffeineProfile? = nil
    ) -> CaffeineEstimate {
        let halfLives = halfLives(for: profile)

        func total(halfLife: Double) -> Double {
            intakes.reduce(0) { partial, intake in
                guard intake.takenAt <= date else { return partial }
                let hours = date.timeIntervalSince(intake.takenAt) / 3_600
                return partial + remaining(
                    doseMg: intake.caffeineMg,
                    elapsedHours: hours,
                    halfLifeHours: halfLife
                )
            }
        }

        return CaffeineEstimate(
            fast: total(halfLife: halfLives.fast),
            typical: total(halfLife: halfLives.typical),
            slow: total(halfLife: halfLives.slow)
        )
    }

    static func curve(
        _ intakes: [CaffeineIntake],
        from start: Date,
        through end: Date,
        profile: CaffeineProfile? = nil,
        intervalMinutes: Int = 30,
        including anchorDates: [Date] = [],
        calendar: Calendar = .current
    ) -> [CaffeineCurvePoint] {
        guard end >= start else { return [] }
        let interval = max(1, intervalMinutes)
        var sampleDates: Set<Date> = [start, end]
        var date = start

        while date < end {
            sampleDates.insert(date)
            guard
                let next = calendar.date(byAdding: .minute, value: interval, to: date),
                next > date
            else { break }
            date = next
        }

        for intake in intakes where intake.takenAt >= start && intake.takenAt <= end {
            sampleDates.insert(intake.takenAt)
            // Represent the instantaneous recorded-dose jump without spreading
            // the new cup backwards over the preceding 30-minute interval.
            let justBefore = intake.takenAt.addingTimeInterval(-0.001)
            if justBefore >= start { sampleDates.insert(justBefore) }
        }
        for anchor in anchorDates where anchor >= start && anchor <= end {
            sampleDates.insert(anchor)
        }
        return sampleDates.sorted().map { date in
            CaffeineCurvePoint(date: date, estimate: estimate(intakes, at: date, profile: profile))
        }
    }

    static func total(_ intakes: [CaffeineIntake]) -> Double {
        intakes.reduce(0) { $0 + $1.caffeineMg }
    }

    static func dailyStatus(totalMg: Double) -> DailyStatus {
        dailyStatus(totalMg: totalMg, referenceMg: dailyReferenceMg)
    }

    static func dailyStatus(totalMg: Double, referenceMg: Double) -> DailyStatus {
        if totalMg >= referenceMg { return .reached }
        if totalMg >= referenceMg * 0.75 { return .approaching }
        return .below
    }

    static func reachesSingleDoseReference(caffeineMg: Double) -> Bool {
        caffeineMg >= singleDoseReferenceMg
    }

    static func reachesSingleDoseReference(
        caffeineMg: Double,
        referenceMg: Double
    ) -> Bool {
        caffeineMg >= referenceMg
    }

    static func nextBedtime(
        profile: CaffeineProfile,
        from date: Date,
        calendar: Calendar = .current
    ) -> Date {
        var components = calendar.dateComponents([.year, .month, .day], from: date)
        components.hour = profile.bedtimeHour
        components.minute = profile.bedtimeMinute
        components.second = 0
        let today = calendar.date(from: components) ?? date
        if today > date { return today }
        return calendar.date(byAdding: .day, value: 1, to: today) ?? today
    }

    static func hoursToReference(
        doseMg: Double,
        halfLifeHours: Double,
        referenceMg: Double = bedtimeReferenceMg
    ) -> Double {
        guard doseMg > referenceMg else { return 0 }
        return halfLifeHours * log2(doseMg / referenceMg)
    }

    static func typicalCutoff(
        bedtime: Date,
        doseMg: Double,
        profile: CaffeineProfile? = nil
    ) -> Date {
        let halfLife = halfLives(for: profile).typical
        return bedtime.addingTimeInterval(
            -hoursToReference(
                doseMg: doseMg,
                halfLifeHours: halfLife
            ) * 3_600
        )
    }
}
