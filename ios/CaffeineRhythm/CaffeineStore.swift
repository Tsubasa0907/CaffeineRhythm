import Combine
import Foundation

@MainActor
final class CaffeineStore: ObservableObject {
    static let recordDeletionWindow: TimeInterval = 60 * 60

    struct DeletedRecord {
        let intake: CaffeineIntake
        let index: Int
    }

    @Published private(set) var records: [CaffeineIntake] = []
    /// One live snapshot for totals, remaining caffeine, curves and forecasts.
    /// Refresh on mutations, not only the minute tick: new intake timestamps
    /// must never be compared against a pre-recording display clock.
    @Published private(set) var calculationDate = Date()
    @Published private(set) var customDrinks: [DrinkPreset] = []
    @Published private(set) var profile = CaffeineProfile()
    @Published private(set) var theme = AppTheme.mistBlue
    @Published private(set) var localizationPreference = LocalizationPreference.system

    private let defaults: UserDefaults
    private let recordsKey = "caffeine-rhythm.ios.records"
    private let customDrinksKey = "caffeine-rhythm.ios.custom-drinks"
    private let profileKey = "caffeine-rhythm.ios.profile"
    private let themeKey = "caffeine-rhythm.ios.theme"
    private let localizationPreferenceKey = LocalizationPreference.defaultsKey

    init(defaults: UserDefaults = .standard) {
        #if DEBUG && targetEnvironment(simulator)
        let interactionQA = ProcessInfo.processInfo.arguments.contains("-qa-interactions")
        let interactionSuite = "caffeine-rhythm.ui-tests"
        if interactionQA, let isolatedDefaults = UserDefaults(suiteName: interactionSuite) {
            if ProcessInfo.processInfo.arguments.contains("-qa-interactions-reset") {
                isolatedDefaults.removePersistentDomain(forName: interactionSuite)
            }
            self.defaults = isolatedDefaults
        } else {
            self.defaults = defaults
        }
        #else
        self.defaults = defaults
        #endif
        load()
        #if DEBUG && targetEnvironment(simulator)
        if interactionQA, ProcessInfo.processInfo.arguments.contains("-qa-interactions-reset"),
           ProcessInfo.processInfo.arguments.contains("-qa-interactions-history") {
            let fixtureTime = Date.now
            records = [
                CaffeineIntake(
                    id: UUID(uuidString: "11111111-1111-4111-8111-111111111111")!,
                    drinkID: "qa-recent-a", name: "QA Recent A", caffeineMg: 75,
                    volumeMl: 200, takenAt: fixtureTime.addingTimeInterval(-600)
                ),
                CaffeineIntake(
                    id: UUID(uuidString: "22222222-2222-4222-8222-222222222222")!,
                    drinkID: "qa-recent-b", name: "QA Recent B", caffeineMg: 34,
                    volumeMl: 355, takenAt: fixtureTime.addingTimeInterval(-1200)
                ),
                CaffeineIntake(
                    id: UUID(uuidString: "33333333-3333-4333-8333-333333333333")!,
                    drinkID: "qa-locked", name: "QA Locked", caffeineMg: 47,
                    volumeMl: 240, takenAt: fixtureTime.addingTimeInterval(-7200)
                ),
            ]
            saveRecords()
        }
        #endif
    }

    var todayRecords: [CaffeineIntake] {
        records
            .filter { Calendar.current.isDate($0.takenAt, inSameDayAs: calculationDate) }
            .sorted { $0.takenAt > $1.takenAt }
    }

    func refreshCalculations(at date: Date = .now) {
        calculationDate = date
    }

    var allRecords: [CaffeineIntake] {
        records.sorted { $0.takenAt > $1.takenAt }
    }

    /// Returns the drinks the user records most often. Equal counts are ordered
    /// by the most recent use so the first row stays useful as habits change.
    func frequentDrinks(limit: Int = 5) -> [DrinkPreset] {
        guard limit > 0 else { return [] }

        var availableByID: [String: DrinkPreset] = [:]
        for drink in DrinkPreset.allPresets + customDrinks {
            availableByID[drink.id] = drink
        }

        var usageByID: [String: (count: Int, lastUsedAt: Date)] = [:]
        for record in records where availableByID[record.drinkID] != nil {
            let previous = usageByID[record.drinkID]
            usageByID[record.drinkID] = (
                count: (previous?.count ?? 0) + 1,
                lastUsedAt: max(previous?.lastUsedAt ?? .distantPast, record.takenAt)
            )
        }

        return usageByID
            .compactMap { id, usage -> (drink: DrinkPreset, count: Int, lastUsedAt: Date)? in
                guard let drink = availableByID[id] else { return nil }
                return (drink, usage.count, usage.lastUsedAt)
            }
            .sorted {
                if $0.count != $1.count { return $0.count > $1.count }
                if $0.lastUsedAt != $1.lastUsedAt { return $0.lastUsedAt > $1.lastUsedAt }
                return $0.drink.id < $1.drink.id
            }
            .prefix(limit)
            .map(\.drink)
    }

    func add(_ drink: DrinkPreset, at date: Date = .now) {
        records.append(
            CaffeineIntake(
                id: UUID(),
                drinkID: drink.id,
                name: drink.name,
                caffeineMg: drink.caffeineMg,
                volumeMl: drink.volumeMl,
                takenAt: date
            )
        )
        saveRecords()
    }

    @discardableResult
    func saveCustomDrink(name: String, caffeineMg: Double) -> DrinkPreset? {
        let normalizedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalizedName.isEmpty, caffeineMg > 0, caffeineMg <= 1_000 else {
            return nil
        }
        if let existing = customDrinks.first(where: {
            $0.name.localizedCaseInsensitiveCompare(normalizedName) == .orderedSame
                && abs($0.caffeineMg - caffeineMg) < 0.01
        }) {
            return existing
        }

        let drink = DrinkPreset(
            id: "custom-\(UUID().uuidString)",
            name: normalizedName,
            caffeineMg: caffeineMg,
            volumeMl: nil
        )
        customDrinks.insert(drink, at: 0)
        saveCustomDrinks()
        return drink
    }

    func deleteCustomDrink(_ drink: DrinkPreset) {
        customDrinks.removeAll { $0.id == drink.id }
        saveCustomDrinks()
    }

    @discardableResult
    func canDelete(_ intake: CaffeineIntake, at date: Date = .now) -> Bool {
        let elapsed = date.timeIntervalSince(intake.takenAt)
        return elapsed >= 0 && elapsed <= Self.recordDeletionWindow
    }

    @discardableResult
    func delete(_ intake: CaffeineIntake, at date: Date = .now) -> DeletedRecord? {
        guard canDelete(intake, at: date) else { return nil }
        guard let index = records.firstIndex(where: { $0.id == intake.id }) else {
            return nil
        }
        let deleted = DeletedRecord(intake: records[index], index: index)
        records.remove(at: index)
        saveRecords()
        return deleted
    }

    func restore(_ deleted: DeletedRecord) {
        records.insert(deleted.intake, at: min(deleted.index, records.count))
        saveRecords()
    }

    func updateProfile(_ nextProfile: CaffeineProfile) {
        profile = nextProfile
        refreshCalculations()
        if let data = try? JSONEncoder().encode(nextProfile) {
            defaults.set(data, forKey: profileKey)
        }
    }

    func updateTheme(_ nextTheme: AppTheme) {
        theme = nextTheme
        defaults.set(nextTheme.rawValue, forKey: themeKey)
    }

    var localization: LocalizationResolution {
        localizationPreference.resolve(systemLocale: .autoupdatingCurrent)
    }

    func updateLocalizationPreference(_ nextPreference: LocalizationPreference) {
        localizationPreference = nextPreference
        defaults.set(nextPreference.rawValue, forKey: localizationPreferenceKey)
    }

    func deleteAllLocalData() {
        records = []
        customDrinks = []
        profile = CaffeineProfile()
        theme = .mistBlue

        defaults.removeObject(forKey: recordsKey)
        defaults.removeObject(forKey: customDrinksKey)
        defaults.removeObject(forKey: profileKey)
        defaults.removeObject(forKey: themeKey)
        refreshCalculations()
    }

    private func load() {
        if
            let data = defaults.data(forKey: recordsKey),
            let decoded = try? JSONDecoder().decode([CaffeineIntake].self, from: data)
        {
            records = decoded
        }
        if
            let data = defaults.data(forKey: customDrinksKey),
            let decoded = try? JSONDecoder().decode([DrinkPreset].self, from: data)
        {
            customDrinks = decoded
        }
        if
            let data = defaults.data(forKey: profileKey),
            let decoded = try? JSONDecoder().decode(CaffeineProfile.self, from: data)
        {
            profile = decoded
        }
        if
            let rawTheme = defaults.string(forKey: themeKey),
            let decoded = AppTheme(rawValue: rawTheme)
        {
            theme = decoded
        }
        if
            let rawPreference = defaults.string(forKey: localizationPreferenceKey),
            let decoded = LocalizationPreference(rawValue: rawPreference)
        {
            localizationPreference = decoded
        }
    }

    private func saveRecords() {
        // Use wall-clock time, not the newest intake's timestamp: genuinely
        // future records must remain excluded by CaffeineEngine.estimate.
        refreshCalculations()
        if let data = try? JSONEncoder().encode(records) {
            defaults.set(data, forKey: recordsKey)
        }
    }

    private func saveCustomDrinks() {
        if let data = try? JSONEncoder().encode(customDrinks) {
            defaults.set(data, forKey: customDrinksKey)
        }
    }
}
