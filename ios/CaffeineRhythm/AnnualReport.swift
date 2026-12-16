import Foundation
import SwiftUI
import UIKit

struct AnnualCaffeineMonth: Identifiable, Equatable {
    let month: Int
    let recordCount: Int
    let recordedDayCount: Int
    let totalMg: Double
    let isFuture: Bool

    var id: Int { month }
}

struct AnnualFavouriteDrink: Equatable {
    let drinkID: String
    let name: String
    let recordCount: Int
    let tiedDrinkCount: Int

    var displayName: String {
        DrinkPreset.allPresets.first(where: { $0.id == drinkID })?.localizedName ?? name
    }
}

/// A calendar-year snapshot of recorded intake, not a claim about unlogged consumption.
/// No profile or health-model inputs belong in this shareable summary.
struct CaffeineAnnualReport: Equatable {
    let year: Int
    let timeZoneIdentifier: String
    let startDate: Date
    let endDateExclusive: Date
    let asOfDate: Date
    let daysInYear: Int
    let elapsedDayCount: Int
    let recordCount: Int
    let recordedDayCount: Int
    let estimatedTotalMg: Double
    let invalidAmountCount: Int
    let favouriteDrink: AnnualFavouriteDrink?
    let months: [AnnualCaffeineMonth]

    var unloggedDayCount: Int { max(0, elapsedDayCount - recordedDayCount) }
    var isPartialYear: Bool { asOfDate < endDateExclusive }
    var isEmpty: Bool { recordCount == 0 }
}

enum CaffeineAnnualReportEngine {
    /// Reports always use January–December Gregorian years in the supplied local timezone.
    /// A device using a different display calendar must not silently change the report period.
    static func reportCalendar(timeZone: TimeZone = .current) -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        return calendar
    }

    static func availableYears(
        records: [CaffeineIntake],
        now: Date = .now,
        calendar: Calendar = .current
    ) -> [Int] {
        let calendar = reportCalendar(timeZone: calendar.timeZone)
        let currentYear = calendar.component(.year, from: now)
        let recordedYears = records.filter { $0.takenAt <= now }.map {
            calendar.component(.year, from: $0.takenAt)
        }
        return Set(recordedYears + [currentYear]).sorted(by: >)
    }

    static func summarize(
        records: [CaffeineIntake],
        year: Int,
        now: Date = .now,
        calendar: Calendar = .current
    ) -> CaffeineAnnualReport {
        let calendar = reportCalendar(timeZone: calendar.timeZone)
        // UI-supplied years come from real dates; supporting arbitrary future years also
        // keeps this pure function useful for boundary tests without manufacturing data.
        let start = calendar.date(from: DateComponents(year: year, month: 1, day: 1))!
        let end = calendar.date(byAdding: .year, value: 1, to: start)!
        let daysInYear = calendar.dateComponents([.day], from: start, to: end).day!
        let elapsedDays: Int
        if now < start {
            elapsedDays = 0
        } else if now >= end {
            elapsedDays = daysInYear
        } else {
            elapsedDays = calendar.dateComponents(
                [.day], from: start, to: calendar.startOfDay(for: now)
            ).day! + 1
        }

        let included = records.filter {
            $0.takenAt >= start && $0.takenAt < end && $0.takenAt <= now
        }
        let recordedDays = Set(included.map { calendar.startOfDay(for: $0.takenAt) })
        let invalidAmountCount = included.filter { !validAmount($0.caffeineMg) }.count
        let groupedMonths = Dictionary(grouping: included) {
            calendar.component(.month, from: $0.takenAt)
        }
        let months = (1...12).map { month in
            let monthRecords = groupedMonths[month] ?? []
            let monthStart = calendar.date(from: DateComponents(year: year, month: month, day: 1))!
            return AnnualCaffeineMonth(
                month: month,
                recordCount: monthRecords.count,
                recordedDayCount: Set(monthRecords.map { calendar.startOfDay(for: $0.takenAt) }).count,
                totalMg: total(monthRecords),
                isFuture: monthStart > now
            )
        }

        // Group by stable drink identity, never by its current translation or serving dose.
        let groupedDrinks = Dictionary(grouping: included, by: \.drinkID)
        let orderedDrinks = groupedDrinks.sorted {
            if $0.value.count != $1.value.count { return $0.value.count > $1.value.count }
            return $0.key < $1.key
        }
        let favourite = orderedDrinks.first.map { entry in
            let sample = entry.value.sorted {
                if $0.takenAt != $1.takenAt { return $0.takenAt < $1.takenAt }
                return $0.id.uuidString < $1.id.uuidString
            }.first!
            return AnnualFavouriteDrink(
                drinkID: entry.key,
                name: sample.name,
                recordCount: entry.value.count,
                tiedDrinkCount: orderedDrinks.filter { $0.value.count == entry.value.count }.count
            )
        }

        return CaffeineAnnualReport(
            year: year,
            timeZoneIdentifier: calendar.timeZone.identifier,
            startDate: start,
            endDateExclusive: end,
            asOfDate: now,
            daysInYear: daysInYear,
            elapsedDayCount: elapsedDays,
            recordCount: included.count,
            recordedDayCount: recordedDays.count,
            estimatedTotalMg: total(included),
            invalidAmountCount: invalidAmountCount,
            favouriteDrink: favourite,
            months: months
        )
    }

    private static func validAmount(_ amount: Double) -> Bool {
        amount.isFinite && amount >= 0
    }

    private static func total(_ records: [CaffeineIntake]) -> Double {
        records.reduce(0) { $0 + (validAmount($1.caffeineMg) ? $1.caffeineMg : 0) }
    }
}

/// Present as a sheet. The report owns its navigation, year choice and image preview.
struct AnnualReportView: View {
    let records: [CaffeineIntake]
    let theme: AppTheme
    let now: Date
    @Environment(\.dismiss) private var dismiss
    @State private var selectedYear: Int
    @State private var preparedShare: AnnualReportShareImage?
    @State private var renderFailed = false
    @State private var isRendering = false

    init(records: [CaffeineIntake], theme: AppTheme, now: Date = .now) {
        self.records = records
        self.theme = theme
        self.now = now
        let calendar = CaffeineAnnualReportEngine.reportCalendar()
        _selectedYear = State(initialValue: calendar.component(.year, from: now))
    }

    private var palette: AppPaletteTokens { theme.palette }
    private var copy: AnnualReportCopy { AnnualReportCopy() }
    private var summary: CaffeineAnnualReport {
        CaffeineAnnualReportEngine.summarize(records: records, year: selectedYear, now: now)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    HStack {
                        Text(copy.year).font(.headline)
                        Spacer()
                        Picker(copy.year, selection: $selectedYear) {
                            ForEach(CaffeineAnnualReportEngine.availableYears(records: records, now: now), id: \.self) { year in
                                Text(String(year)).tag(year)
                            }
                        }
                        .pickerStyle(.menu)
                        .accessibilityIdentifier("annualReport.year")
                    }

                    if summary.isEmpty {
                        ContentUnavailableView(
                            copy.emptyTitle,
                            systemImage: "calendar.badge.clock",
                            description: Text(copy.emptyDetail)
                        )
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 35)
                        .accessibilityIdentifier("annualReport.empty")
                    } else {
                        AnnualReportCard(summary: summary, palette: palette, copy: copy)
                            .accessibilityIdentifier("annualReport.card")
                    }

                    Text(copy.privacy)
                        .font(.footnote)
                        .foregroundStyle(palette.inkSoft)
                        .fixedSize(horizontal: false, vertical: true)

                    Button(action: prepareShare) {
                        HStack(spacing: 8) {
                            if isRendering { ProgressView() }
                            Image(systemName: "square.and.arrow.up")
                            Text(copy.previewImage).fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity, minHeight: 50)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(palette.actionInk)
                    .background(palette.accentAction, in: RoundedRectangle(cornerRadius: 16))
                    .disabled(summary.isEmpty || isRendering)
                    .opacity(summary.isEmpty ? 0.45 : 1)
                    .accessibilityIdentifier("annualReport.preview")
                }
                .padding(18)
                .frame(maxWidth: 540)
                .frame(maxWidth: .infinity)
            }
            .background(palette.canvas.ignoresSafeArea())
            .foregroundStyle(palette.ink)
            .navigationTitle(copy.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(copy.close) { dismiss() }
                        .accessibilityIdentifier("annualReport.close")
                }
            }
            .sheet(item: $preparedShare) { item in
                AnnualReportSharePreview(item: item, palette: palette, copy: copy)
            }
            .alert(copy.renderError, isPresented: $renderFailed) {
                Button(copy.ok, role: .cancel) {}
            } message: {
                Text(copy.renderErrorDetail)
            }
        }
        .tint(palette.accentDark)
    }

    @MainActor
    private func prepareShare() {
        guard !summary.isEmpty, !isRendering else { return }
        isRendering = true
        defer { isRendering = false }
        let snapshot = summary
        let renderer = ImageRenderer(content:
            AnnualReportCard(summary: snapshot, palette: palette, copy: copy)
                .frame(width: 360)
                .padding(18)
                .background(palette.canvas)
                .environment(\.colorScheme, .light)
        )
        renderer.scale = 3
        renderer.isOpaque = true
        guard let image = renderer.uiImage else {
            renderFailed = true
            return
        }
        preparedShare = AnnualReportShareImage(image: image)
    }
}

private struct AnnualReportCard: View {
    let summary: CaffeineAnnualReport
    let palette: AppPaletteTokens
    let copy: AnnualReportCopy

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            header
            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(copy.number(summary.recordedDayCount))
                        .font(.system(size: 64, weight: .bold, design: .rounded))
                        .foregroundStyle(palette.accentDark)
                    Text(copy.daysLogged(summary.recordedDayCount))
                        .font(.system(size: 17, weight: .semibold))
                        .fixedSize(horizontal: false, vertical: true)
                }
                Text(copy.coverage(summary))
                    .font(.system(size: 12))
                    .foregroundStyle(palette.inkSoft)
                    .fixedSize(horizontal: false, vertical: true)
            }

            HStack(alignment: .top, spacing: 16) {
                metric(copy.records, value: copy.number(summary.recordCount))
                Rectangle().fill(palette.line).frame(width: 1, height: 48)
                metric(copy.estimatedTotal, value: copy.amount(summary.estimatedTotalMg) + " mg")
            }

            if let favourite = summary.favouriteDrink {
                VStack(alignment: .leading, spacing: 7) {
                    Label(favourite.tiedDrinkCount > 1 ? copy.tiedFavourite : copy.favourite, systemImage: "cup.and.saucer")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(palette.inkSoft)
                    Text(favourite.displayName)
                        .font(.system(size: 21, weight: .semibold, design: .rounded))
                        .fixedSize(horizontal: false, vertical: true)
                    Text(copy.drinkCount(favourite.recordCount))
                        .font(.system(size: 12))
                        .foregroundStyle(palette.inkSoft)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(15)
                .background(palette.accentSoft, in: RoundedRectangle(cornerRadius: 17))
            }

            monthlyChart

            VStack(alignment: .leading, spacing: 8) {
                Text(copy.dataBoundary)
                if summary.invalidAmountCount > 0 {
                    Text(copy.invalidAmounts(summary.invalidAmountCount))
                }
                Text(copy.timeZone(summary.timeZoneIdentifier))
                HStack {
                    Text(copy.brand).fontWeight(.semibold)
                    Spacer()
                    Text(copy.title)
                }
                .padding(.top, 3)
            }
            .font(.system(size: 10))
            .foregroundStyle(palette.inkSoft)
            .fixedSize(horizontal: false, vertical: true)
        }
        .padding(22)
        .foregroundStyle(palette.ink)
        .background(palette.surface, in: RoundedRectangle(cornerRadius: 26))
        .overlay { RoundedRectangle(cornerRadius: 26).stroke(palette.line, lineWidth: 1) }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack {
                Text(String(summary.year))
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                Spacer()
                Image(systemName: "chart.bar.xaxis")
                    .font(.system(size: 26, weight: .light))
                    .foregroundStyle(palette.accentDark)
            }
            Text(copy.headline)
                .font(.system(size: 22, weight: .semibold, design: .rounded))
                .fixedSize(horizontal: false, vertical: true)
            Text(copy.period(summary))
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(palette.inkSoft)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func metric(_ title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.system(size: 11))
                .foregroundStyle(palette.inkSoft)
                .fixedSize(horizontal: false, vertical: true)
            Text(value)
                .font(.system(size: 22, weight: .semibold, design: .rounded))
                .minimumScaleFactor(0.65)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var monthlyChart: some View {
        let maximum = max(1, summary.months.map(\.recordCount).max() ?? 1)
        return VStack(alignment: .leading, spacing: 12) {
            Text(copy.monthly)
                .font(.system(size: 13, weight: .semibold))
            HStack(alignment: .bottom, spacing: 6) {
                ForEach(summary.months) { month in
                    VStack(spacing: 6) {
                        Text(month.isFuture ? "–" : copy.number(month.recordCount))
                            .font(.system(size: 9, weight: .medium, design: .rounded))
                            .lineLimit(1)
                            .minimumScaleFactor(0.55)
                            .foregroundStyle(palette.inkSoft)
                        RoundedRectangle(cornerRadius: 3)
                            .fill(month.isFuture ? palette.line.opacity(0.45) : palette.accent)
                            .frame(height: month.recordCount == 0 ? 3 : max(5, 70 * Double(month.recordCount) / Double(maximum)))
                            .frame(height: 70, alignment: .bottom)
                        Text(String(month.month))
                            .font(.system(size: 10, weight: .medium, design: .rounded))
                            .foregroundStyle(palette.inkSoft)
                    }
                    .frame(maxWidth: .infinity)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(copy.monthDescription(month))
                }
            }
            Text(copy.monthLegend)
                .font(.system(size: 10))
                .foregroundStyle(palette.inkSoft)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

private struct AnnualReportShareImage: Identifiable {
    let id = UUID()
    let image: UIImage
}

private struct AnnualReportSharePreview: View {
    let item: AnnualReportShareImage
    let palette: AppPaletteTokens
    let copy: AnnualReportCopy
    @Environment(\.dismiss) private var dismiss
    @State private var showsShareSheet = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    Image(uiImage: item.image)
                        .resizable()
                        .scaledToFit()
                        .accessibilityLabel(copy.imageDescription)
                        .accessibilityIdentifier("annualReport.generatedImage")
                    Text(copy.checkBeforeSharing)
                        .font(.footnote)
                        .foregroundStyle(palette.inkSoft)
                        .fixedSize(horizontal: false, vertical: true)
                    Button {
                        showsShareSheet = true
                    } label: {
                        Label(copy.shareImage, systemImage: "square.and.arrow.up")
                            .fontWeight(.semibold)
                            .frame(maxWidth: .infinity, minHeight: 50)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(palette.actionInk)
                    .background(palette.accentAction, in: RoundedRectangle(cornerRadius: 16))
                    .accessibilityIdentifier("annualReport.share")
                }
                .padding(18)
                .frame(maxWidth: 540)
                .frame(maxWidth: .infinity)
            }
            .background(palette.canvas.ignoresSafeArea())
            .navigationTitle(copy.imagePreview)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(copy.close) { dismiss() }
                }
            }
            .sheet(isPresented: $showsShareSheet) {
                AnnualReportActivitySheet(image: item.image)
                    .presentationDetents([.medium, .large])
            }
        }
        .tint(palette.accentDark)
    }
}

private struct AnnualReportActivitySheet: UIViewControllerRepresentable {
    let image: UIImage

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: [image], applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

/// Kept isolated so the new report follows the same app-language resolution without
/// changing existing localization keys or introducing a second language preference.
struct AnnualReportCopy {
    let resolution: LocalizationResolution

    init(resolution: LocalizationResolution = LocalizationPreference.currentResolution) {
        self.resolution = resolution
    }

    private func text(_ chinese: String, _ japanese: String, _ english: String) -> String {
        switch resolution.language {
        case .simplifiedChinese: chinese
        case .japanese: japanese
        case .english: english
        }
    }

    var title: String { text("年度报告", "年間レポート", "Annual report") }
    var year: String { text("年份", "年", "Year") }
    var close: String { text("关闭", "閉じる", "Close") }
    var ok: String { text("好", "OK", "OK") }
    var headline: String { text("我的咖啡因记录", "私のカフェイン記録", "My caffeine, recorded") }
    func daysLogged(_ count: Int) -> String {
        text("个记录日", "日間の記録", count == 1 ? "day logged" : "days logged")
    }
    var records: String { text("饮品记录", "飲み物の記録数", "Drink records") }
    var estimatedTotal: String { text("已记录总量 · 估算", "記録した合計（推定）", "Estimated logged total") }
    var favourite: String { text("最常记录的饮品", "最も記録した飲み物", "Most-logged drink") }
    var tiedFavourite: String { text("并列最常记录的饮品之一", "最多記録の飲み物のひとつ", "One of your most-logged drinks") }
    var monthly: String { text("每月记录次数", "月ごとの記録数", "Records by month") }
    var monthLegend: String { text("1–12 月 · 0 = 无记录，– = 尚未到来", "1〜12月 · 0 = 記録なし、– = これから", "Jan–Dec · 0 = no records, – = not yet") }
    var dataBoundary: String { text("仅汇总已保存记录。未记录不等于未摄入；估算不代表实际吸收量或健康改善。", "保存済みの記録のみ。記録のない日は摂取ゼロを意味しません。推定値は吸収量や健康改善を示しません。", "Saved records only. Unlogged days do not mean zero intake. Estimates do not measure absorption or health improvements.") }
    var brand: String { text("咖啡因节律", "カフェインリズム", "Caffeine Tracker") }
    var emptyTitle: String { text("这一年还没有记录", "この年の記録はありません", "No records for this year") }
    var emptyDetail: String { text("记录饮品后即可生成报告。也可以选择已有记录的年份；不会用示例数据填充。", "飲み物を記録するとレポートが作成されます。記録のある年も選べます。サンプルデータは使用しません。", "Log a drink to create your report, or choose a year with existing records. No sample data is added.") }
    var privacy: String { text("图片只包含本页记录摘要，不包含年龄、体重或健康资料。生成后可先检查，再自行选择分享对象。", "画像にはこの記録の概要のみが含まれ、年齢・体重・健康プロフィールは含まれません。確認してから共有先を選べます。", "The image contains this record summary, not your age, weight or health profile. Preview it before choosing where to share.") }
    var previewImage: String { text("生成分享图片", "共有画像を作成", "Create share image") }
    var imagePreview: String { text("图片预览", "画像プレビュー", "Image preview") }
    var shareImage: String { text("分享图片", "画像を共有", "Share image") }
    var checkBeforeSharing: String { text("这就是将分享的图片，请检查饮品名称与记录摘要。只有你选择分享后，图片才会发送给所选应用。", "共有する画像です。飲み物の名前と記録の概要をご確認ください。共有先を選ぶまで送信されません。", "This is the image you will share. Check the drink name and summary. Nothing is sent until you choose a sharing destination.") }
    var imageDescription: String { text("年度咖啡因记录分享图片", "年間カフェイン記録の共有画像", "Annual caffeine record image") }
    var renderError: String { text("暂时无法生成图片", "画像を作成できませんでした", "Could not create image") }
    var renderErrorDetail: String { text("记录没有变化，请重试。", "記録は変更されていません。もう一度お試しください。", "Your records are unchanged. Please try again.") }

    func number(_ value: Int) -> String { value.formatted(.number.locale(resolution.locale)) }
    func amount(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(0)).locale(resolution.locale))
    }

    func drinkCount(_ count: Int) -> String {
        text("记录 \(number(count)) 次", "\(number(count)) 回記録", "\(number(count)) \(count == 1 ? "record" : "records")")
    }

    func coverage(_ report: CaffeineAnnualReport) -> String {
        text(
            "统计期 \(number(report.elapsedDayCount)) 天 · \(number(report.unloggedDayCount)) 天未记录",
            "対象期間 \(number(report.elapsedDayCount)) 日 · 記録なし \(number(report.unloggedDayCount)) 日",
            "\(number(report.elapsedDayCount)) calendar \(report.elapsedDayCount == 1 ? "day" : "days") in period · \(number(report.unloggedDayCount)) unlogged"
        )
    }

    func period(_ report: CaffeineAnnualReport) -> String {
        let formatter = DateFormatter()
        formatter.locale = resolution.locale
        formatter.calendar = CaffeineAnnualReportEngine.reportCalendar(
            timeZone: TimeZone(identifier: report.timeZoneIdentifier) ?? .current
        )
        formatter.timeZone = formatter.calendar.timeZone
        formatter.setLocalizedDateFormatFromTemplate("MMMd")
        if report.isPartialYear {
            let date = formatter.string(from: report.asOfDate)
            return text("年度进行中 · 截至 \(date)", "今年の記録 · \(date) 時点", "Year in progress · through \(date)")
        }
        return text("1 月 1 日 – 12 月 31 日 · 按已记录数据", "1月1日〜12月31日 · 保存済みの記録", "Jan 1–Dec 31 · based on saved records")
    }

    func timeZone(_ identifier: String) -> String {
        text("按本地时区统计：\(identifier)", "集計タイムゾーン：\(identifier)", "Calendar timezone: \(identifier)")
    }

    func invalidAmounts(_ count: Int) -> String {
        text("\(number(count)) 条记录的含量无效，未计入毫克总量。", "量が無効な \(number(count)) 件は合計mgに含まれません。", count == 1 ? "1 record with an invalid amount is excluded from the mg total." : "\(number(count)) records with invalid amounts are excluded from the mg total.")
    }

    func monthDescription(_ month: AnnualCaffeineMonth) -> String {
        let status = month.isFuture
            ? text("尚未到来", "これから", "not yet")
            : drinkCount(month.recordCount)
        return text("\(month.month) 月：\(status)", "\(month.month)月：\(status)", "Month \(month.month): \(status)")
    }
}
