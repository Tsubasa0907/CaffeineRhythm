import Foundation

enum AppLanguage: String, CaseIterable, Codable {
    case simplifiedChinese = "zh-Hans"
    case japanese = "ja"
    case english = "en"

    var localizationBundle: Bundle {
        guard
            let path = Bundle.main.path(forResource: rawValue, ofType: "lproj"),
            let bundle = Bundle(path: path)
        else {
            return .main
        }
        return bundle
    }
}

enum ProductMarket: String, CaseIterable, Codable {
    case international
    case china
    case japan
    case unitedStates

    static var current: ProductMarket {
        LocalizationPreference.currentResolution.market
    }

    var localLanguage: AppLanguage? {
        switch self {
        case .international: nil
        case .china: .simplifiedChinese
        case .japan: .japanese
        case .unitedStates: .english
        }
    }

    func cupSizeLabel(_ internationalSize: String) -> String {
        guard self == .china else { return internationalSize }
        return switch internationalSize {
        case "S": "小"
        case "M": "中"
        case "L": "大"
        default: internationalSize
        }
    }
}

struct LocalizationResolution: Equatable {
    let language: AppLanguage
    let market: ProductMarket
    let locale: Locale
}

enum LocalizationPreference: String, CaseIterable, Codable, Identifiable {
    case system
    case china
    case japan
    case unitedStates
    case internationalEnglish

    static let defaultsKey = "caffeine-rhythm.ios.localization-preference"

    var id: String { rawValue }

    var titleKey: String {
        switch self {
        case .system: "跟随系统"
        case .china: "中文 · 中国大陆"
        case .japan: "日本語 · 日本"
        case .unitedStates: "English · United States"
        case .internationalEnglish: "English · International"
        }
    }

    static var saved: LocalizationPreference {
        let raw = UserDefaults.standard.string(forKey: defaultsKey)
        return LocalizationPreference(rawValue: raw ?? "") ?? .system
    }

    static var currentResolution: LocalizationResolution {
        saved.resolve(systemLocale: .autoupdatingCurrent)
    }

    func resolve(systemLocale: Locale) -> LocalizationResolution {
        switch self {
        case .china:
            return .init(
                language: .simplifiedChinese,
                market: .china,
                locale: Locale(identifier: "zh_Hans_CN")
            )
        case .japan:
            return .init(
                language: .japanese,
                market: .japan,
                locale: Locale(identifier: "ja_JP")
            )
        case .unitedStates:
            return .init(
                language: .english,
                market: .unitedStates,
                locale: Locale(identifier: "en_US")
            )
        case .internationalEnglish:
            return .init(
                language: .english,
                market: .international,
                locale: Locale(identifier: "en_001")
            )
        case .system:
            return Self.resolveSystemLocale(systemLocale)
        }
    }

    private static func resolveSystemLocale(_ locale: Locale) -> LocalizationResolution {
        let languageCode = locale.language.languageCode?.identifier.lowercased() ?? ""
        let regionCode = locale.region?.identifier.uppercased() ?? ""

        if languageCode == "zh" {
            return .init(
                language: .simplifiedChinese,
                market: regionCode == "CN" ? .china : .international,
                locale: Locale(identifier: "zh_Hans_\(regionCode.isEmpty ? "CN" : regionCode)")
            )
        }
        if languageCode == "ja" {
            return .init(
                language: .japanese,
                market: regionCode == "JP" || regionCode.isEmpty ? .japan : .international,
                locale: Locale(identifier: "ja_\(regionCode.isEmpty ? "JP" : regionCode)")
            )
        }
        if languageCode == "en" {
            return .init(
                language: .english,
                market: regionCode == "US" ? .unitedStates : .international,
                locale: Locale(identifier: regionCode.isEmpty ? "en_001" : "en_\(regionCode)")
            )
        }
        return .init(
            language: .english,
            market: .international,
            locale: Locale(identifier: "en_001")
        )
    }
}

enum L10n {
    static func text(_ key: String, bundle: Bundle = .main) -> String {
        let resolvedBundle = bundle === Bundle.main
            ? LocalizationPreference.currentResolution.language.localizationBundle
            : bundle
        return NSLocalizedString(
            key,
            tableName: "Localizable",
            bundle: resolvedBundle,
            value: key,
            comment: ""
        )
    }

    static func format(_ key: String, _ arguments: CVarArg...) -> String {
        String(
            format: text(key),
            locale: LocalizationPreference.currentResolution.locale,
            arguments: arguments
        )
    }

    static func shortTime(
        _ date: Date,
        market: ProductMarket = ProductMarket.current
    ) -> String {
        date.formatted(
            Date.FormatStyle(date: .omitted, time: .shortened)
                .locale(formatLocale(for: market))
        )
    }

    static func dayHeaderDate(
        _ date: Date,
        market: ProductMarket = ProductMarket.current
    ) -> String {
        date.formatted(
            Date.FormatStyle.dateTime
                .month(.wide)
                .day()
                .weekday(.abbreviated)
                .locale(formatLocale(for: market))
        )
    }

    static func historyDate(
        _ date: Date,
        market: ProductMarket = ProductMarket.current
    ) -> String {
        date.formatted(
            Date.FormatStyle.dateTime
                .year()
                .month()
                .day()
                .weekday(.abbreviated)
                .locale(formatLocale(for: market))
        )
    }

    static func chartTimeStyle(
        market: ProductMarket = ProductMarket.current
    ) -> Date.FormatStyle {
        Date.FormatStyle.dateTime
            .hour()
            .minute()
            .locale(formatLocale(for: market))
    }

    private static func formatLocale(for market: ProductMarket) -> Locale {
        switch market {
        case .china: Locale(identifier: "zh_Hans_CN")
        case .japan: Locale(identifier: "ja_JP")
        case .unitedStates: Locale(identifier: "en_US")
        case .international: LocalizationPreference.currentResolution.locale
        }
    }
}
