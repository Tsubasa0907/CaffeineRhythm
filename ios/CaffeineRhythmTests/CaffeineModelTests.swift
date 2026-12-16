import XCTest
@testable import CaffeineRhythm

final class CaffeineModelTests: XCTestCase {
    private func intake(_ caffeineMg: Double, at date: Date) -> CaffeineIntake {
        CaffeineIntake(
            id: UUID(),
            drinkID: "test",
            name: "Test",
            caffeineMg: caffeineMg,
            volumeMl: nil,
            takenAt: date
        )
    }

    func testPresetListDoesNotOfferFixedDoseDecaf() {
        XCTAssertFalse(DrinkPreset.presets.contains { $0.id == "decaf" })
        XCTAssertFalse(DrinkPreset.presets.contains { $0.name == "无因咖啡" })
    }

    func testMcDonaldsJapanCupSizeDefaultsRemainClearlyEstimated() {
        let presets = DrinkPreset.mcdonaldsJapanPresets

        XCTAssertEqual(presets.count, 8)
        XCTAssertTrue(presets.allSatisfy { $0.usesEstimatedCaffeine })
        XCTAssertEqual(
            presets.map(\.id),
            [
                "estimate-mcdonalds-jp-hot-coffee-s",
                "estimate-mcdonalds-jp-hot-coffee-m",
                "estimate-mcdonalds-jp-iced-coffee-s",
                "estimate-mcdonalds-jp-iced-coffee-m",
                "estimate-mcdonalds-jp-iced-coffee-l",
                "estimate-mcdonalds-jp-cola-s",
                "estimate-mcdonalds-jp-cola-m",
                "estimate-mcdonalds-jp-cola-l",
            ]
        )
        XCTAssertEqual(presets.map(\.caffeineMg), [105, 180, 90, 135, 180, 20, 30, 40])
        XCTAssertTrue(presets.allSatisfy { $0.caffeineDisplay.contains("mg") })
        XCTAssertEqual(presets.last?.pickerName, L10n.text("可口可乐 L"))
        XCTAssertNotEqual(presets.last?.pickerName, presets.last?.localizedName)
    }

    func testEstimatedBrandDrinkKeepsItsEstimateStatusAfterRecording() {
        let drink = DrinkPreset.mcdonaldsJapanPresets[0]
        let intake = CaffeineIntake(
            id: UUID(),
            drinkID: drink.id,
            name: drink.name,
            caffeineMg: drink.caffeineMg,
            volumeMl: drink.volumeMl,
            takenAt: .now
        )

        XCTAssertTrue(intake.usesEstimatedCaffeine)
        XCTAssertTrue(intake.caffeineDisplay.contains("mg"))
        XCTAssertEqual(intake.displayName, drink.localizedName)
    }

    func testStarbucksJapanBrewedCoffeeUsesPublishedSizeValues() {
        let presets = DrinkPreset.starbucksJapanPresets

        XCTAssertEqual(presets.count, 8)
        XCTAssertTrue(presets.allSatisfy { !$0.usesEstimatedCaffeine })
        XCTAssertEqual(
            presets.map(\.caffeineMg),
            [189, 276, 362, 464, 133, 158, 216, 239]
        )
        XCTAssertEqual(
            presets.map(\.volumeMl),
            [240, 350, 470, 590, 240, 350, 470, 590]
        )
    }

    func testKFCAndPackagedColaRemainClearlyEstimated() {
        XCTAssertEqual(
            DrinkPreset.kfcJapanPresets.map(\.caffeineMg),
            [10, 13, 19]
        )
        XCTAssertEqual(
            DrinkPreset.packagedColaPresets.map(\.caffeineMg),
            [25, 35, 50, 70]
        )
        XCTAssertTrue(DrinkPreset.kfcJapanPresets.allSatisfy(\.usesEstimatedCaffeine))
        XCTAssertTrue(DrinkPreset.packagedColaPresets.allSatisfy(\.usesEstimatedCaffeine))
    }

    func testBrandedCatalogGroupsAreCompleteAndIDsAreUnique() {
        XCTAssertEqual(DrinkPreset.brandedGroups.count, 4)
        XCTAssertEqual(DrinkPreset.brandedGroups.map { $0.drinks.count }, [8, 8, 3, 4])

        let ids = DrinkPreset.allPresets.map(\.id)
        XCTAssertEqual(Set(ids).count, ids.count)
        XCTAssertEqual(ids.count, 87)
    }

    func testPackagedPickerSharesCommonDrinksAndUsesCountrySpecificBottomSet() {
        let common = DrinkPreset.commonPackagedDrinkPresets
        let japanese = DrinkPreset.packagedDrinks(for: .japan)
        let chinese = DrinkPreset.packagedDrinks(for: .china)
        let american = DrinkPreset.packagedDrinks(for: .unitedStates)
        let international = DrinkPreset.packagedDrinks(for: .international)
        let japaneseCountry = DrinkPreset.countryPackagedDrinks(for: .japan)
        let chineseCountry = DrinkPreset.countryPackagedDrinks(for: .china)
        let americanCountry = DrinkPreset.countryPackagedDrinks(for: .unitedStates)

        XCTAssertEqual(common.count, 2)
        XCTAssertEqual(japanese.count, 11)
        XCTAssertEqual(chinese.count, 14)
        XCTAssertEqual(american.count, 8)
        XCTAssertEqual(international.count, 2)
        XCTAssertEqual(japaneseCountry.count, 9)
        XCTAssertEqual(chineseCountry.count, 12)
        XCTAssertEqual(americanCountry.count, 6)
        XCTAssertEqual(
            Array(japanese.prefix(common.count)).map(\.id),
            common.map(\.id)
        )
        XCTAssertEqual(
            Array(chinese.prefix(common.count)).map(\.id),
            common.map(\.id)
        )
        XCTAssertTrue(
            chinese.allSatisfy {
                !DrinkPreset.japanOnlyDrinkIDs.contains($0.id)
            }
        )
        XCTAssertTrue(
            japanese.allSatisfy {
                !DrinkPreset.chinaOnlyDrinkIDs.contains($0.id)
            }
        )
        XCTAssertTrue(japanese.contains { $0.id.hasPrefix("official-craft-boss-") })
        XCTAssertTrue(chinese.contains { $0.id.hasPrefix("estimate-nescafe-cn-") })
        XCTAssertTrue(chinese.contains { $0.id == "official-red-bull-cn-250" })
        XCTAssertFalse(chinese.contains { $0.id.hasPrefix("official-eastroc-cn-") })
        XCTAssertTrue(american.contains { $0.id == "official-coca-cola-us-original-12oz" })
        XCTAssertTrue(american.contains { $0.id == "official-monster-energy-us-16oz" })
    }

    func testChinaCountryDrinksKeepPublishedAndEstimatedBoundaries() throws {
        let drinks = DrinkPreset.chinaPackagedDrinkPresets
        let nescafe = try XCTUnwrap(drinks.first { $0.id.contains("nescafe") })
        let redBull = try XCTUnwrap(drinks.first { $0.id == "official-red-bull-cn-250" })

        XCTAssertEqual(nescafe.caffeineMg, 55)
        XCTAssertTrue(nescafe.usesEstimatedCaffeine)
        XCTAssertEqual(redBull.caffeineMg, 50)
        XCTAssertFalse(redBull.usesEstimatedCaffeine)
        XCTAssertTrue(DrinkPreset.legacyChinaPackagedDrinkPresets.allSatisfy(\.usesEstimatedCaffeine))
    }

    func testChinaUsesLocalCupWordsWhileJapanKeepsInternationalSizes() {
        XCTAssertEqual(
            ["S", "M", "L"].map(ProductMarket.china.cupSizeLabel),
            ["小", "中", "大"]
        )
        XCTAssertEqual(
            ["S", "M", "L"].map(ProductMarket.japan.cupSizeLabel),
            ["S", "M", "L"]
        )
    }

    func testChinaTeaEstimatesUseExactSampleSizesAndDoNotBorrowJapaneseValues() throws {
        // Original 2023 lab results are mg/kg. Near-water density is an
        // explicit estimate, rounded once for the specific sampled bottle.
        let samples: [(String, Double, Double)] = [
            ("oriental-leaf-jasmine-500", 90.8, 500),
            ("suntory-oolong-500", 137, 500),
            ("itoen-green-500", 117, 500),
            ("master-kong-jasmine-500", 41.2, 500),
            ("vita-jasmine-500", 134, 500),
            ("cestbon-green-430", 162, 430),
            ("chun-cha-she-jasmine-480", 88.8, 480),
            ("rangcha-green-500", 118, 500),
        ]
        let chinese = DrinkPreset.chinaPackagedDrinkPresets
        for (suffix, mgPerKg, ml) in samples {
            let drink = try XCTUnwrap(chinese.first { $0.id == "estimate-cn-tea-" + suffix })
            XCTAssertEqual(drink.volumeMl, ml)
            XCTAssertEqual(drink.caffeineMg, (mgPerKg * ml / 1_000).rounded())
            XCTAssertTrue(drink.usesEstimatedCaffeine)
            XCTAssertTrue(DrinkPreset.isVisibleInPicker(drink, market: .china))
            for market in [ProductMarket.japan, .unitedStates, .international] {
                XCTAssertFalse(DrinkPreset.isVisibleInPicker(drink, market: market))
            }
        }
        XCTAssertEqual(chinese.filter { $0.id.hasPrefix("estimate-cn-tea-") }.count, samples.count)
        for (ml, mg) in [(100, 20), (150, 30)] {
            let drink = try XCTUnwrap(chinese.first { $0.id == "official-libaojian-cn-original-\(ml)" })
            XCTAssertEqual(drink.volumeMl, Double(ml))
            XCTAssertEqual(drink.caffeineMg, Double(mg))
            XCTAssertFalse(drink.usesEstimatedCaffeine)
        }
    }

    func testSystemLocalizationUsesLanguageAndRegionWithoutBorrowingAnotherMarket() {
        let china = LocalizationPreference.system.resolve(
            systemLocale: Locale(identifier: "zh_Hans_CN")
        )
        let japan = LocalizationPreference.system.resolve(
            systemLocale: Locale(identifier: "ja_JP")
        )
        let unitedStates = LocalizationPreference.system.resolve(
            systemLocale: Locale(identifier: "en_US")
        )
        let france = LocalizationPreference.system.resolve(
            systemLocale: Locale(identifier: "fr_FR")
        )

        XCTAssertEqual(china.language, .simplifiedChinese)
        XCTAssertEqual(china.market, .china)
        XCTAssertEqual(japan.language, .japanese)
        XCTAssertEqual(japan.market, .japan)
        XCTAssertEqual(unitedStates.language, .english)
        XCTAssertEqual(unitedStates.market, .unitedStates)
        XCTAssertEqual(france.language, .english)
        XCTAssertEqual(france.market, .international)
    }

    func testMarketDrinksKeepTheirLocalProductNames() throws {
        let japan = try XCTUnwrap(DrinkPreset.japanPackagedDrinkPresets.first)
        let china = try XCTUnwrap(DrinkPreset.chinaPackagedDrinkPresets.first)
        let unitedStates = try XCTUnwrap(DrinkPreset.unitedStatesPackagedDrinkPresets.first)

        XCTAssertEqual(japan.localizedName, "モンスターエナジー 355 ml")
        XCTAssertEqual(china.localizedName, "雀巢速溶咖啡 150 ml")
        XCTAssertEqual(unitedStates.localizedName, "Coca-Cola Original 12 fl oz")
    }

    func testMarketDateFormattingDoesNotFallBackToEnglishDeviceLocale() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "Asia/Tokyo"))
        let date = try XCTUnwrap(
            calendar.date(from: DateComponents(
                year: 2026,
                month: 8,
                day: 24,
                hour: 23,
                minute: 5
            ))
        )

        let japaneseTime = L10n.shortTime(date, market: .japan)
        let japaneseHeader = L10n.dayHeaderDate(date, market: .japan)
        let chineseTime = L10n.shortTime(date, market: .china)

        XCTAssertFalse(japaneseTime.uppercased().contains("PM"))
        XCTAssertFalse(japaneseTime.uppercased().contains("AM"))
        XCTAssertTrue(japaneseTime.contains(":"))
        XCTAssertTrue(japaneseHeader.contains("8月"))
        XCTAssertFalse(japaneseHeader.contains("August"))
        XCTAssertFalse(chineseTime.uppercased().contains("PM"))
        XCTAssertTrue(chineseTime.contains(":"))
    }

    func testQuickEstimatesUseNineSimpleDrinkFamiliesAndStayEstimated() {
        let families = DrinkPreset.quickEstimateFamilies
        let drinks = families.flatMap { $0.options.map(\.drink) }

        XCTAssertEqual(families.count, 9)
        XCTAssertTrue(families.allSatisfy { $0.options.map(\.size) == ["S", "M", "L"] })
        XCTAssertTrue(families.allSatisfy {
            $0.options.map { Int($0.drink.volumeMl ?? 0) } == [200, 300, 400]
        })
        XCTAssertEqual(
            families.map { $0.options.map { Int($0.drink.caffeineMg) } },
            [
                [120, 180, 240],
                [80, 120, 200],
                [80, 120, 200],
                [90, 130, 210],
                [20, 30, 40],
                [60, 90, 120],
                [40, 60, 80],
                [50, 75, 100],
                [40, 60, 80],
            ]
        )
        XCTAssertTrue(drinks.allSatisfy(\.usesEstimatedCaffeine))
    }

    func testPackagedDrinksUseWholePackageValuesAndClearEstimateStatus() {
        let drinks = DrinkPreset.packagedDrinkPresets

        XCTAssertEqual(drinks.count, 31)
        XCTAssertTrue(drinks.allSatisfy { ($0.volumeMl ?? 0) > 0 })
        XCTAssertEqual(
            Set(drinks.filter(\.usesEstimatedCaffeine).map(\.id)),
            Set([
                "estimate-generic-cola-can-bottle-350",
                "estimate-generic-cola-can-bottle-500",
                "estimate-nescafe-cn-instant-coffee-150",
                "official-eastroc-cn-energy-250",
                "official-eastroc-cn-energy-500",
                "estimate-cn-tea-oriental-leaf-jasmine-500",
                "estimate-cn-tea-suntory-oolong-500",
                "estimate-cn-tea-itoen-green-500",
                "estimate-cn-tea-master-kong-jasmine-500",
                "estimate-cn-tea-vita-jasmine-500",
                "estimate-cn-tea-cestbon-green-430",
                "estimate-cn-tea-chun-cha-she-jasmine-480",
                "estimate-cn-tea-rangcha-green-500",
            ])
        )
        XCTAssertTrue(
            drinks.filter {
                !$0.id.hasPrefix("estimate-") && !$0.id.hasPrefix("official-eastroc-cn-")
            }
                .allSatisfy { !$0.usesEstimatedCaffeine }
        )
        XCTAssertFalse(
            CaffeineEngine.reachesSingleDoseReference(
                caffeineMg: DrinkPreset.commonPackagedDrinkPresets[1].caffeineMg
            ),
            "A generic 500 ml cola should stay below the 200 mg single-dose warning."
        )
        XCTAssertTrue(
            CaffeineEngine.reachesSingleDoseReference(
                caffeineMg: DrinkPreset.japanPackagedDrinkPresets[1].caffeineMg
            ),
            "A Japan-market 500 ml Monster should trigger the 200 mg reference."
        )
    }

    func testHalfLifeLeavesHalfTheDose() {
        let remaining = CaffeineEngine.remaining(
            doseMg: 100,
            elapsedHours: 4,
            halfLifeHours: 4
        )
        XCTAssertEqual(remaining, 50, accuracy: 0.0001)
    }

    func testMultipleDrinksAreAddedAtTheSameMoment() {
        let now = Date(timeIntervalSince1970: 10_000)
        let drinks = [
            CaffeineIntake(
                id: UUID(),
                drinkID: "one",
                name: "一",
                caffeineMg: 100,
                volumeMl: nil,
                takenAt: now.addingTimeInterval(-4 * 3_600)
            ),
            CaffeineIntake(
                id: UUID(),
                drinkID: "two",
                name: "二",
                caffeineMg: 50,
                volumeMl: nil,
                takenAt: now
            ),
        ]

        let estimate = CaffeineEngine.estimate(drinks, at: now)
        XCTAssertEqual(estimate.typical, 100, accuracy: 0.0001)
    }

    func testRetentionCurveUsesTheSameEstimateAtEveryPoint() {
        let start = Date(timeIntervalSince1970: 20_000)
        let intake = CaffeineIntake(
            id: UUID(),
            drinkID: "curve",
            name: "Curve",
            caffeineMg: 100,
            volumeMl: nil,
            takenAt: start
        )

        let points = CaffeineEngine.curve(
            [intake],
            from: start,
            through: start.addingTimeInterval(4 * 3_600),
            intervalMinutes: 60
        )

        XCTAssertEqual(points.count, 5)
        XCTAssertEqual(points.first?.estimate.typical ?? -1, 100, accuracy: 0.0001)
        XCTAssertEqual(points.last?.estimate.typical ?? -1, 50, accuracy: 0.0001)
        XCTAssertTrue(zip(points, points.dropFirst()).allSatisfy {
            $0.estimate.typical >= $1.estimate.typical
        })
    }

    func testDailyWarningBoundaries() {
        XCTAssertEqual(CaffeineEngine.dailyStatus(totalMg: 299), .below)
        XCTAssertEqual(CaffeineEngine.dailyStatus(totalMg: 300), .approaching)
        XCTAssertEqual(CaffeineEngine.dailyStatus(totalMg: 399), .approaching)
        XCTAssertEqual(CaffeineEngine.dailyStatus(totalMg: 400), .reached)
    }

    func testSingleDoseWarningBoundary() {
        XCTAssertFalse(
            CaffeineEngine.reachesSingleDoseReference(caffeineMg: 199)
        )
        XCTAssertTrue(
            CaffeineEngine.reachesSingleDoseReference(caffeineMg: 200)
        )
    }

    func testTypicalCutoffUsesApprovedReferenceLine() {
        let bedtime = Date(timeIntervalSince1970: 100_000)
        let cutoff = CaffeineEngine.typicalCutoff(bedtime: bedtime, doseMg: 100)
        XCTAssertEqual(bedtime.timeIntervalSince(cutoff), 4 * 3_600, accuracy: 0.01)
    }

    func testWeightAdjustedReferencesUseLowerEFSAEquivalent() {
        let lightProfile = CaffeineProfile(ageYears: 30, weightKg: 50)
        let lightLimits = CaffeineEngine.referenceLimits(for: lightProfile)
        XCTAssertEqual(lightLimits.singleDoseMg, 150, accuracy: 0.0001)
        XCTAssertEqual(lightLimits.dailyMg, 285, accuracy: 0.0001)

        let heavierProfile = CaffeineProfile(ageYears: 30, weightKg: 80)
        let heavierLimits = CaffeineEngine.referenceLimits(for: heavierProfile)
        XCTAssertEqual(heavierLimits.singleDoseMg, 200, accuracy: 0.0001)
        XCTAssertEqual(heavierLimits.dailyMg, 400, accuracy: 0.0001)
    }

    func testPregnancyUsesLowerDailyReferenceAndSlowerThirdTrimesterRange() {
        let profile = CaffeineProfile(
            ageYears: 31,
            weightKg: 65,
            reproductiveStatus: .thirdTrimester
        )
        let limits = CaffeineEngine.referenceLimits(for: profile)
        let halfLives = CaffeineEngine.halfLives(for: profile)

        XCTAssertEqual(limits.dailyMg, 200, accuracy: 0.0001)
        XCTAssertEqual(halfLives.typical, 4 / 0.35, accuracy: 0.0001)
        XCTAssertEqual(halfLives.slow, 18, accuracy: 0.0001)
    }

    func testSmokingAndEstrogenAdjustClearanceInOppositeDirections() {
        let smoking = CaffeineEngine.halfLives(
            for: CaffeineProfile(smokingLevel: .elevenToTwenty)
        )
        let estrogen = CaffeineEngine.halfLives(
            for: CaffeineProfile(usesEstrogenMedication: true)
        )

        XCTAssertLessThan(smoking.typical, CaffeineEngine.typicalHalfLife)
        XCTAssertGreaterThan(estrogen.typical, CaffeineEngine.typicalHalfLife)
        XCTAssertEqual(smoking.typical, 4 / 1.66, accuracy: 0.0001)
        XCTAssertEqual(estrogen.typical, 4 / 0.72, accuracy: 0.0001)
    }

    func testLegacyProfileJSONKeepsNewFieldDefaults() throws {
        let legacy = Data(
            #"{"bedtimeHour":22,"bedtimeMinute":15,"weightKg":60}"#.utf8
        )
        let decoded = try JSONDecoder().decode(CaffeineProfile.self, from: legacy)

        XCTAssertEqual(decoded.bedtimeHour, 22)
        XCTAssertEqual(decoded.bedtimeMinute, 15)
        XCTAssertEqual(decoded.wakeHour, 7)
        XCTAssertEqual(decoded.smokingLevel, .none)
        XCTAssertFalse(decoded.requiresProfessionalGuidance)
    }

    @MainActor
    func testStorePersistsRecordsAndProfileOnDevice() {
        let suiteName = "CaffeineRhythmTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let store = CaffeineStore(defaults: defaults)
        let drink = DrinkPreset.presets[1]
        let recordedAt = Date(timeIntervalSince1970: 123_456)
        store.add(drink, at: recordedAt)
        store.updateProfile(
            CaffeineProfile(
                ageYears: 28,
                bedtimeHour: 22,
                bedtimeMinute: 30,
                wakeHour: 6,
                wakeMinute: 45,
                weightKg: 60,
                smokingLevel: .oneToFive,
                usesEstrogenMedication: true,
                reproductiveStatus: .notPregnant
            )
        )
        store.updateTheme(.mistBlue)

        let reloaded = CaffeineStore(defaults: defaults)
        XCTAssertEqual(reloaded.records.count, 1)
        XCTAssertEqual(reloaded.records.first?.drinkID, drink.id)
        XCTAssertEqual(reloaded.records.first?.takenAt, recordedAt)
        XCTAssertEqual(
            reloaded.profile,
            CaffeineProfile(
                ageYears: 28,
                bedtimeHour: 22,
                bedtimeMinute: 30,
                wakeHour: 6,
                wakeMinute: 45,
                weightKg: 60,
                smokingLevel: .oneToFive,
                usesEstrogenMedication: true,
                reproductiveStatus: .notPregnant
            )
        )
        XCTAssertEqual(reloaded.theme, .mistBlue)
        XCTAssertTrue(reloaded.profile.hasAdultBaseline)
    }

    @MainActor
    func testCustomDrinkPersistsReusesAndCanBeDeleted() throws {
        let suiteName = "CaffeineRhythmTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let store = CaffeineStore(defaults: defaults)
        let saved = try XCTUnwrap(
            store.saveCustomDrink(name: "  Office Coffee  ", caffeineMg: 88)
        )
        let reused = try XCTUnwrap(
            store.saveCustomDrink(name: "office coffee", caffeineMg: 88)
        )

        XCTAssertEqual(saved.id, reused.id)
        XCTAssertEqual(store.customDrinks.count, 1)
        XCTAssertEqual(store.customDrinks.first?.name, "Office Coffee")

        let reloaded = CaffeineStore(defaults: defaults)
        XCTAssertEqual(reloaded.customDrinks, [saved])

        reloaded.deleteCustomDrink(saved)
        XCTAssertTrue(CaffeineStore(defaults: defaults).customDrinks.isEmpty)
    }

    @MainActor
    func testRecordingRefreshesEveryDerivedValueBeforeTheMinuteTick() throws {
        let suite = "CaffeineRhythmTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        let store = CaffeineStore(defaults: defaults)
        let drink = DrinkPreset(id: "clock-test", name: "Clock test", caffeineMg: 100, volumeMl: 200)
        let staleDate = Date.now.addingTimeInterval(-60)
        store.refreshCalculations(at: staleDate)
        let recordedAt = Date.now
        store.add(drink, at: recordedAt)
        XCTAssertGreaterThanOrEqual(store.calculationDate, recordedAt)
        // The original regression: the old display timestamp excluded this cup.
        XCTAssertEqual(CaffeineEngine.estimate(store.records, at: staleDate).typical, 0)
        let first = CaffeineEngine.estimate(store.records, at: store.calculationDate, profile: store.profile)
        XCTAssertEqual(first.typical, 100, accuracy: 0.05)
        XCTAssertEqual(first.fast, 100, accuracy: 0.05)
        XCTAssertEqual(first.slow, 100, accuracy: 0.05)
        XCTAssertEqual(CaffeineEngine.total(store.todayRecords), 100)
        let bedtime = CaffeineEngine.nextBedtime(profile: store.profile, from: store.calculationDate)
        let firstBedtime = CaffeineEngine.estimate(store.records, at: bedtime, profile: store.profile)
        store.add(drink)
        let second = CaffeineEngine.estimate(store.records, at: store.calculationDate, profile: store.profile)
        XCTAssertEqual(second.typical, 200, accuracy: 0.05)
        XCTAssertEqual(second.fast, 200, accuracy: 0.05)
        XCTAssertEqual(second.slow, 200, accuracy: 0.05)
        XCTAssertEqual(CaffeineEngine.total(store.todayRecords), 200)
        XCTAssertEqual(
            CaffeineEngine.estimate(store.records, at: bedtime, profile: store.profile).typical,
            firstBedtime.typical * 2, accuracy: 0.05
        )
        let curve = CaffeineEngine.curve(store.records, from: store.calculationDate, through: bedtime, profile: store.profile)
        XCTAssertEqual(try XCTUnwrap(curve.first).estimate.typical, second.typical, accuracy: 0.0001)
    }

    @MainActor
    func testDeleteUndoAndProfileChangesRefreshTheSharedCalculationDate() throws {
        let suite = "CaffeineRhythmTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        let store = CaffeineStore(defaults: defaults)
        let now = Date.now
        store.add(DrinkPreset.presets[0], at: now.addingTimeInterval(-600))
        store.add(DrinkPreset.presets[1], at: now.addingTimeInterval(-300))
        let records = store.records
        let before = CaffeineEngine.estimate(records, at: now, profile: store.profile).typical
        store.refreshCalculations(at: now.addingTimeInterval(-60))
        let deleted = try XCTUnwrap(store.delete(records[1], at: now))
        XCTAssertGreaterThanOrEqual(store.calculationDate, now)
        let afterDelete = CaffeineEngine.estimate(store.records, at: store.calculationDate, profile: store.profile).typical
        XCTAssertLessThan(afterDelete, before)
        store.refreshCalculations(at: now.addingTimeInterval(-60))
        store.restore(deleted)
        XCTAssertGreaterThanOrEqual(store.calculationDate, now)
        XCTAssertEqual(store.records, records)
        XCTAssertEqual(CaffeineEngine.estimate(store.records, at: store.calculationDate, profile: store.profile).typical, before, accuracy: 0.05)
        var profile = store.profile
        profile.usesEstrogenMedication = true
        store.refreshCalculations(at: now.addingTimeInterval(-60))
        store.updateProfile(profile)
        XCTAssertGreaterThanOrEqual(store.calculationDate, now)
        XCTAssertGreaterThan(CaffeineEngine.estimate(store.records, at: store.calculationDate, profile: store.profile).typical, before)
    }

    @MainActor
    func testClockRefreshAcrossMidnightKeepsTodayAndCarryOverConsistent() {
        let suite = "CaffeineRhythmTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        let store = CaffeineStore(defaults: defaults)
        let midnight = Calendar.current.startOfDay(for: Date.now)
        let beforeMidnight = midnight.addingTimeInterval(-60)
        store.add(DrinkPreset.presets[0], at: midnight.addingTimeInterval(-600))
        store.refreshCalculations(at: beforeMidnight)
        XCTAssertEqual(store.todayRecords.count, 1)
        let previousRemaining = CaffeineEngine.estimate(store.records, at: store.calculationDate).typical
        store.refreshCalculations(at: midnight.addingTimeInterval(60))
        XCTAssertTrue(store.todayRecords.isEmpty)
        let currentRemaining = CaffeineEngine.estimate(store.records, at: store.calculationDate).typical
        XCTAssertGreaterThan(currentRemaining, 0)
        XCTAssertLessThan(currentRemaining, previousRemaining)
        let trend = CaffeineTrendEngine.summarize(records: store.records, profile: store.profile, period: .week, endDate: store.calculationDate)
        XCTAssertEqual(trend.recordedDayCount, 1)
    }

    @MainActor
    func testMutationClockNeverAdvancesToAGenuinelyFutureIntake() {
        let suite = "CaffeineRhythmTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        let store = CaffeineStore(defaults: defaults)
        let future = Date.now.addingTimeInterval(3_600)
        store.add(DrinkPreset.presets[0], at: future)
        XCTAssertLessThan(store.calculationDate, future)
        XCTAssertEqual(CaffeineEngine.estimate(store.records, at: store.calculationDate).typical, 0)
        store.refreshCalculations(at: future)
        XCTAssertEqual(CaffeineEngine.estimate(store.records, at: store.calculationDate).typical, DrinkPreset.presets[0].caffeineMg)
    }

    func testCurveIncludesNewIntakeJumpCurrentTimeAndBedtimeBetweenGridPoints() throws {
        let start = Date(timeIntervalSince1970: 1_788_633_600)
        let secondCup = start.addingTimeInterval(60)
        let current = secondCup.addingTimeInterval(1)
        let bedtime = start.addingTimeInterval(7_222)
        let records = [
            CaffeineIntake(id: UUID(), drinkID: "first", name: "First", caffeineMg: 95, volumeMl: nil, takenAt: start),
            CaffeineIntake(id: UUID(), drinkID: "second", name: "Second", caffeineMg: 180, volumeMl: nil, takenAt: secondCup),
        ]
        let points = CaffeineEngine.curve(records, from: start, through: bedtime.addingTimeInterval(3_600), including: [current, bedtime])
        for date in [secondCup, current, bedtime] {
            let point = try XCTUnwrap(points.first { $0.date == date })
            let expected = CaffeineEngine.estimate(records, at: date)
            XCTAssertEqual(point.estimate.typical, expected.typical, accuracy: 0.0001)
            XCTAssertEqual(point.estimate.fast, expected.fast, accuracy: 0.0001)
            XCTAssertEqual(point.estimate.slow, expected.slow, accuracy: 0.0001)
        }
        let before = try XCTUnwrap(points.last { $0.date < secondCup })
        XCTAssertEqual(before.date.timeIntervalSince(secondCup), -0.001, accuracy: 0.0001)
        XCTAssertLessThan(before.estimate.typical, 95)
        XCTAssertGreaterThan(try XCTUnwrap(points.first { $0.date == secondCup }).estimate.typical, 274)
        XCTAssertEqual(Set(points.map(\.date)).count, points.count)
        XCTAssertTrue(zip(points, points.dropFirst()).allSatisfy { $0.date < $1.date })
    }

    @MainActor
    func testDeleteRechecksPermissionAfterConfirmationDelay() throws {
        let suite = "CaffeineRhythmTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        let store = CaffeineStore(defaults: defaults)
        let now = Date.now
        store.add(DrinkPreset.presets[0], at: now.addingTimeInterval(-3_599))
        let record = try XCTUnwrap(store.records.first)
        XCTAssertTrue(store.canDelete(record, at: now))
        XCTAssertNil(store.delete(record, at: now.addingTimeInterval(2)))
        XCTAssertEqual(store.records, [record])
    }

    @MainActor
    func testRecordsPersistAcrossDifferentDays() {
        let suiteName = "CaffeineRhythmTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let store = CaffeineStore(defaults: defaults)
        let now = Date()
        store.add(DrinkPreset.presets[0], at: now.addingTimeInterval(-3 * 24 * 3_600))
        store.add(DrinkPreset.presets[1], at: now)

        let reloaded = CaffeineStore(defaults: defaults)
        XCTAssertEqual(reloaded.records.count, 2)
        XCTAssertEqual(reloaded.allRecords.count, 2)
        XCTAssertEqual(reloaded.todayRecords.count, 1)
        XCTAssertEqual(reloaded.allRecords.first?.takenAt, now)
    }

    @MainActor
    func testFrequentDrinksAreLimitedRankedAndRecencyBreaksTies() {
        let suiteName = "CaffeineRhythmTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let store = CaffeineStore(defaults: defaults)
        let base = Date(timeIntervalSince1970: 300_000)
        let drinks = Array(DrinkPreset.presets.prefix(6))

        // The first drink wins by frequency even though its last use is older.
        store.add(drinks[0], at: base)
        store.add(drinks[0], at: base.addingTimeInterval(1))

        // The remaining drinks tie at one use and should be ordered by recency.
        for (index, drink) in drinks.dropFirst().enumerated() {
            store.add(drink, at: base.addingTimeInterval(Double(index + 10)))
        }

        XCTAssertEqual(
            store.frequentDrinks().map(\.id),
            [drinks[0].id, drinks[5].id, drinks[4].id, drinks[3].id, drinks[2].id]
        )
        XCTAssertEqual(store.frequentDrinks().count, 5)
        XCTAssertEqual(store.frequentDrinks(limit: 2).count, 2)
        XCTAssertTrue(store.frequentDrinks(limit: 0).isEmpty)
    }

    @MainActor
    func testDeletedCustomDrinkDoesNotReturnInFrequentDrinks() throws {
        let suiteName = "CaffeineRhythmTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let store = CaffeineStore(defaults: defaults)
        let custom = try XCTUnwrap(store.saveCustomDrink(name: "Office Coffee", caffeineMg: 88))
        store.add(custom)
        XCTAssertEqual(store.frequentDrinks().map(\.id), [custom.id])

        store.deleteCustomDrink(custom)
        XCTAssertTrue(store.frequentDrinks().isEmpty)
    }

    @MainActor
    func testRecordCanOnlyBeDeletedWithinOneHour() throws {
        let suiteName = "CaffeineRhythmTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let store = CaffeineStore(defaults: defaults)
        let now = Date(timeIntervalSince1970: 200_000)

        store.add(DrinkPreset.presets[0], at: now.addingTimeInterval(-3_599))
        let recent = try XCTUnwrap(store.records.last)
        XCTAssertTrue(store.canDelete(recent, at: now))
        XCTAssertNotNil(store.delete(recent, at: now))

        store.add(DrinkPreset.presets[0], at: now.addingTimeInterval(-3_600))
        let boundary = try XCTUnwrap(store.records.last)
        XCTAssertTrue(store.canDelete(boundary, at: now))
        XCTAssertNotNil(store.delete(boundary, at: now))

        store.add(DrinkPreset.presets[0], at: now.addingTimeInterval(-3_601))
        let expired = try XCTUnwrap(store.records.last)
        XCTAssertFalse(store.canDelete(expired, at: now))
        XCTAssertNil(store.delete(expired, at: now))
        XCTAssertEqual(store.records, [expired])
    }

    @MainActor
    func testDeleteAllLocalDataClearsRecordsProfileAndTheme() {
        let suiteName = "CaffeineRhythmTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let store = CaffeineStore(defaults: defaults)
        XCTAssertEqual(store.theme, .mistBlue)
        store.add(DrinkPreset.presets[0])
        store.saveCustomDrink(name: "My Coffee", caffeineMg: 90)
        store.updateProfile(CaffeineProfile(ageYears: 30, weightKg: 60))
        store.updateTheme(.peachMilk)

        store.deleteAllLocalData()

        let reloaded = CaffeineStore(defaults: defaults)
        XCTAssertTrue(reloaded.records.isEmpty)
        XCTAssertTrue(reloaded.customDrinks.isEmpty)
        XCTAssertEqual(reloaded.profile, CaffeineProfile())
        XCTAssertEqual(reloaded.theme, .mistBlue)
        XCTAssertFalse(reloaded.profile.hasAdultBaseline)
    }

    func testShipsChineseEnglishAndJapaneseLocalizationResources() throws {
        let expectedToday = [
            "zh-Hans": "今天",
            "en": "Today",
            "ja": "今日",
        ]

        for (language, expected) in expectedToday {
            let path = try XCTUnwrap(
                Bundle.main.path(forResource: language, ofType: "lproj"),
                "Missing \(language) localization bundle"
            )
            let bundle = try XCTUnwrap(Bundle(path: path))
            XCTAssertEqual(L10n.text("今天", bundle: bundle), expected)
            XCTAssertNotEqual(
                L10n.text("现在可以喝", bundle: bundle),
                "",
                "The decision copy must exist in \(language)"
            )
            XCTAssertNotEqual(
                L10n.text("品牌与杯型", bundle: bundle),
                "",
                "The branded catalog label must exist in \(language)"
            )
            XCTAssertNotEqual(
                L10n.text("星巴克 热滴滤 Venti", bundle: bundle),
                "",
                "The Starbucks catalog entries must exist in \(language)"
            )
        }
    }

    func testDefaultThemeUsesPrimaryIconAndOtherThemesHaveUniqueAlternates() {
        XCTAssertNil(AppTheme.mistBlue.alternateIconName)

        let alternateIconNames = AppTheme.allCases.compactMap(\.alternateIconName)
        XCTAssertEqual(alternateIconNames.count, AppTheme.allCases.count - 1)
        XCTAssertEqual(Set(alternateIconNames).count, alternateIconNames.count)
    }

    func testWeeklyTrendUsesSevenCalendarDaysAndExplicitAverages() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "Asia/Tokyo"))
        let endDate = try XCTUnwrap(
            calendar.date(from: DateComponents(year: 2026, month: 8, day: 23))
        )
        func at(daysBefore: Int, hour: Int) throws -> Date {
            let day = try XCTUnwrap(calendar.date(byAdding: .day, value: -daysBefore, to: endDate))
            return try XCTUnwrap(calendar.date(bySettingHour: hour, minute: 0, second: 0, of: day))
        }
        let records = [
            intake(100, at: try at(daysBefore: 2, hour: 8)),
            intake(100, at: try at(daysBefore: 2, hour: 14)),
            intake(200, at: try at(daysBefore: 0, hour: 10)),
            intake(200, at: try at(daysBefore: 0, hour: 11)),
        ]

        let summary = CaffeineTrendEngine.summarize(
            records: records,
            profile: CaffeineProfile(bedtimeHour: 23),
            period: .week,
            endDate: endDate,
            calendar: calendar
        )

        XCTAssertEqual(summary.days.count, 7)
        XCTAssertEqual(summary.startDate, calendar.date(byAdding: .day, value: -6, to: endDate))
        XCTAssertEqual(summary.averageDailyMg, 600 / 7, accuracy: 0.0001)
        XCTAssertEqual(summary.recordedDayCount, 2)
        XCTAssertEqual(summary.daysAtOrAboveReference, 1)
        XCTAssertEqual(summary.mostCommonTimeBand, .lateMorning)
        XCTAssertGreaterThan(summary.averageBedtimeResidualMg, 0)
    }

    func testTrendTimeBandsKeepDocumentedBoundaries() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "Asia/Tokyo"))
        func date(hour: Int, minute: Int = 0) throws -> Date {
            try XCTUnwrap(
                calendar.date(from: DateComponents(year: 2026, month: 8, day: 23, hour: hour, minute: minute))
            )
        }

        XCTAssertEqual(CaffeineTrendEngine.timeBand(for: try date(hour: 4, minute: 59), calendar: calendar), .night)
        XCTAssertEqual(CaffeineTrendEngine.timeBand(for: try date(hour: 5), calendar: calendar), .morning)
        XCTAssertEqual(CaffeineTrendEngine.timeBand(for: try date(hour: 9), calendar: calendar), .lateMorning)
        XCTAssertEqual(CaffeineTrendEngine.timeBand(for: try date(hour: 12), calendar: calendar), .afternoon)
        XCTAssertEqual(CaffeineTrendEngine.timeBand(for: try date(hour: 17), calendar: calendar), .evening)
        XCTAssertEqual(CaffeineTrendEngine.timeBand(for: try date(hour: 21), calendar: calendar), .night)
    }

    @MainActor
    func testFreshInstallCanLogBeforeSavingAnyProfile() throws {
        let suite = "CaffeineRhythmTests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let store = CaffeineStore(defaults: defaults)
        XCTAssertEqual(store.profile, CaffeineProfile())
        XCTAssertFalse(store.profile.hasAdultBaseline)
        XCTAssertTrue(store.records.isEmpty)
        XCTAssertTrue(store.customDrinks.isEmpty)
        XCTAssertNil(defaults.persistentDomain(forName: suite)?["caffeine-rhythm.ios.profile"])

        let drink = try XCTUnwrap(store.saveCustomDrink(name: "First cup", caffeineMg: 84))
        store.add(drink)
        XCTAssertEqual(CaffeineEngine.total(store.todayRecords), 84)
        let saved = try XCTUnwrap(store.records.first)
        let reopened = CaffeineStore(defaults: defaults)
        XCTAssertEqual(reopened.records, [saved])
        XCTAssertEqual(reopened.customDrinks, [drink])
        XCTAssertFalse(reopened.profile.hasAdultBaseline)
        XCTAssertNil(defaults.persistentDomain(forName: suite)?["caffeine-rhythm.ios.profile"])
    }

    @MainActor
    func testPartialProfilePersistsAndHealthLimitsStillApply() throws {
        let suite = "CaffeineRhythmTests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        var profile = CaffeineProfile(bedtimeHour: 21, weightKg: 50, hasLiverCondition: true)
        CaffeineStore(defaults: defaults).updateProfile(profile)
        let reopened = CaffeineStore(defaults: defaults)
        XCTAssertEqual(reopened.profile, profile)
        XCTAssertFalse(reopened.profile.hasAdultBaseline)
        XCTAssertTrue(reopened.profile.requiresProfessionalGuidance)
        XCTAssertEqual(CaffeineEngine.referenceLimits(for: reopened.profile).dailyMg, 285, accuracy: 0.001)
        profile.ageYears = 34
        XCTAssertTrue(profile.hasAdultBaseline)
        profile.weightKg = nil
        XCTAssertFalse(profile.hasAdultBaseline)
        profile.weightKg = 50
        profile.ageYears = 17
        XCTAssertFalse(profile.hasAdultBaseline)
    }

    @MainActor
    func testUpgradeKeepsLegacyDataAndIgnoresObsoleteAccessFlags() throws {
        for previousState in [#"{"kind":"annual","expiresAt":1}"#, #"{"kind":"lifetime"}"#] {
            let suite = "CaffeineRhythmTests.\(UUID().uuidString)"
            let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
            defer { defaults.removePersistentDomain(forName: suite) }
            // Raw persisted keys and values from the previous version, independent of current writers.
            defaults.set(true, forKey: "caffeine-rhythm.ios.onboarding-complete")
            defaults.set(Date(timeIntervalSince1970: 1), forKey: "caffeine-rhythm.ios.trial-started-at")
            defaults.set(Data(previousState.utf8), forKey: "caffeine-rhythm.ios.paid-entitlement")
            defaults.set(true, forKey: "caffeine-rhythm.ios.exit-retention-seen")
            defaults.set(Data(#"{"ageYears":31,"weightKg":55,"bedtimeHour":22,"hasLiverCondition":true}"#.utf8), forKey: "caffeine-rhythm.ios.profile")
            defaults.set(Data(#"[{"id":"custom-old","name":"Legacy cup","caffeineMg":75}]"#.utf8), forKey: "caffeine-rhythm.ios.custom-drinks")
            defaults.set(Data(#"[{"id":"11111111-1111-4111-8111-111111111111","drinkID":"custom-old","name":"Legacy cup","caffeineMg":75,"takenAt":1234}]"#.utf8), forKey: "caffeine-rhythm.ios.records")
            defaults.set(AppTheme.peachMilk.rawValue, forKey: "caffeine-rhythm.ios.theme")
            defaults.set("japan", forKey: "caffeine-rhythm.ios.localization-preference")

            let store = CaffeineStore(defaults: defaults)
            let drink = try XCTUnwrap(store.customDrinks.first)
            XCTAssertEqual(drink, DrinkPreset(id: "custom-old", name: "Legacy cup", caffeineMg: 75, volumeMl: nil))
            XCTAssertEqual(store.profile, CaffeineProfile(ageYears: 31, bedtimeHour: 22, weightKg: 55, hasLiverCondition: true))
            XCTAssertEqual(store.theme, .peachMilk)
            XCTAssertEqual(store.localizationPreference, .japan)
            let original = try XCTUnwrap(store.records.first)
            XCTAssertEqual(original.id.uuidString, "11111111-1111-4111-8111-111111111111")
            XCTAssertEqual(original.takenAt, Date(timeIntervalSinceReferenceDate: 1234))
            XCTAssertEqual(original.caffeineMg, 75)
            store.add(drink)
            store.updateTheme(.mistBlue)
            let reopened = CaffeineStore(defaults: defaults)
            XCTAssertEqual(reopened.records, store.records)
            XCTAssertEqual(reopened.records.first, original)
            XCTAssertEqual(reopened.records.count, 2)
            XCTAssertEqual(reopened.theme, .mistBlue)
            XCTAssertEqual(reopened.profile, store.profile)
            XCTAssertEqual(reopened.customDrinks, [drink])
            XCTAssertTrue(CaffeineExport.csv(records: reopened.records).contains("Legacy cup"))
        }
    }

    func testCSVExportKeepsNewestFirstAndEscapesUserText() {
        let older = intake(95, at: Date(timeIntervalSince1970: 100))
        let newer = CaffeineIntake(
            id: UUID(),
            drinkID: "custom",
            name: "Office, \"large\"",
            caffeineMg: 88,
            volumeMl: 350,
            takenAt: Date(timeIntervalSince1970: 200)
        )
        let csv = CaffeineExport.csv(records: [older, newer])

        XCTAssertTrue(csv.hasPrefix("\u{FEFF}taken_at,name,caffeine_mg,volume_ml\n"))
        XCTAssertTrue(csv.contains("\"Office, \"\"large\"\"\",88.00,350.00"))
        XCTAssertLessThan(
            try XCTUnwrap(csv.range(of: "Office")?.lowerBound),
            try XCTUnwrap(csv.range(of: "Test")?.lowerBound)
        )
    }
}
