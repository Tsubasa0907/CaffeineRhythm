import XCTest
@testable import CaffeineRhythm

final class AnnualReportTests: XCTestCase {
    func testReportCopyCoversAllExplicitAppLanguages() {
        let cases: [(LocalizationPreference, String, String, String)] = [
            (.china, "年度报告", "我的咖啡因记录", "生成分享图片"),
            (.japan, "年間レポート", "私のカフェイン記録", "共有画像を作成"),
            (.unitedStates, "Annual report", "My caffeine, recorded", "Create share image"),
            (.internationalEnglish, "Annual report", "My caffeine, recorded", "Create share image"),
        ]
        for (preference, title, headline, preview) in cases {
            // A conflicting system locale must not override an explicit App choice.
            let system = Locale(identifier: preference == .japan ? "en_US" : "ja_JP")
            let copy = AnnualReportCopy(resolution: preference.resolve(systemLocale: system))
            XCTAssertEqual(copy.title, title)
            XCTAssertEqual(copy.headline, headline)
            XCTAssertEqual(copy.previewImage, preview)
            for value in [copy.year, copy.close, copy.ok, copy.records,
                          copy.estimatedTotal, copy.favourite, copy.tiedFavourite,
                          copy.monthly, copy.monthLegend, copy.dataBoundary, copy.brand,
                          copy.emptyTitle, copy.emptyDetail, copy.privacy,
                          copy.imagePreview, copy.shareImage, copy.checkBeforeSharing,
                          copy.imageDescription, copy.renderError, copy.renderErrorDetail] {
                XCTAssertFalse(value.isEmpty)
            }
        }
    }

    func testEnglishReportCopyUsesSingularAndPlural() {
        let copy = AnnualReportCopy(resolution: LocalizationPreference.unitedStates.resolve(systemLocale: Locale(identifier: "ja_JP")))
        XCTAssertEqual(copy.daysLogged(1), "day logged")
        XCTAssertEqual(copy.daysLogged(0), "days logged")
        XCTAssertEqual(copy.daysLogged(2), "days logged")
        XCTAssertEqual(copy.drinkCount(1), "1 record")
        XCTAssertEqual(copy.drinkCount(0), "0 records")
        XCTAssertEqual(copy.drinkCount(2), "2 records")
        XCTAssertEqual(copy.invalidAmounts(1), "1 record with an invalid amount is excluded from the mg total.")
        XCTAssertEqual(copy.invalidAmounts(2), "2 records with invalid amounts are excluded from the mg total.")
        let firstDay = CaffeineAnnualReportEngine.summarize(records: [], year: 2026, now: date("2026-01-01T04:00:00Z"), calendar: calendar())
        XCTAssertEqual(copy.coverage(firstDay), "1 calendar day in period · 1 unlogged")
        let secondDay = CaffeineAnnualReportEngine.summarize(records: [], year: 2026, now: date("2026-01-02T04:00:00Z"), calendar: calendar())
        XCTAssertEqual(copy.coverage(secondDay), "2 calendar days in period · 2 unlogged")
    }

    func testReportDatesAndMonthDescriptionsFollowAppLanguage() {
        let report = CaffeineAnnualReportEngine.summarize(records: [], year: 2026, now: date("2026-03-15T04:00:00Z"), calendar: calendar())
        let cases: [(LocalizationPreference, String, String)] = [
            (.china, "年度进行中 · 截至 3月15日", "4 月：尚未到来"),
            (.japan, "今年の記録 · 3月15日 時点", "4月：これから"),
            (.unitedStates, "Year in progress · through Mar 15", "Month 4: not yet"),
        ]
        for (preference, period, month) in cases {
            let copy = AnnualReportCopy(resolution: preference.resolve(systemLocale: Locale(identifier: "fr_FR")))
            XCTAssertEqual(copy.period(report), period)
            XCTAssertEqual(copy.monthDescription(report.months[3]), month)
        }
    }

    private func calendar(_ timeZone: String = "Asia/Shanghai") -> Calendar {
        CaffeineAnnualReportEngine.reportCalendar(timeZone: TimeZone(identifier: timeZone)!)
    }

    private func date(_ value: String) -> Date {
        ISO8601DateFormatter().date(from: value)!
    }

    private func intake(
        _ timestamp: String, mg: Double = 80, drink: String = "test-coffee", name: String = "Coffee"
    ) -> CaffeineIntake {
        CaffeineIntake(
            id: UUID(), drinkID: drink, name: name, caffeineMg: mg, volumeMl: nil, takenAt: date(timestamp)
        )
    }

    func testCalendarYearUsesLocalBoundariesAndExcludesNextYear() {
        let records = [
            intake("2023-12-31T15:59:59Z", mg: 1),
            intake("2023-12-31T16:00:00Z", mg: 10),
            intake("2024-12-31T15:59:59Z", mg: 20),
            intake("2024-12-31T16:00:00Z", mg: 100),
        ]
        let report = CaffeineAnnualReportEngine.summarize(
            records: records, year: 2024, now: date("2025-01-02T00:00:00Z"), calendar: calendar()
        )
        XCTAssertEqual(report.recordCount, 2)
        XCTAssertEqual(report.recordedDayCount, 2)
        XCTAssertEqual(report.estimatedTotalMg, 30)
        XCTAssertEqual(report.startDate, date("2023-12-31T16:00:00Z"))
        XCTAssertEqual(report.endDateExclusive, date("2024-12-31T16:00:00Z"))
        XCTAssertEqual(report.daysInYear, 366)
        XCTAssertEqual(report.elapsedDayCount, 366)
        XCTAssertEqual(report.unloggedDayCount, 364)
        XCTAssertFalse(report.isPartialYear)
        XCTAssertEqual(report.months.first?.recordCount, 1)
        XCTAssertEqual(report.months.last?.recordCount, 1)
    }

    func testPartialYearIncludesTodayButNeverFutureRecords() {
        let now = date("2026-03-15T04:00:00Z")
        let report = CaffeineAnnualReportEngine.summarize(
            records: [
                intake("2026-01-01T01:00:00Z", mg: 60),
                intake("2026-03-15T03:00:00Z", mg: 75),
                intake("2026-03-15T04:00:00Z", mg: 25),
                intake("2026-03-15T04:00:01Z", mg: 900),
                intake("2026-12-01T00:00:00Z", mg: 900),
            ],
            year: 2026, now: now, calendar: calendar()
        )
        XCTAssertEqual(report.recordCount, 3)
        XCTAssertEqual(report.recordedDayCount, 2)
        XCTAssertEqual(report.estimatedTotalMg, 160)
        XCTAssertEqual(report.elapsedDayCount, 74)
        XCTAssertEqual(report.unloggedDayCount, 72)
        XCTAssertTrue(report.isPartialYear)
        XCTAssertFalse(report.months[2].isFuture)
        XCTAssertTrue(report.months[3].isFuture)
        XCTAssertEqual(report.months[2].recordCount, 2)
        XCTAssertEqual(report.months[2].totalMg, 100)
        XCTAssertEqual(report.months[11].recordCount, 0)
    }

    func testLeapDayAndDuplicateSameDayRecordsCountAsOneLoggedDay() {
        let report = CaffeineAnnualReportEngine.summarize(
            records: [
                intake("2024-02-28T23:00:00Z", mg: 30),
                intake("2024-02-29T01:00:00Z", mg: 40),
                intake("2024-03-01T01:00:00Z", mg: 50),
            ],
            year: 2024, now: date("2024-03-01T04:00:00Z"), calendar: calendar()
        )
        XCTAssertEqual(report.daysInYear, 366)
        XCTAssertEqual(report.elapsedDayCount, 61)
        XCTAssertEqual(report.recordCount, 3)
        XCTAssertEqual(report.recordedDayCount, 2)
        XCTAssertEqual(report.months[1].recordedDayCount, 1)
        XCTAssertEqual(report.months[1].recordCount, 2)
        XCTAssertEqual(report.months[1].totalMg, 70)
        XCTAssertEqual(report.estimatedTotalMg, 120)
    }

    func testEmptyYearHasNoFavouriteOrInventedIntake() {
        let report = CaffeineAnnualReportEngine.summarize(
            records: [], year: 2025, now: date("2026-01-01T00:00:00Z"), calendar: calendar()
        )
        XCTAssertTrue(report.isEmpty)
        XCTAssertNil(report.favouriteDrink)
        XCTAssertEqual(report.estimatedTotalMg, 0)
        XCTAssertEqual(report.recordedDayCount, 0)
        XCTAssertEqual(report.unloggedDayCount, 365)
        XCTAssertEqual(report.months.count, 12)
        XCTAssertTrue(report.months.allSatisfy { $0.recordCount == 0 && !$0.isFuture })
    }

    func testFutureYearHasNoElapsedDaysOrRecords() {
        let report = CaffeineAnnualReportEngine.summarize(
            records: [intake("2027-01-01T00:00:00Z")],
            year: 2027, now: date("2026-12-01T00:00:00Z"), calendar: calendar()
        )
        XCTAssertTrue(report.isEmpty)
        XCTAssertEqual(report.elapsedDayCount, 0)
        XCTAssertEqual(report.unloggedDayCount, 0)
        XCTAssertTrue(report.months.allSatisfy(\.isFuture))
    }

    func testFavouriteUsesRecordCountNotDoseAndKeepsDrinkIdentity() {
        let report = CaffeineAnnualReportEngine.summarize(
            records: [
                intake("2025-01-01T00:00:00Z", mg: 30, drink: "tea", name: "Tea"),
                intake("2025-02-01T00:00:00Z", mg: 35, drink: "tea", name: "お茶"),
                intake("2025-03-01T00:00:00Z", mg: 500, drink: "coffee", name: "Coffee"),
            ],
            year: 2025, now: date("2026-01-01T00:00:00Z"), calendar: calendar()
        )
        XCTAssertEqual(report.favouriteDrink?.drinkID, "tea")
        XCTAssertEqual(report.favouriteDrink?.recordCount, 2)
        XCTAssertEqual(report.favouriteDrink?.tiedDrinkCount, 1)
        XCTAssertEqual(report.estimatedTotalMg, 565)
        XCTAssertEqual(report.months.reduce(0) { $0 + $1.totalMg }, report.estimatedTotalMg)
        XCTAssertEqual(report.months.reduce(0) { $0 + $1.recordCount }, report.recordCount)
    }

    func testFavouriteTieIsExplicitAndDeterministicWhenRecordsReordered() {
        let records = [
            intake("2025-01-01T00:00:00Z", drink: "z", name: "Z"),
            intake("2025-02-01T00:00:00Z", drink: "a", name: "A"),
        ]
        let now = date("2026-01-01T00:00:00Z")
        let a = CaffeineAnnualReportEngine.summarize(records: records, year: 2025, now: now, calendar: calendar())
        let b = CaffeineAnnualReportEngine.summarize(records: records.reversed(), year: 2025, now: now, calendar: calendar())
        XCTAssertEqual(a, b)
        XCTAssertEqual(a.favouriteDrink?.drinkID, "a")
        XCTAssertEqual(a.favouriteDrink?.tiedDrinkCount, 2)
    }

    func testDayCountingIsCalendarBasedAcrossDaylightSavingTime() {
        let report = CaffeineAnnualReportEngine.summarize(
            records: [
                intake("2026-03-08T09:59:59Z"),
                intake("2026-03-08T10:00:00Z"),
                intake("2026-03-09T07:00:00Z"),
            ],
            year: 2026, now: date("2026-03-09T08:00:00Z"), calendar: calendar("America/Los_Angeles")
        )
        XCTAssertEqual(report.elapsedDayCount, 68)
        XCTAssertEqual(report.recordedDayCount, 2)
        XCTAssertEqual(report.unloggedDayCount, 66)
        XCTAssertEqual(report.timeZoneIdentifier, "America/Los_Angeles")
    }

    func testInvalidAmountsAreExplicitlyOmittedFromTotalButRecordsRemain() {
        let report = CaffeineAnnualReportEngine.summarize(
            records: [
                intake("2025-01-01T00:00:00Z", mg: 12.5),
                intake("2025-01-01T01:00:00Z", mg: 0),
                intake("2025-01-01T02:00:00Z", mg: -1),
                intake("2025-01-01T03:00:00Z", mg: .infinity),
                intake("2025-01-01T04:00:00Z", mg: .nan),
            ],
            year: 2025, now: date("2026-01-01T00:00:00Z"), calendar: calendar()
        )
        XCTAssertEqual(report.recordCount, 5)
        XCTAssertEqual(report.recordedDayCount, 1)
        XCTAssertEqual(report.invalidAmountCount, 3)
        XCTAssertEqual(report.estimatedTotalMg, 12.5)
        XCTAssertEqual(report.months[0].totalMg, 12.5)
    }

    func testAvailableYearsIncludeCurrentAndPastRecordsButNotFuture() {
        let years = CaffeineAnnualReportEngine.availableYears(
            records: [
                intake("2024-02-01T00:00:00Z"),
                intake("2024-03-01T00:00:00Z"),
                intake("2027-01-01T00:00:00Z"),
            ],
            now: date("2026-01-01T00:00:00Z"), calendar: calendar()
        )
        XCTAssertEqual(years, [2026, 2024])
    }

    func testNonGregorianDeviceCalendarStillProducesJanuaryToDecember() {
        var buddhist = Calendar(identifier: .buddhist)
        buddhist.timeZone = TimeZone(identifier: "Asia/Tokyo")!
        let report = CaffeineAnnualReportEngine.summarize(
            records: [intake("2026-01-01T00:00:00Z")],
            year: 2026, now: date("2026-01-02T00:00:00Z"), calendar: buddhist
        )
        XCTAssertEqual(report.startDate, date("2025-12-31T15:00:00Z"))
        XCTAssertEqual(report.elapsedDayCount, 2)
        XCTAssertEqual(report.recordCount, 1)
        XCTAssertEqual(CaffeineAnnualReportEngine.availableYears(records: [], now: date("2026-01-01T00:00:00Z"), calendar: buddhist), [2026])
    }
}
