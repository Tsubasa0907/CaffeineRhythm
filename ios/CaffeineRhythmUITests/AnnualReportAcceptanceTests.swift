import XCTest
import Vision
import UIKit

/// Local annual report and privacy checks with synthetic simulator records.
/// Never selects a share destination.
@MainActor
final class AnnualReportAcceptanceTests: XCTestCase {
    private let app = XCUIApplication()

    override func setUpWithError() throws { continueAfterFailure = false }

    private func element(_ id: String) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: id).firstMatch
    }

    private func capture(_ title: String) {
        let screenshot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        screenshot.name = title
        screenshot.lifetime = .keepAlways
        add(screenshot)
        let hierarchy = XCTAttachment(string: app.debugDescription)
        hierarchy.name = title + "-hierarchy"
        hierarchy.lifetime = .keepAlways
        add(hierarchy)
    }

    private func launch(language: String, locale: String, history: Bool, preference: String = "system") {
        app.launchArguments = [
            "-qa-interactions", "-qa-interactions-reset",
            "-AppleLanguages", "(\(language))", "-AppleLocale", locale,
            "-caffeine-rhythm.ios.localization-preference", preference,
        ]
        if history { app.launchArguments.append("-qa-interactions-history") }
        app.launch()
        XCTAssertTrue(element("today.recordCup").waitForExistence(timeout: 15))
        XCTAssertEqual(app.tabBars.buttons.count, 4)
    }

    private func tap(_ target: XCUIElement) {
        XCTAssertTrue(target.waitForExistence(timeout: 5))
        XCTAssertTrue(target.isHittable, "Not hittable: \(target.identifier), \(target.label)")
        target.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
    }

    private func scrollTo(_ target: XCUIElement, maximum: Int = 14) {
        for _ in 0..<maximum {
            if fullyVisibleInContent(target) { return }
            let viewport = contentViewport
            XCTAssertGreaterThan(viewport.height, 80, "A real content area must remain above the keyboard and tab bar")
            let origin = app.coordinate(withNormalizedOffset: .zero)
            // Small, bidirectional steps prevent a partly visible tall row from
            // jumping above the viewport and disappearing from a lazy Form.
            let step = min(160, viewport.height * 0.35)
            let middleY = viewport.midY
            let top = origin.withOffset(CGVector(dx: viewport.midX, dy: middleY - step / 2))
            let bottom = origin.withOffset(CGVector(dx: viewport.midX, dy: middleY + step / 2))
            if target.exists && target.frame.minY < viewport.minY {
                top.press(forDuration: 0.05, thenDragTo: bottom)
            } else {
                bottom.press(forDuration: 0.05, thenDragTo: top)
            }
        }
        XCTAssertTrue(fullyVisibleInContent(target), "Cannot fully reveal target in the unobscured content area")
    }

    /// isHittable alone can be true for a control partially hidden by the floating tab bar.
    private func fullyVisibleInContent(_ target: XCUIElement) -> Bool {
        guard target.exists, !target.frame.isEmpty else { return false }
        return contentViewport.contains(target.frame)
    }

    private var contentViewport: CGRect {
        var frame = app.windows.firstMatch.frame.insetBy(dx: 1, dy: 12)
        if let bar = app.navigationBars.allElementsBoundByIndex.last(where: { $0.isHittable }) {
            let bottom = frame.maxY
            frame.origin.y = max(frame.minY, bar.frame.maxY)
            frame.size.height = max(0, bottom - frame.minY)
        }
        let tabs = app.tabBars.firstMatch
        if tabs.exists && tabs.isHittable {
            frame.size.height = max(0, min(frame.maxY, tabs.frame.minY) - frame.minY)
        }
        let keyboard = app.keyboards.firstMatch
        if keyboard.exists {
            frame.size.height = max(0, min(frame.maxY, keyboard.frame.minY) - frame.minY)
        }
        return frame
    }

    private struct AnnualLanguageCase {
        let language: String
        let locale: String
        let title: String
        let headline: String
        let boundary: String
        let legend: String
        let empty: String
        let emptyDetail: String
        let preview: String
        let imagePreview: String
        let share: String
        let singularRecord: String
        let future: String

        static let chinese = AnnualLanguageCase(
            language: "zh-Hans", locale: "zh_CN", title: "年度报告", headline: "我的咖啡因记录",
            boundary: "未记录不等于未摄入", legend: "1–12 月 · 0 = 无记录，– = 尚未到来",
            empty: "这一年还没有记录", emptyDetail: "不会用示例数据填充",
            preview: "生成分享图片", imagePreview: "图片预览", share: "分享图片",
            singularRecord: "记录 1 次", future: "尚未到来"
        )
        static let japanese = AnnualLanguageCase(
            language: "ja", locale: "ja_JP", title: "年間レポート", headline: "私のカフェイン記録",
            boundary: "摂取ゼロを意味しません", legend: "1〜12月 · 0 = 記録なし、– = これから",
            empty: "この年の記録はありません", emptyDetail: "サンプルデータは使用しません",
            preview: "共有画像を作成", imagePreview: "画像プレビュー", share: "画像を共有",
            singularRecord: "1 回記録", future: "これから"
        )
        static let english = AnnualLanguageCase(
            language: "en", locale: "en_US", title: "Annual report", headline: "My caffeine, recorded",
            boundary: "Unlogged days do not mean zero intake", legend: "Jan–Dec · 0 = no records, – = not yet",
            empty: "No records for this year", emptyDetail: "No sample data is added",
            preview: "Create share image", imagePreview: "Image preview", share: "Share image",
            singularRecord: "1 record", future: "not yet"
        )

        func monthLabel(_ month: Int, current: Int) -> String {
            let count = month == current ? 3 : 0
            switch language {
            case "zh-Hans": return "\(month) 月：" + (month > current ? future : "记录 \(count) 次")
            case "ja": return "\(month)月：" + (month > current ? future : "\(count) 回記録")
            default: return "Month \(month): " + (month > current ? future : "\(count) records")
            }
        }
    }

    func testSmallScreenChineseAnnualReportPixelsAndShare() throws {
        try verifySmallScreenAnnual(.chinese)
    }

    func testSmallScreenJapaneseAnnualReportPixelsAndShare() throws {
        try verifySmallScreenAnnual(.japanese)
    }

    func testSmallScreenEnglishAnnualReportPixelsAndShare() throws {
        try verifySmallScreenAnnual(.english)
    }

    func testSmallScreenJapaneseSystemExplicitEnglishAnnualReport() throws {
        try verifySmallScreenAnnual(.english, systemLanguage: "ja", systemLocale: "ja_JP", preference: "unitedStates")
    }

    func testSmallScreenChineseAnnualEmptyState() { verifySmallScreenEmpty(.chinese) }
    func testSmallScreenJapaneseAnnualEmptyState() { verifySmallScreenEmpty(.japanese) }
    func testSmallScreenEnglishAnnualEmptyState() { verifySmallScreenEmpty(.english) }

    private func openSmallScreenAnnual() {
        XCTAssertLessThanOrEqual(app.windows.firstMatch.frame.width, 390, "This acceptance case requires an actual <=390pt simulator viewport")
        tap(app.tabBars.buttons.element(boundBy: 1))
        // This entry is a navigation-toolbar button, not scroll content.
        XCTAssertTrue(app.windows.firstMatch.frame.contains(element("annualReport.open").frame))
        tap(element("annualReport.open"))
    }

    private func verifySmallScreenEmpty(_ copy: AnnualLanguageCase) {
        launch(language: copy.language, locale: copy.locale, history: false)
        openSmallScreenAnnual()
        XCTAssertTrue(element("annualReport.empty").waitForExistence(timeout: 5))
        XCTAssertFalse(element("annualReport.card").exists)
        let hierarchy = app.debugDescription
        XCTAssertTrue(hierarchy.contains(copy.empty))
        XCTAssertTrue(hierarchy.contains(copy.emptyDetail))
        XCTAssertTrue(app.navigationBars[copy.title].exists)
        scrollTo(element("annualReport.preview"))
        XCTAssertEqual(element("annualReport.preview").label, copy.preview)
        XCTAssertFalse(element("annualReport.preview").isEnabled)
        XCTAssertFalse(element("annualReport.generatedImage").exists)
        capture(copy.language + "-small-annual-empty")
    }

    private func verifySmallScreenAnnual(
        _ copy: AnnualLanguageCase,
        systemLanguage: String? = nil,
        systemLocale: String? = nil,
        preference: String = "system"
    ) throws {
        let evidenceName = copy.language + (preference == "system" ? "" : "-explicit-over-ja")
        launch(language: systemLanguage ?? copy.language, locale: systemLocale ?? copy.locale, history: true, preference: preference)
        openSmallScreenAnnual()
        XCTAssertTrue(element("annualReport.card").waitForExistence(timeout: 5))
        XCTAssertTrue(app.navigationBars[copy.title].exists)
        XCTAssertFalse(element("annualReport.empty").exists)
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .current
        let now = Date()
        let year = calendar.component(.year, from: now)
        let month = calendar.component(.month, from: now)
        capture(evidenceName + "-small-annual-before-content-assertions")
        let yearPicker = element("annualReport.year")
        let yearText = ([yearPicker.label, yearPicker.value as? String ?? ""]
            + yearPicker.descendants(matching: .staticText).allElementsBoundByIndex.map(\.label)).joined(separator: " ")
        XCTAssertTrue(yearText.contains(String(year)), "Year picker must display the Gregorian year, actual: \(yearText)")
        XCTAssertFalse(yearText.contains(year.formatted(.number.locale(Locale(identifier: "en_US")))), "Year must not acquire a thousands separator")
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: copy.locale)
        formatter.calendar = calendar
        formatter.timeZone = calendar.timeZone
        formatter.setLocalizedDateFormatFromTemplate("MMMd")
        let hierarchy = app.debugDescription
        for expected in [copy.headline, "156 mg", copy.boundary, copy.singularRecord, "QA Locked", formatter.string(from: now)] {
            XCTAssertTrue(hierarchy.contains(expected), "Missing expected report content: \(expected)")
        }
        for number in 1...12 {
            XCTAssertTrue(hierarchy.contains(copy.monthLabel(number, current: month)), "Month \(number) must have truthful localized 3/0/future content")
        }
        capture(evidenceName + "-small-annual-top")
        let legend = app.staticTexts[copy.legend].firstMatch
        scrollTo(legend)
        XCTAssertTrue(fullyVisibleInContent(legend))
        capture(evidenceName + "-small-annual-months-and-boundary")
        scrollTo(element("annualReport.preview"))
        XCTAssertEqual(element("annualReport.preview").label, copy.preview)
        tap(element("annualReport.preview"))
        let generated = element("annualReport.generatedImage")
        XCTAssertTrue(generated.waitForExistence(timeout: 8))
        XCTAssertTrue(app.navigationBars[copy.imagePreview].exists)
        capture(evidenceName + "-small-annual-image-top")
        var pixels = try recognizeVisibleImage(generated, language: copy.language, name: evidenceName + "-image-pixels-top")
        scrollTo(element("annualReport.share"))
        capture(evidenceName + "-small-annual-image-bottom")
        pixels += "\n" + (try recognizeVisibleImage(generated, language: copy.language, name: evidenceName + "-image-pixels-bottom"))
        // This inspects rendered image pixels, not the UIImage accessibility description.
        let normalizedPixels = normalizedOCR(pixels)
        for expected in ["156 mg", copy.headline, "QA Locked", String(year)] {
            XCTAssertTrue(normalizedPixels.contains(normalizedOCR(expected)), "Rendered image pixel OCR missing \(expected). Actual: \(pixels)")
        }
        XCTAssertEqual(element("annualReport.share").label, copy.share)
        tap(element("annualReport.share"))
        let nativeSheet = element("ActivityListView")
        XCTAssertTrue(nativeSheet.waitForExistence(timeout: 8), "The system activity-sheet container must actually open")
        capture(evidenceName + "-small-annual-native-sheet-no-send")
        // iOS 26.5 exposes these actual system actions as cells, not buttons.
        let nativeAction = nativeSheet.descendants(matching: .cell).matching(NSPredicate(format: "label IN %@", ["Copy", "Save Image", "拷贝", "复制", "存储图像", "储存图像", "コピー", "画像を保存"])).firstMatch
        XCTAssertTrue(nativeAction.waitForExistence(timeout: 8), "Native sheet must expose a real copy/save action; never choose it or a destination")
        app.terminate()
        app.launchArguments.removeAll { $0 == "-qa-interactions-reset" }
        app.launch()
        XCTAssertTrue(element("today.recordCup").waitForExistence(timeout: 15))
        openSmallScreenAnnual()
        XCTAssertTrue(element("annualReport.card").waitForExistence(timeout: 5))
        XCTAssertTrue(app.debugDescription.contains("156 mg"), "Preview/share-menu-only flow must preserve the exact synthetic sum after restart")
        capture(evidenceName + "-small-annual-persisted-after-restart")
    }

    private func normalizedOCR(_ value: String) -> String {
        value.lowercased().components(separatedBy: CharacterSet.alphanumerics.inverted).joined()
    }

    private func recognizeVisibleImage(_ target: XCUIElement, language: String, name: String) throws -> String {
        let screenshot = XCUIScreen.main.screenshot()
        let screen = try XCTUnwrap(screenshot.image.cgImage)
        let window = app.windows.firstMatch.frame
        let visible = target.frame.intersection(contentViewport)
        XCTAssertGreaterThan(visible.height, 30, "Generated image must have inspectable visible pixels")
        XCTAssertGreaterThan(visible.width, 100)
        let scaleX = CGFloat(screen.width) / window.width
        let scaleY = CGFloat(screen.height) / window.height
        let crop = CGRect(x: (visible.minX - window.minX) * scaleX, y: (visible.minY - window.minY) * scaleY,
                          width: visible.width * scaleX, height: visible.height * scaleY).integral
        let image = try XCTUnwrap(screen.cropping(to: crop))
        let pixels = XCTAttachment(image: UIImage(cgImage: image))
        pixels.name = name
        pixels.lifetime = .keepAlways
        add(pixels)
        let request = VNRecognizeTextRequest()
        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = false
        request.recognitionLanguages = language == "zh-Hans" ? ["zh-Hans", "en-US"] : language == "ja" ? ["ja-JP", "en-US"] : ["en-US"]
        try VNImageRequestHandler(cgImage: image).perform([request])
        let recognized = (request.results ?? []).compactMap { $0.topCandidates(1).first?.string }.joined(separator: "\n")
        let transcript = XCTAttachment(string: recognized)
        transcript.name = name + "-ocr"
        transcript.lifetime = .keepAlways
        add(transcript)
        return recognized
    }

    func testChineseReportAndLocalPrivacy() {
        verify(language: "zh-Hans", locale: "zh_CN", boundary: "未记录不等于未摄入", privacy: "个人资料和饮用记录仅保存在本机。")
    }

    func testJapaneseReportAndLocalPrivacy() {
        verify(language: "ja", locale: "ja_JP", boundary: "摂取ゼロを意味しません", privacy: "プロフィールと飲用記録はこの端末にのみ保存されます。")
    }

    func testEnglishReportAndLocalPrivacy() {
        verify(language: "en", locale: "en_US", boundary: "Unlogged days do not mean zero intake", privacy: "Your profile and drink records stay on this device.")
    }

    private func verify(language: String, locale: String, boundary: String, privacy: String) {
        launch(language: language, locale: locale, history: true)
        tap(app.tabBars.buttons.element(boundBy: 1))
        tap(element("annualReport.open"))
        XCTAssertTrue(element("annualReport.card").waitForExistence(timeout: 5))
        XCTAssertFalse(element("annualReport.empty").exists)
        let reportHierarchy = app.debugDescription
        XCTAssertTrue(reportHierarchy.contains("156 mg"), "Synthetic fixture 75 + 34 + 47 mg must total 156 mg")
        XCTAssertTrue(reportHierarchy.contains(boundary), "Report must not claim zero intake for missing records")
        capture(language + "-annual-report-recorded")
        scrollTo(element("annualReport.preview"))
        tap(element("annualReport.preview"))
        XCTAssertTrue(element("annualReport.generatedImage").waitForExistence(timeout: 8))
        scrollTo(element("annualReport.share"))
        capture(language + "-annual-image-preview")
        tap(element("annualReport.share"))
        let nativeAction = app.buttons.matching(NSPredicate(format: "label IN %@", ["Copy", "Save Image", "拷贝", "复制", "存储图像", "储存图像", "コピー", "画像を保存"])).firstMatch
        XCTAssertTrue(nativeAction.waitForExistence(timeout: 8), "Native image share sheet must expose a system action; never choose a destination")
        capture(language + "-annual-native-share-sheet")
        // Terminate without selecting any native activity: nothing is sent externally.
        // A relaunch also verifies that merely viewing/sharing did not mutate records.
        app.terminate()
        app.launchArguments.removeAll { $0 == "-qa-interactions-reset" }
        app.launch()
        XCTAssertTrue(element("today.recordCup").waitForExistence(timeout: 15))
        tap(app.tabBars.buttons.element(boundBy: 1))
        tap(element("annualReport.open"))
        XCTAssertTrue(element("annualReport.card").waitForExistence(timeout: 5))
        XCTAssertTrue(app.debugDescription.contains("156 mg"), "Viewing and preparing a share image must keep saved intake after restart")
        tap(element("annualReport.close"))
        tap(app.tabBars.buttons.element(boundBy: 3))
        scrollTo(element("profile.exportCSV"))
        XCTAssertTrue(element("profile.exportCSV").isEnabled)
        scrollTo(element("profile.privacy"))
        tap(element("profile.privacy"))
        XCTAssertTrue(element("privacy.localStorage").waitForExistence(timeout: 5))
        XCTAssertTrue(element("privacy.localStorage").label.contains(privacy))
        capture(language + "-local-privacy")
    }

    func testEmptyAnnualReportHasNoSyntheticResultOrShare() {
        launch(language: "en", locale: "en_US", history: false)
        tap(app.tabBars.buttons.element(boundBy: 1))
        tap(element("annualReport.open"))
        XCTAssertTrue(element("annualReport.empty").waitForExistence(timeout: 5))
        XCTAssertFalse(element("annualReport.card").exists)
        scrollTo(element("annualReport.preview"))
        XCTAssertFalse(element("annualReport.preview").isEnabled)
        capture("en-annual-empty-no-share")
    }
}
