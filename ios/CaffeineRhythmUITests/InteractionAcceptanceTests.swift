import XCTest

/// Independent acceptance harness. Uses real XCUI coordinate taps, never calls app logic.
/// Only the storage suite is isolated on first launch. The app starts with its normal defaults.
@MainActor
final class InteractionAcceptanceTests: XCTestCase {
    private let app = XCUIApplication()
    private let recentA = "11111111-1111-4111-8111-111111111111"
    private let recentB = "22222222-2222-4222-8222-222222222222"
    private let locked = "33333333-3333-4333-8333-333333333333"
    private var launchStartedAt = Date()

    private struct ExpectedIntake {
        let dose: Double
        let takenAt: Date
    }

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    private func launch(reset: Bool = true, history: Bool = false) {
        app.launchArguments = ["-qa-interactions", "-AppleLanguages", "(zh-Hans)", "-AppleLocale", "zh_CN"]
        if reset { app.launchArguments.append("-qa-interactions-reset") }
        if history { app.launchArguments += ["-qa-interactions-history", "-qa-open-history"] }
        launchStartedAt = Date()
        app.launch()
        XCTAssertTrue((history ? element("history.row.\(recentA)") : element("today.recordCup")).waitForExistence(timeout: 15))
    }

    private func element(_ id: String) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: id).firstMatch
    }

    func testFreshLaunchChinese() {
        verifyFreshLaunch(language: "zh-Hans", locale: "zh_CN", action: "选择一杯", guidance: "健康成年人")
    }

    func testFreshLaunchJapanese() {
        verifyFreshLaunch(language: "ja", locale: "ja_JP", action: "飲み物を選ぶ", guidance: "健康な成人")
    }

    func testFreshLaunchEnglish() {
        verifyFreshLaunch(language: "en", locale: "en_US", action: "Choose a drink", guidance: "healthy adults")
    }

    private func verifyFreshLaunch(language: String, locale: String, action: String, guidance: String) {
        app.launchArguments = [
            "-qa-interactions", "-qa-interactions-reset",
            "-AppleLanguages", "(\(language))", "-AppleLocale", locale,
            "-caffeine-rhythm.ios.localization-preference", "system",
        ]
        app.launch()
        let primary = element("today.recordCup")
        XCTAssertTrue(primary.waitForExistence(timeout: 15))
        XCTAssertEqual(primary.label, action)
        XCTAssertEqual(app.tabBars.buttons.count, 4)
        XCTAssertEqual(numbers(in: accessibleText(element("today.recordedTotal"))), [0, 400])
        XCTAssertTrue(element("today.generalReference").label.contains(guidance))
        XCTAssertFalse(element("today.bedtimeForecast").exists)
        capture("\(language)-fresh-home")

        tap(primary)
        XCTAssertTrue(element("drinkPicker.list").waitForExistence(timeout: 3))
        let drink = element("drinkPicker.drink.quick.estimate-common-brewed-coffee-s")
        scrollTo(drink)
        tap(drink)
        assertGone(element("drinkPicker.list"))
        let forecast = element("today.bedtimeForecast")
        XCTAssertTrue(forecast.waitForExistence(timeout: 3))
        XCTAssertTrue(forecast.label.contains(guidance), "Preview must not assume a personal baseline: \(forecast.label)")
        capture("\(language)-general-estimate")
        tap(primary)
        XCTAssertTrue(element("today.recordedTotal").waitForExistence(timeout: 3))
        XCTAssertEqual(numbers(in: accessibleText(element("today.recordedTotal"))), [120, 400])
        app.terminate()

        app.launchArguments.removeAll { $0 == "-qa-interactions-reset" }
        app.launch()
        XCTAssertTrue(primary.waitForExistence(timeout: 15))
        XCTAssertEqual(numbers(in: accessibleText(element("today.recordedTotal"))), [120, 400])
        tap(element("today.profile"))
        XCTAssertTrue(element("profile.age").waitForExistence(timeout: 5))
        XCTAssertTrue(element("profile.weight").exists)
        XCTAssertTrue(element("profile.age").isEnabled)
        XCTAssertTrue(element("profile.weight").isEnabled)
        capture("\(language)-optional-profile")
    }

    private func capture(_ title: String) {
        let screenshot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        screenshot.name = title
        screenshot.lifetime = .keepAlways
        add(screenshot)
        let hierarchy = XCTAttachment(string: app.debugDescription)
        hierarchy.name = "\(title)-hierarchy"
        hierarchy.lifetime = .keepAlways
        add(hierarchy)
    }

    private func tap(_ target: XCUIElement, x: CGFloat = 0.5, y: CGFloat = 0.5) {
        XCTAssertTrue(target.waitForExistence(timeout: 5))
        XCTAssertTrue(target.isHittable, "Target not hittable: \(target.identifier)")
        let point = target.coordinate(withNormalizedOffset: CGVector(dx: x, dy: y))
        let log = XCTAttachment(string: "Coordinate tap \(target.identifier): frame=\(target.frame), normalized=(\(x),\(y)), screen=\(point.screenPoint)")
        log.name = "coordinate-\(target.identifier)-\(x)-\(y)"
        log.lifetime = .keepAlways
        add(log)
        point.tap()
    }

    private func assertGone(_ target: XCUIElement, timeout: TimeInterval = 3) {
        XCTAssertTrue(target.waitForNonExistence(timeout: timeout), "Expected element removed: \(target.identifier)")
    }

    private func accessibleText(_ target: XCUIElement) -> String {
        let value = target.value as? String ?? ""
        return value.isEmpty ? target.label : value
    }

    private func numbers(in value: String) -> [Double] {
        let regex = try! NSRegularExpression(pattern: #"[0-9]+(?:\.[0-9]+)?"#)
        let text = value as NSString
        return regex.matches(in: value, range: NSRange(location: 0, length: text.length))
            .compactMap { Double(text.substring(with: $0.range)) }
    }

    private func mgValues(in value: String) -> [Double] {
        let regex = try! NSRegularExpression(pattern: #"([0-9]+(?:\.[0-9]+)?)\s*mg"#)
        let text = value as NSString
        return regex.matches(in: value, range: NSRange(location: 0, length: text.length))
            .compactMap { Double(text.substring(with: $0.range(at: 1))) }
    }

    private func expectedResidual(_ records: [ExpectedIntake], at date: Date, halfLife: Double = 4) -> Double {
        records.reduce(0) { sum, record in
            sum + record.dose * pow(0.5, max(0, date.timeIntervalSince(record.takenAt)) / (3_600 * halfLife))
        }
    }

    private func bedtime(after date: Date) -> Date {
        Calendar.current.nextDate(after: date, matching: DateComponents(hour: 23, minute: 0), matchingPolicy: .nextTime)!
    }

    private func clockText(in chartText: String) -> String {
        chartText.components(separatedBy: "。").first ?? ""
    }

    private func assertChartClockFresh(event: String) {
        let observed = Date()
        let chartClock = clockText(in: accessibleText(element("today.retentionChart")))
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "HH:mm"
        // The query may straddle a minute boundary, so accept this minute or
        // the immediately preceding instant, never an entire stale minute.
        let expected = [observed, observed.addingTimeInterval(-3)].map { formatter.string(from: $0) }
        XCTAssertTrue(expected.contains { chartClock.contains($0) }, "\(event): chart evaluation time must be current; actual \(chartClock), expected one of \(expected)")
    }

    private func assertRealChartTouch(_ records: [ExpectedIntake]) {
        let chart = element("today.retentionChart")
        if chart.frame.maxY > element("today.recordCup").frame.minY {
            // Use a coordinate explicitly inside the visible plot. A generic
            // ScrollView.swipeUp may start in its offscreen accessibility frame.
            let scrollFrame = app.scrollViews.firstMatch.frame
            let beforeChartFrame = chart.frame
            let origin = app.coordinate(withNormalizedOffset: .zero)
            let startY = min(beforeChartFrame.maxY, element("today.recordCup").frame.minY) - 16
            let endY = max(scrollFrame.minY + 30, beforeChartFrame.minY - 60)
            XCTAssertGreaterThan(startY, beforeChartFrame.minY, "Drag must begin inside the visible graph")
            origin.withOffset(CGVector(dx: beforeChartFrame.midX, dy: startY))
                .press(forDuration: 0, thenDragTo: origin.withOffset(CGVector(dx: beforeChartFrame.midX, dy: endY)))
            XCTAssertLessThan(chart.frame.minY, beforeChartFrame.minY - 20, "A real vertical drag beginning inside the graph must scroll the page")
        }
        XCTAssertLessThanOrEqual(chart.frame.maxY, element("today.recordCup").frame.minY, "The full actual plot must be reachable by scrolling on a small screen")
        // A real touch inside the plotted future portion, not a model API call.
        tap(chart, x: 0.60, y: 0.50)
        let tapped = assertSelectedChartReading(records, event: "recorded-second-cup-real-curve-touch")
        let beforeHorizontal = chart.frame
        chart.coordinate(withNormalizedOffset: CGVector(dx: 0.20, dy: 0.50))
            .press(forDuration: 0, thenDragTo: chart.coordinate(withNormalizedOffset: CGVector(dx: 0.75, dy: 0.50)))
        XCTAssertEqual(chart.frame.minY, beforeHorizontal.minY, accuracy: 1, "Horizontal point inspection must not move the page vertically")
        let dragged = assertSelectedChartReading(records, event: "recorded-second-cup-real-horizontal-drag")
        XCTAssertNotEqual(dragged, tapped, "Horizontal drag must select a different real curve point")
    }

    @discardableResult
    private func assertSelectedChartReading(_ records: [ExpectedIntake], event: String) -> String {
        let chartText = accessibleText(element("today.retentionChart"))
        XCTAssertTrue(chartText.contains("所选时间"), "Touching the actual curve must expose a selected-point estimate: \(chartText)")
        let selectedText = chartText.components(separatedBy: "所选时间").last ?? ""
        let selected = numbers(in: selectedText)
        XCTAssertGreaterThanOrEqual(selected.count, 5, "Selected point must include HH:mm and typical/fast/slow values: \(chartText)")
        if selected.count >= 5 {
            // The UI exposes a whole minute. Its midpoint bounds unknown
            // seconds to ±30; at this future point that is below 1 mg after
            // rounding for these known 180+120 mg doses.
            var date = Calendar.current.date(bySettingHour: Int(selected[0]), minute: Int(selected[1]), second: 30, of: Date())!
            if date < records[0].takenAt { date = Calendar.current.date(byAdding: .day, value: 1, to: date)! }
            XCTAssertEqual(selected[2], expectedResidual(records, at: date), accuracy: 1, "Selected actual curve must include both cups: \(selectedText)")
            XCTAssertEqual(selected[3], expectedResidual(records, at: date, halfLife: 2), accuracy: 1, "Selected fast curve must include both cups: \(selectedText)")
            XCTAssertEqual(selected[4], expectedResidual(records, at: date, halfLife: 8), accuracy: 1, "Selected slow curve must include both cups: \(selectedText)")
        }
        capture(event)
        return selectedText
    }

    private func historyFixture() -> [ExpectedIntake] {
        [
            ExpectedIntake(dose: 75, takenAt: launchStartedAt.addingTimeInterval(-600)),
            ExpectedIntake(dose: 34, takenAt: launchStartedAt.addingTimeInterval(-1_200)),
            ExpectedIntake(dose: 47, takenAt: launchStartedAt.addingTimeInterval(-7_200)),
        ]
    }

    @discardableResult
    private func recordSelectedCup(dose: Double) -> ExpectedIntake {
        tap(element("today.recordCup"))
        return ExpectedIntake(dose: dose, takenAt: Date())
    }

    /// The first accessibility snapshot after an action must contain the new
    /// values. No polling, tab switching, relaunch, or timer wait is allowed.
    private func assertCurrentState(_ records: [ExpectedIntake], total: Double, event: String) {
        let observationStarted = Date()
        let remainingElement = element("today.currentRemaining")
        let rangeElement = element("today.currentRange")
        let totalElement = element("today.recordedTotal")
        let chart = element("today.retentionChart")
        let primary = element("today.recordCup")
        XCTAssertTrue(primary.isHittable, "\(event): primary action must remain tappable after recording")
        XCTAssertLessThanOrEqual(primary.frame.maxY, app.tabBars.firstMatch.frame.minY + 1, "\(event): the whole primary button must remain above the floating tab bar, not be obscured by it")
        XCTAssertTrue(remainingElement.exists, "\(event): current residual must be observable on Today")
        XCTAssertTrue(totalElement.exists, "\(event): recorded total must be observable on Today")
        XCTAssertTrue(rangeElement.exists, "\(event): current fast/slow range must be observable on Today")
        let remainingText = accessibleText(remainingElement)
        let rangeText = accessibleText(rangeElement)
        let totalText = accessibleText(totalElement)
        let remaining = numbers(in: remainingText).first ?? -1
        let actualTotal = numbers(in: totalText).first ?? -1
        let expected = expectedResidual(records, at: observationStarted)
        XCTAssertEqual(remaining, expected, accuracy: 2, "\(event): current residual \(remainingText), expected \(expected)")
        let rangeNumbers = numbers(in: rangeText)
        XCTAssertGreaterThanOrEqual(rangeNumbers.count, 2, "\(event): current range must contain actual fast and slow estimates: \(rangeText)")
        if rangeNumbers.count >= 2 {
            XCTAssertEqual(rangeNumbers[0], expectedResidual(records, at: observationStarted, halfLife: 2), accuracy: 2, "\(event): current fast estimate \(rangeText)")
            XCTAssertEqual(rangeNumbers[1], expectedResidual(records, at: observationStarted, halfLife: 8), accuracy: 2, "\(event): current slow estimate \(rangeText)")
        }
        XCTAssertEqual(actualTotal, total, accuracy: 0.1, "\(event): total \(totalText)")
        XCTAssertTrue(chart.exists, "\(event): the actual recorded caffeine curve must appear immediately")
        let chartText = accessibleText(chart)
        let currentChart = mgValues(in: chartText).first ?? -1
        XCTAssertEqual(currentChart, expected, accuracy: 2, "\(event): actual chart must include all recorded caffeine: \(chartText)")
        let bedtimeText = chartText.components(separatedBy: "睡前预计剩余").last ?? ""
        XCTAssertTrue(chartText.contains("睡前预计剩余"), "\(event): the chart must expose its actual bedtime estimate, not just the 50 mg reference: \(chartText)")
        let bedtimeNumbers = numbers(in: bedtimeText)
        XCTAssertGreaterThanOrEqual(bedtimeNumbers.count, 3, "\(event): bedtime must have typical, fast, and slow estimates: \(chartText)")
        let plannedBedtime = bedtime(after: observationStarted)
        if bedtimeNumbers.count >= 3 {
            XCTAssertEqual(bedtimeNumbers[0], expectedResidual(records, at: plannedBedtime), accuracy: 2, "\(event): recorded bedtime typical estimate: \(chartText)")
            XCTAssertEqual(bedtimeNumbers[1], expectedResidual(records, at: plannedBedtime, halfLife: 2), accuracy: 2, "\(event): recorded bedtime fast estimate: \(chartText)")
            XCTAssertEqual(bedtimeNumbers[2], expectedResidual(records, at: plannedBedtime, halfLife: 8), accuracy: 2, "\(event): recorded bedtime slow estimate: \(chartText)")
        }
        XCTAssertLessThan(Date().timeIntervalSince(observationStarted), 10, "\(event): assertions must not wait for the 60-second timer")
        let evidence = XCTAttachment(string: "event=\(event)\nobservedAt=\(observationStarted)\nexpectedCurrent=\(expected)\nexpectedCurrentFast=\(expectedResidual(records, at: observationStarted, halfLife: 2))\nexpectedCurrentSlow=\(expectedResidual(records, at: observationStarted, halfLife: 8))\nexpectedBedtimeTypical=\(expectedResidual(records, at: plannedBedtime))\nexpectedBedtimeFast=\(expectedResidual(records, at: plannedBedtime, halfLife: 2))\nexpectedBedtimeSlow=\(expectedResidual(records, at: plannedBedtime, halfLife: 8))\nremaining=\(remainingText)\ncurrentRange=\(rangeText)\ntotal=\(totalText)\nchart=\(chartText)")
        evidence.name = "\(event)-numerical-values"
        evidence.lifetime = .keepAlways
        add(evidence)
        capture(event)
    }

    private func openPicker() {
        tap(element("today.selectedDrink"))
        XCTAssertTrue(element("drinkPicker.list").waitForExistence(timeout: 3))
    }

    private func scrollTo(_ target: XCUIElement) {
        for _ in 0..<18 {
            if target.exists && target.isHittable { return }
            scrollPickerDown()
        }
        XCTFail("Picker item could not be reached: \(target.identifier)")
    }

    private func scrollPickerDown() {
        let listFrame = element("drinkPicker.list").frame
        let keyboard = app.keyboards.firstMatch
        let bottom = keyboard.exists ? min(listFrame.maxY, keyboard.frame.minY - 12) : listFrame.maxY
        let top = max(listFrame.minY, app.navigationBars.firstMatch.frame.maxY)
        let visibleHeight = bottom - top
        XCTAssertGreaterThan(visibleHeight, 60, "Chooser must have a visible scrolling area")
        // Start inside visible content and in the inset margin, away from both
        // the keyboard and a focused custom field's caret.
        let origin = app.coordinate(withNormalizedOffset: .zero)
        let scrollX = listFrame.minX + 8
        let start = origin.withOffset(CGVector(dx: scrollX, dy: top + visibleHeight * 0.85))
        let end = origin.withOffset(CGVector(dx: scrollX, dy: top + visibleHeight * 0.25))
        start.press(forDuration: 0, thenDragTo: end)
    }

    private func choose(_ id: String, expectedName: String, expectedDose: String, x: CGFloat = 0.5) -> String {
        let target = element("drinkPicker.drink.\(id)")
        scrollTo(target)
        tap(target, x: x)
        assertGone(element("drinkPicker.list"))
        let chosen = element("today.selectedDrink")
        XCTAssertTrue(chosen.waitForExistence(timeout: 3))
        let value = chosen.value as? String ?? ""
        XCTAssertTrue(value.contains(expectedName), "Expected \(expectedName), actual \(value)")
        XCTAssertTrue(value.contains(expectedDose), "Expected dose \(expectedDose), actual \(value)")
        let forecast = element("today.bedtimeForecast")
        XCTAssertTrue(forecast.waitForExistence(timeout: 3), "Forecast must update on picker dismissal, without changing tabs or relaunching")
        let forecastValue = forecast.value as? String ?? forecast.label
        XCTAssertTrue(forecastValue.contains("mg"), "Expected visible residual forecast, actual \(forecastValue)")
        return forecastValue
    }

    private func dismissPicker() {
        // Drag the actual sheet's navigation bar toward the bottom; no synthetic dismiss.
        let titleBar = app.navigationBars.firstMatch
        let start = titleBar.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
        let end = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.96))
        start.press(forDuration: 0.1, thenDragTo: end)
        assertGone(element("drinkPicker.list"))
    }

    func testEmptyPrimaryButtonLeftCenterRightAndCancel() {
        launch()
        for (index, x) in [CGFloat(0.08), 0.5, 0.92].enumerated() {
            XCTAssertFalse(element("today.bedtimeForecast").exists)
            tap(element("today.recordCup"), x: x)
            XCTAssertTrue(element("drinkPicker.list").waitForExistence(timeout: 3))
            capture("empty-primary-\(index)-opened")
            dismissPicker()
            XCTAssertTrue((element("today.selectedDrink").value as? String ?? "").contains("先选择饮品"))
            XCTAssertFalse(element("today.bedtimeForecast").exists)
            capture("empty-primary-\(index)-cancelled-clean")
        }
    }

    func testSelectedPrimaryButtonLeftCenterRightRecordsExactlyOne() {
        for (index, x) in [CGFloat(0.08), 0.5, 0.92].enumerated() {
            launch()
            openPicker()
            _ = choose("quick.estimate-common-brewed-coffee-m", expectedName: "普通咖啡", expectedDose: "180 mg")
            capture("selected-primary-\(index)-before")
            tap(element("today.recordCup"), x: x)
            XCTAssertTrue((element("today.selectedDrink").value as? String ?? "").contains("先选择饮品"))
            XCTAssertFalse(element("today.bedtimeForecast").exists)
            tap(app.tabBars.buttons["记录"])
            let rows = app.descendants(matching: .any).matching(NSPredicate(format: "identifier BEGINSWITH 'history.row.'"))
            XCTAssertEqual(rows.count, 1, "One coordinate tap must add exactly one record")
            XCTAssertTrue(app.staticTexts.containing(NSPredicate(format: "label CONTAINS '180 mg'")).firstMatch.exists)
            capture("selected-primary-\(index)-recorded-once")
            app.terminate()
        }
    }

    func testSelectionSizesPackagedCustomAndCancelUpdateImmediately() {
        launch()
        openPicker()
        let small = choose("quick.estimate-common-brewed-coffee-s", expectedName: "普通咖啡", expectedDose: "120 mg", x: 0.10)
        capture("selection-standard-small-120")
        openPicker()
        let large = choose("quick.estimate-common-brewed-coffee-l", expectedName: "普通咖啡", expectedDose: "240 mg", x: 0.85)
        XCTAssertNotEqual(small, large, "Changing cup size must immediately change forecast")
        capture("selection-standard-large-240")
        openPicker()
        let packaged = choose("common.estimate-generic-cola-can-bottle-350", expectedName: "可乐", expectedDose: "35 mg", x: 0.92)
        XCTAssertNotEqual(large, packaged)
        capture("selection-packaged-35")
        let selectionBeforeCancel = element("today.selectedDrink").value as? String
        openPicker()
        dismissPicker()
        XCTAssertEqual(element("today.selectedDrink").value as? String, selectionBeforeCancel)
        XCTAssertEqual(element("today.bedtimeForecast").value as? String, packaged)
        capture("selection-cancel-preserves-committed-preview")
        openPicker()
        let nameField = element("drinkPicker.customName")
        scrollTo(nameField)
        tap(nameField)
        nameField.typeText("QA Custom 123")
        let doseField = element("drinkPicker.customCaffeine")
        scrollTo(doseField)
        tap(doseField)
        doseField.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: 6) + "123")
        let save = element("drinkPicker.saveCustom")
        scrollTo(save)
        tap(save)
        assertGone(element("drinkPicker.list"))
        let selectedValue = element("today.selectedDrink").value as? String ?? ""
        XCTAssertTrue(selectedValue.contains("QA Custom 123"))
        XCTAssertTrue(selectedValue.contains("123 mg"))
        XCTAssertTrue(element("today.bedtimeForecast").waitForExistence(timeout: 3))
        XCTAssertNotEqual(element("today.bedtimeForecast").value as? String, packaged)
        capture("selection-custom-123-immediate")
        // The chooser must highlight the same saved custom item on reopening.
        openPicker()
        let saved = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH 'drinkPicker.drink.custom.'")).firstMatch
        XCTAssertTrue(saved.waitForExistence(timeout: 3))
        XCTAssertTrue(saved.isSelected)
        tap(saved)
        assertGone(element("drinkPicker.list"))
        XCTAssertEqual(element("today.selectedDrink").value as? String, selectedValue)
        tap(app.buttons["取消，不喝这杯"])
        XCTAssertTrue((element("today.selectedDrink").value as? String ?? "").contains("先选择饮品"))
        XCTAssertFalse(element("today.bedtimeForecast").exists)
        capture("selection-decline-clears-preview-and-dose")
    }

    func testVisibleDeleteCorrectRecordUndoSwipeAndLockedPersistence() {
        launch(history: true)
        let rowA = element("history.row.\(recentA)")
        let rowB = element("history.row.\(recentB)")
        let rowLocked = element("history.row.\(locked)")
        let beforeA = rowA.staticTexts.allElementsBoundByIndex.map(\.label)
        let beforeB = rowB.staticTexts.allElementsBoundByIndex.map(\.label)
        let beforeLocked = rowLocked.staticTexts.allElementsBoundByIndex.map(\.label)
        let seeded = historyFixture()
        capture("history-fixture-three-records")
        tap(element("history.delete.\(recentB)"))
        XCTAssertTrue(app.alerts.firstMatch.exists || app.sheets.firstMatch.exists)
        let confirmationText = app.alerts.firstMatch.staticTexts.allElementsBoundByIndex.map(\.label).joined(separator: " ")
        XCTAssertTrue(confirmationText.contains("QA Recent B"), "Confirmation must identify the intended record: \(confirmationText)")
        XCTAssertTrue(confirmationText.contains("34 mg"), "Confirmation must identify the intended dose: \(confirmationText)")
        capture("history-visible-delete-confirmation-before-mutation")
        tap(element("history.cancelDelete"))
        XCTAssertEqual(rowA.staticTexts.allElementsBoundByIndex.map(\.label), beforeA)
        XCTAssertEqual(rowB.staticTexts.allElementsBoundByIndex.map(\.label), beforeB)
        XCTAssertEqual(rowLocked.staticTexts.allElementsBoundByIndex.map(\.label), beforeLocked)
        capture("history-cancel-keeps-exact-records")
        tap(element("history.delete.\(recentB)"))
        tap(element("history.confirmDelete"))
        assertGone(rowB)
        XCTAssertTrue(rowA.exists)
        XCTAssertTrue(rowLocked.exists)
        capture("history-visible-text-deleted-only-B")
        tap(app.tabBars.buttons["今天"])
        assertCurrentState([seeded[0], seeded[2]], total: 122, event: "history-delete-B-immediate-values")
        tap(app.tabBars.buttons["记录"])
        tap(element("history.undo"))
        XCTAssertTrue(rowB.waitForExistence(timeout: 3))
        XCTAssertEqual(rowB.staticTexts.allElementsBoundByIndex.map(\.label), beforeB)
        XCTAssertEqual(rowA.staticTexts.allElementsBoundByIndex.map(\.label), beforeA)
        capture("history-undo-restores-exact-B")
        tap(app.tabBars.buttons["今天"])
        assertCurrentState(seeded, total: 156, event: "history-undo-B-immediate-values")
        tap(app.tabBars.buttons["记录"])
        rowA.swipeLeft()
        let swipeDelete = element("history.swipeDelete.\(recentA)")
        if !app.alerts.firstMatch.exists && !app.sheets.firstMatch.exists { tap(swipeDelete) }
        XCTAssertTrue(app.alerts.firstMatch.exists || app.sheets.firstMatch.exists)
        capture("history-swipe-delete-confirmation-before-mutation")
        tap(element("history.cancelDelete"))
        XCTAssertEqual(rowA.staticTexts.allElementsBoundByIndex.map(\.label), beforeA)
        rowA.swipeLeft()
        if !app.alerts.firstMatch.exists && !app.sheets.firstMatch.exists { tap(swipeDelete) }
        tap(element("history.confirmDelete"))
        assertGone(rowA)
        XCTAssertTrue(rowB.exists)
        capture("history-swipe-deleted-only-A")
        tap(element("history.undo"))
        XCTAssertTrue(rowA.waitForExistence(timeout: 3))
        XCTAssertEqual(rowA.staticTexts.allElementsBoundByIndex.map(\.label), beforeA)
        XCTAssertFalse(element("history.delete.\(locked)").exists)
        tap(element("history.locked.\(locked)"))
        rowLocked.swipeLeft()
        XCTAssertFalse(element("history.swipeDelete.\(locked)").exists)
        XCTAssertTrue(rowLocked.exists)
        capture("history-locked-tap-and-swipe-cannot-delete")
        app.terminate()
        launch(reset: false, history: true)
        XCTAssertEqual(rowA.staticTexts.allElementsBoundByIndex.map(\.label), beforeA)
        XCTAssertEqual(rowB.staticTexts.allElementsBoundByIndex.map(\.label), beforeB)
        XCTAssertTrue(rowLocked.exists)
        capture("history-undo-data-survives-relaunch")
    }

    /// This failed on frozen Build 11. It now requires numerical updates for
    /// both actual additions, before navigating away from Today.
    func testRecordedCupImmediatelyUpdatesRemainingAndCurve() {
        launch()
        openPicker()
        _ = choose("quick.estimate-common-brewed-coffee-m", expectedName: "普通咖啡", expectedDose: "180 mg")
        let first = recordSelectedCup(dose: 180)
        assertCurrentState([first], total: 180, event: "recorded-first-cup-immediate")
        tap(element("today.recordCup"))
        XCTAssertTrue(element("drinkPicker.list").waitForExistence(timeout: 3), "After recording a cup, the bottom primary action must open the chooser, not switch tabs behind it")
        _ = choose("quick.estimate-common-brewed-coffee-s", expectedName: "普通咖啡", expectedDose: "120 mg")
        let second = recordSelectedCup(dose: 120)
        assertCurrentState([first, second], total: 300, event: "recorded-second-cup-immediate")
        assertRealChartTouch([first, second])
        tap(element("today.recordCup"))
        XCTAssertTrue(element("drinkPicker.list").waitForExistence(timeout: 3))
        let preview = choose("quick.estimate-common-brewed-coffee-s", expectedName: "普通咖啡", expectedDose: "120 mg")
        let previewRecords = [first, second, ExpectedIntake(dose: 120, takenAt: Date())]
        let expectedFast = expectedResidual(previewRecords, at: bedtime(after: Date()), halfLife: 2)
        let expectedSlow = expectedResidual(previewRecords, at: bedtime(after: Date()), halfLife: 8)
        let previewNumbers = numbers(in: preview)
        XCTAssertGreaterThanOrEqual(previewNumbers.count, 4, "Preview must include bedtime and residual range: \(preview)")
        XCTAssertEqual(previewNumbers[previewNumbers.count - 2], expectedFast, accuracy: 2, "Next-cup preview must retain both recorded cups: \(preview)")
        XCTAssertEqual(previewNumbers.last ?? -1, expectedSlow, accuracy: 2, "Next-cup preview must retain both recorded cups: \(preview)")
        capture("recorded-two-cups-next-preview-retains-existing-caffeine")
    }

    func testVisibleDeleteAsksBeforeChangingRecord() {
        launch(history: true)
        tap(element("history.delete.\(recentB)"))
        capture("delete-request-before-confirmation")
        XCTAssertTrue(element("history.row.\(recentB)").exists, "Requesting deletion must leave B intact until confirmation")
        XCTAssertTrue(app.alerts.firstMatch.exists || app.sheets.firstMatch.exists, "Visible delete must ask for confirmation")
    }

    func testChinaCatalogExactSampledSizesDosesAndGenericSection() {
        let expected: [(id: String, name: String, dose: Int, volume: Int)] = [
            ("estimate-nescafe-cn-instant-coffee-150", "雀巢速溶咖啡", 55, 150),
            ("official-red-bull-cn-250", "红牛 维生素功能饮料", 50, 250),
            ("estimate-cn-tea-oriental-leaf-jasmine-500", "东方树叶 茉莉花茶", 45, 500),
            ("estimate-cn-tea-suntory-oolong-500", "三得利 乌龙茶（无糖）", 69, 500),
            ("estimate-cn-tea-itoen-green-500", "伊藤园 原味绿茶", 59, 500),
            ("estimate-cn-tea-master-kong-jasmine-500", "康师傅 纯萃零糖茉莉花茶", 21, 500),
            ("estimate-cn-tea-vita-jasmine-500", "维他 无糖茉莉花茶", 67, 500),
            ("estimate-cn-tea-cestbon-green-430", "怡宝 佐味茶事绿茶", 70, 430),
            ("estimate-cn-tea-chun-cha-she-jasmine-480", "淳茶舍 茉莉花茶", 43, 480),
            ("estimate-cn-tea-rangcha-green-500", "让茶 高山绿茶（无糖）", 59, 500),
            ("official-libaojian-cn-original-100", "力保健 保健饮料", 20, 100),
            ("official-libaojian-cn-original-150", "力保健 保健饮料", 30, 150),
        ]
        launch()
        openPicker()
        var observed: [String: String] = [:]
        var sawGenericHeader = false
        var sawGenericCola = false
        var reachedEnd = false
        for page in 0..<24 {
            let rows = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH 'drinkPicker.drink.country.'"))
            for row in rows.allElementsBoundByIndex {
                observed[row.identifier.replacingOccurrences(of: "drinkPicker.drink.country.", with: "")] = row.label
            }
            sawGenericHeader = sawGenericHeader || app.staticTexts["通用瓶装与罐装"].exists
            let genericCola = element("drinkPicker.drink.common.estimate-generic-cola-can-bottle-350")
            if genericCola.exists {
                sawGenericCola = genericCola.label.contains("可乐") && genericCola.label.contains("35 mg")
            }
            if rows.allElementsBoundByIndex.contains(where: { $0.isHittable }) {
                capture("china-catalog-page-\(page)")
            }
            if element("drinkPicker.customName").exists && element("drinkPicker.customName").isHittable {
                reachedEnd = true
                break
            }
            scrollPickerDown()
        }
        XCTAssertTrue(reachedEnd, "Must inspect the full country section, not only the first visible rows")
        XCTAssertTrue(sawGenericHeader, "China expansion must retain the generic section")
        XCTAssertTrue(sawGenericCola, "China expansion must retain the existing generic 35 mg cola")
        XCTAssertEqual(Set(observed.keys), Set(expected.map(\.id)), "China picker must show exactly the 12 supported local SKUs and no Japanese-market/unsupported entries")
        for item in expected {
            let label = observed[item.id] ?? ""
            XCTAssertTrue(label.contains(item.name), "\(item.id): expected exact local flavor, actual \(label)")
            XCTAssertTrue(label.contains("\(item.volume) ml"), "\(item.id): expected sampled local bottle size, actual \(label)")
            XCTAssertTrue(label.contains("\(item.dose) mg"), "\(item.id): expected sourced dose, actual \(label)")
            if item.id.hasPrefix("estimate-cn-tea-") {
                XCTAssertTrue(label.contains("2023 年中国市场检测样本"), "\(item.id): dated measured sample must not appear as manufacturer fixed specification")
                XCTAssertTrue(label.contains("估算"))
            }
        }
        let inventory = XCTAttachment(string: observed.keys.sorted().map { "\($0): \(observed[$0] ?? "")" }.joined(separator: "\n"))
        inventory.name = "china-catalog-exact-inventory"
        inventory.lifetime = .keepAlways
        add(inventory)
        dismissPicker()
        openPicker()
        let tea = choose("country.estimate-cn-tea-oriental-leaf-jasmine-500", expectedName: "东方树叶 茉莉花茶", expectedDose: "45 mg")
        capture("china-oriental-leaf-500ml-45mg-selected")
        openPicker()
        let localEnergy = choose("country.official-libaojian-cn-original-150", expectedName: "力保健 保健饮料", expectedDose: "30 mg")
        XCTAssertNotEqual(tea, localEnergy, "Distinct researched doses must immediately produce distinct next-cup forecasts")
        capture("china-libaojian-150ml-30mg-selected")
    }

    func testOldCaffeineSurvivesBackgroundIdleAndNewRecord() {
        launch(history: true)
        let seeded = historyFixture()
        tap(app.tabBars.buttons["今天"])
        assertCurrentState(seeded, total: 156, event: "old-caffeine-before-idle")
        let beforeClock = clockText(in: accessibleText(element("today.retentionChart")))
        let backgroundStarted = Date()
        XCUIDevice.shared.press(.home)
        // Real background idle, not a forced fixture or clock manipulation.
        // XCTest's bounded wait stays interruptible to the supervising task.
        let backgroundWait = expectation(description: "Actual background idle beyond the periodic refresh interval")
        DispatchQueue.main.asyncAfter(deadline: .now() + 65) { backgroundWait.fulfill() }
        wait(for: [backgroundWait], timeout: 70)
        app.activate()
        XCTAssertGreaterThanOrEqual(Date().timeIntervalSince(backgroundStarted), 65)
        let afterClock = clockText(in: accessibleText(element("today.retentionChart")))
        XCTAssertNotEqual(afterClock, beforeClock, "After more than a minute backgrounded, the displayed chart evaluation minute must advance without navigation or relaunch")
        assertChartClockFresh(event: "foreground-without-navigation")
        assertCurrentState(seeded, total: 156, event: "old-caffeine-immediately-after-foreground")
        openPicker()
        _ = choose("quick.estimate-common-brewed-coffee-m", expectedName: "普通咖啡", expectedDose: "180 mg")
        let added = recordSelectedCup(dose: 180)
        assertCurrentState(seeded + [added], total: 336, event: "old-caffeine-plus-new-cup-after-foreground")
    }
}
