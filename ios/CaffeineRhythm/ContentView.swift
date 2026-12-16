import Charts
import SwiftUI
import UniformTypeIdentifiers

private extension Color {
    init(hex: UInt32) {
        self.init(
            red: Double((hex >> 16) & 0xff) / 255,
            green: Double((hex >> 8) & 0xff) / 255,
            blue: Double(hex & 0xff) / 255
        )
    }
}

struct AppPaletteTokens {
    let canvas: Color
    let surface: Color
    let surfaceSoft: Color
    let decision: Color
    let ink: Color
    let inkSoft: Color
    let line: Color
    let accent: Color
    let accentAction: Color
    let accentPressed: Color
    let accentDark: Color
    let accentSoft: Color
    let actionInk: Color
    let warm: Color
    let warmText: Color
    let warmSoft: Color
    let danger: Color
    let dangerSoft: Color
}

enum AppTheme: String, CaseIterable, Codable, Identifiable {
    case peachMilk = "peach-milk"
    case grapefruit
    case apricot
    case mistBlue = "mist-blue"
    case sage

    var id: String { rawValue }

    var title: String {
        switch self {
        case .peachMilk: L10n.text("蜜桃牛奶")
        case .grapefruit: L10n.text("杏桃西柚")
        case .apricot: L10n.text("晨光杏桃")
        case .mistBlue: L10n.text("银雾蓝")
        case .sage: L10n.text("清晨鼠尾草")
        }
    }

    var subtitle: String {
        switch self {
        case .peachMilk: L10n.text("明亮、柔和")
        case .grapefruit: L10n.text("清新、有一点果味")
        case .apricot: L10n.text("温暖、安静、自然")
        case .mistBlue: L10n.text("克制、清晰、偏冷静，当前默认")
        case .sage: L10n.text("轻盈、舒缓、偏自然")
        }
    }

    var palette: AppPaletteTokens {
        switch self {
        case .peachMilk:
            AppPaletteTokens(
                canvas: Color(hex: 0xfffbf9),
                surface: Color(hex: 0xfffefd),
                surfaceSoft: Color(hex: 0xfff5f0),
                decision: Color(hex: 0xfff4f0),
                ink: Color(hex: 0x292529),
                inkSoft: Color(hex: 0x766d70),
                line: Color(hex: 0xf5e7e2),
                accent: Color(hex: 0xffc4b2),
                accentAction: Color(hex: 0xffc2af),
                accentPressed: Color(hex: 0xf7ac96),
                accentDark: Color(hex: 0xa34859),
                accentSoft: Color(hex: 0xffebe4),
                actionInk: Color(hex: 0x75323f),
                warm: Color(hex: 0xef8a98),
                warmText: Color(hex: 0xa84659),
                warmSoft: Color(hex: 0xfff2f4),
                danger: Color(hex: 0xa94157),
                dangerSoft: Color(hex: 0xfdebed)
            )
        case .grapefruit:
            AppPaletteTokens(
                canvas: Color(hex: 0xfff8f5),
                surface: Color(hex: 0xfffcfa),
                surfaceSoft: Color(hex: 0xfcefea),
                decision: Color(hex: 0xfff0eb),
                ink: Color(hex: 0x242124),
                inkSoft: Color(hex: 0x746a6d),
                line: Color(hex: 0xf0ddd7),
                accent: Color(hex: 0xffb39b),
                accentAction: Color(hex: 0xf08a72),
                accentPressed: Color(hex: 0xe97a62),
                accentDark: Color(hex: 0xa94452),
                accentSoft: Color(hex: 0xffe6dd),
                actionInk: Color(hex: 0x5d2630),
                warm: Color(hex: 0xe87886),
                warmText: Color(hex: 0xa94e5c),
                warmSoft: Color(hex: 0xffe9ec),
                danger: Color(hex: 0xa43c52),
                dangerSoft: Color(hex: 0xfbe8eb)
            )
        case .apricot:
            AppPaletteTokens(
                canvas: Color(hex: 0xf7f1eb),
                surface: Color(hex: 0xfbf7f3),
                surfaceSoft: Color(hex: 0xf3eae2),
                decision: Color(hex: 0xf8e8de),
                ink: Color(hex: 0x202124),
                inkSoft: Color(hex: 0x716965),
                line: Color(hex: 0xe7dad0),
                accent: Color(hex: 0xf1ae8b),
                accentAction: Color(hex: 0xe78a6a),
                accentPressed: Color(hex: 0xd87859),
                accentDark: Color(hex: 0x9a4f3c),
                accentSoft: Color(hex: 0xfae4d8),
                actionInk: Color(hex: 0x3f251f),
                warm: Color(hex: 0xd49a46),
                warmText: Color(hex: 0x8b6228),
                warmSoft: Color(hex: 0xf9edcf),
                danger: Color(hex: 0xa84c5a),
                dangerSoft: Color(hex: 0xf7e5e7)
            )
        case .mistBlue:
            AppPaletteTokens(
                canvas: Color(hex: 0xebedf1),
                surface: Color(hex: 0xf2f3f5),
                surfaceSoft: Color(hex: 0xe4e8ed),
                decision: Color(hex: 0xdfeaf5),
                ink: Color(hex: 0x202124),
                inkSoft: Color(hex: 0x686a70),
                line: Color(hex: 0xd0d6dd),
                accent: Color(hex: 0x72a9de),
                accentAction: Color(hex: 0x72a9de),
                accentPressed: Color(hex: 0x5b96ce),
                accentDark: Color(hex: 0x3b6593),
                accentSoft: Color(hex: 0xdbeaf7),
                actionInk: Color(hex: 0x19324a),
                warm: Color(hex: 0xc87962),
                warmText: Color(hex: 0x7b5146),
                warmSoft: Color(hex: 0xeeddd7),
                danger: Color(hex: 0x9f4b55),
                dangerSoft: Color(hex: 0xf0dfe1)
            )
        case .sage:
            AppPaletteTokens(
                canvas: Color(hex: 0xf2f7f4),
                surface: Color(hex: 0xfbfdfb),
                surfaceSoft: Color(hex: 0xe8f2ee),
                decision: Color(hex: 0xe4f1ec),
                ink: Color(hex: 0x17352f),
                inkSoft: Color(hex: 0x596e68),
                line: Color(hex: 0xd5e2dd),
                accent: Color(hex: 0x69aa9c),
                accentAction: Color(hex: 0x8fc8bb),
                accentPressed: Color(hex: 0x74b7a8),
                accentDark: Color(hex: 0x23665d),
                accentSoft: Color(hex: 0xd8ece6),
                actionInk: Color(hex: 0x17352f),
                warm: Color(hex: 0xc98069),
                warmText: Color(hex: 0x865646),
                warmSoft: Color(hex: 0xf3e6df),
                danger: Color(hex: 0x954d44),
                dangerSoft: Color(hex: 0xf2e3df)
            )
        }
    }
}

private struct AppPaletteEnvironmentKey: EnvironmentKey {
    static let defaultValue = AppTheme.mistBlue.palette
}

extension EnvironmentValues {
    var appPalette: AppPaletteTokens {
        get { self[AppPaletteEnvironmentKey.self] }
        set { self[AppPaletteEnvironmentKey.self] = newValue }
    }
}

private func whole(_ value: Double) -> String {
    value.formatted(.number.precision(.fractionLength(0)))
}

private struct CaffeineCSVDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.commaSeparatedText] }
    var text: String

    init(text: String) {
        self.text = text
    }

    init(configuration: ReadConfiguration) throws {
        text = configuration.file.regularFileContents
            .flatMap { String(data: $0, encoding: .utf8) } ?? ""
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: Data(text.utf8))
    }
}

struct ContentView: View {
    @EnvironmentObject private var store: CaffeineStore
    @Environment(\.scenePhase) private var scenePhase
    @State private var tabSession = UUID()

    private var palette: AppPaletteTokens {
        store.theme.palette
    }

    var body: some View {
        MainTabs(now: store.calculationDate) { tabSession = UUID() }
            .id(tabSession)
            .environment(\.appPalette, palette)
            .tint(palette.accentPressed)
            .onChange(of: scenePhase) { _, phase in
                if phase == .active { store.refreshCalculations() }
            }
            .task {
                store.refreshCalculations()
                while !Task.isCancelled {
                    do {
                        try await Task.sleep(nanoseconds: 60_000_000_000)
                    } catch {
                        break
                    }
                    store.refreshCalculations()
                }
            }
    }
}

private struct MainTabs: View {
    @EnvironmentObject private var store: CaffeineStore
    @Environment(\.appPalette) private var AppPalette
    let now: Date
    let onReset: () -> Void
    @State private var selectedTab: Int

    init(now: Date, onReset: @escaping () -> Void) {
        self.now = now
        self.onReset = onReset
        #if DEBUG
        let arguments = ProcessInfo.processInfo.arguments
        let initialTab: Int
        if arguments.contains("-qa-open-trends") {
            initialTab = 1
        } else if arguments.contains("-qa-open-history") {
            initialTab = 2
        } else if arguments.contains("-qa-open-profile") {
            initialTab = 3
        } else {
            initialTab = 0
        }
        _selectedTab = State(initialValue: initialTab)
        #else
        _selectedTab = State(initialValue: 0)
        #endif
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            TodayView(now: now) { selectedTab = 3 }
                .tag(0)
                .tabItem {
                    Label("今天", systemImage: "clock")
                }

            TrendsView()
                .tag(1)
                .tabItem {
                    Label("趋势", systemImage: "chart.xyaxis.line")
                }

            HistoryView()
                .tag(2)
                .tabItem {
                    Label("记录", systemImage: "list.bullet")
                }

            ProfileView(onReset: onReset)
                .tag(3)
                .tabItem {
                    Label("我的", systemImage: "person")
                }
        }
        .toolbarBackground(AppPalette.canvas.opacity(0.92), for: .tabBar)
        .onAppear {
            #if DEBUG
            let arguments = ProcessInfo.processInfo.arguments
            if arguments.contains("-qa-seed-store-screenshots"), store.records.isEmpty {
                let calendar = Calendar.current
                for dayOffset in 0..<7 {
                    guard
                        let day = calendar.date(byAdding: .day, value: -dayOffset, to: now),
                        let morning = calendar.date(
                            bySettingHour: 8 + dayOffset % 3,
                            minute: 20,
                            second: 0,
                            of: day
                        )
                    else { continue }
                    store.add(
                        DrinkPreset.presets[dayOffset % DrinkPreset.presets.count],
                        at: morning
                    )
                    if dayOffset.isMultiple(of: 2),
                       let afternoon = calendar.date(
                           bySettingHour: 14,
                           minute: 10,
                           second: 0,
                           of: day
                       )
                    {
                        store.add(DrinkPreset.presets[1], at: afternoon)
                    }
                }
            }
            #endif
        }
    }
}

private struct AppPrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    let palette: AppPaletteTokens

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.semibold))
            .frame(maxWidth: .infinity, minHeight: 54)
            .foregroundStyle(palette.actionInk)
            .background(
                configuration.isPressed ? palette.accentPressed : palette.accentAction,
                in: RoundedRectangle(cornerRadius: 17)
            )
            .opacity(isEnabled ? (configuration.isPressed ? 0.88 : 1) : 0.42)
    }
}

private struct Decision {
    enum Tone {
        case estimate
        case clear
        case caution
        case stop
    }

    let title: String
    let body: String
    let tone: Tone
}

struct TodayView: View {
    @EnvironmentObject private var store: CaffeineStore
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.appPalette) private var AppPalette
    @State private var selectedDrink: DrinkPreset?
    @State private var showsDrinkPicker = false
    @State private var didRecord = false
    let now: Date
    let onOpenProfile: () -> Void

    private var previewIntake: CaffeineIntake? {
        guard let selectedDrink else { return nil }
        return CaffeineIntake(
            id: UUID(),
            drinkID: selectedDrink.id,
            name: selectedDrink.name,
            caffeineMg: selectedDrink.caffeineMg,
            volumeMl: selectedDrink.volumeMl,
            takenAt: now
        )
    }

    private var afterRecords: [CaffeineIntake] {
        guard let previewIntake else { return store.records }
        return store.records + [previewIntake]
    }

    private var afterTodayRecords: [CaffeineIntake] {
        guard let previewIntake else { return store.todayRecords }
        return store.todayRecords + [previewIntake]
    }

    private var bedtime: Date {
        CaffeineEngine.nextBedtime(profile: store.profile, from: now)
    }

    private var bedtimeEstimate: CaffeineEstimate {
        CaffeineEngine.estimate(afterRecords, at: bedtime, profile: store.profile)
    }

    private var afterTotal: Double {
        CaffeineEngine.total(afterTodayRecords)
    }

    private var cutoff: Date? {
        guard let selectedDrink else { return nil }
        return CaffeineEngine.typicalCutoff(
            bedtime: bedtime,
            doseMg: selectedDrink.caffeineMg,
            profile: store.profile
        )
    }

    private var limits: CaffeineReferenceLimits {
        CaffeineEngine.referenceLimits(for: store.profile)
    }

    private var decision: Decision? {
        guard let selectedDrink, let cutoff else { return nil }
        if store.profile.requiresProfessionalGuidance {
            return Decision(
                title: L10n.text("先确认专业建议"),
                body: L10n.text("你的资料超出普通健康成人模型；这里仍显示宽范围估算，但不判断是否适合饮用。"),
                tone: .stop
            )
        }
        let status = CaffeineEngine.dailyStatus(
            totalMg: afterTotal,
            referenceMg: limits.dailyMg
        )
        if status == .reached {
            return Decision(
                title: L10n.text("今天建议先停一停"),
                body: L10n.text("记录后会达到你的每日参考量，可以考虑换成无因饮品。"),
                tone: .stop
            )
        }
        if CaffeineEngine.reachesSingleDoseReference(
            caffeineMg: selectedDrink.caffeineMg,
            referenceMg: limits.singleDoseMg
        ) {
            return Decision(
                title: L10n.text("这杯剂量偏高"),
                body: L10n.text("这杯达到你的单次参考量，建议拆分或换成小杯。"),
                tone: .caution
            )
        }
        if status == .approaching {
            return Decision(
                title: L10n.text("今天更适合小杯"),
                body: L10n.text("记录后会接近你的每日参考量，预警不会阻止真实记录。"),
                tone: .caution
            )
        }
        if store.profile.reproductiveStatus.usesLowerDailyReference {
            return Decision(
                title: L10n.text("按 200 mg 参考评估"),
                body: L10n.text("这里提供更谨慎的总量与残留估算，不替代产科或儿科专业建议。"),
                tone: .caution
            )
        }
        if !store.profile.hasAdultBaseline {
            let nearBedtime = now > cutoff || bedtimeEstimate.slow >= CaffeineEngine.bedtimeReferenceMg
            return Decision(
                title: L10n.text(nearBedtime ? "睡前可能仍有明显残留" : "成人参考估算"),
                body: L10n.text("仅供健康成年人参考，不代表这杯适合你。可在“我的”中调整作息和个人资料。"),
                tone: nearBedtime ? .caution : .estimate
            )
        }
        if now > cutoff || bedtimeEstimate.slow >= CaffeineEngine.bedtimeReferenceMg {
            return Decision(
                title: L10n.text("可以喝，但建议小杯"),
                body: L10n.text("较慢代谢情况下，今晚可能仍有明显残留。"),
                tone: .caution
            )
        }
        return Decision(
            title: L10n.text("现在可以喝"),
            body: L10n.text("按当前记录与睡眠时间，这杯仍在参考范围内。"),
            tone: .clear
        )
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppPalette.canvas.ignoresSafeArea()

                // Let smaller screens scroll real content instead of allowing
                // a tall fixed stack to push the primary action under the tab
                // bar. On screens where it fits, there is no extra bounce area.
                ScrollViewReader { scroll in
                    ScrollView {
                        todayContent.id("today.top")
                    }
                    .scrollIndicators(.hidden)
                    .scrollBounceBehavior(.basedOnSize)
                    .onChange(of: selectedDrink?.id) { _, _ in
                        scroll.scrollTo("today.top", anchor: .top)
                    }
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .safeAreaInset(edge: .bottom) {
                recordAction
            }
            .sheet(isPresented: $showsDrinkPicker) {
                DrinkPickerSheet(selection: $selectedDrink)
                    .presentationDetents([.medium, .large])
                    .presentationDragIndicator(.visible)
                    .presentationCornerRadius(28)
                    .presentationBackground(AppPalette.surface)
            }
            .sensoryFeedback(.success, trigger: didRecord)
            .onAppear {
                #if DEBUG
                if
                    ProcessInfo.processInfo.arguments.contains("-qa-seed-dashboard"),
                    store.todayRecords.isEmpty
                {
                    store.add(
                        DrinkPreset.presets[0],
                        at: Date.now.addingTimeInterval(-30 * 60)
                    )
                }
                if
                    ProcessInfo.processInfo.arguments.contains("-qa-seed-frequent-drinks"),
                    store.frequentDrinks().count < 5
                {
                    for (index, drink) in DrinkPreset.presets.prefix(6).enumerated() {
                        store.add(
                            drink,
                            at: Date.now.addingTimeInterval(Double(index - 12) * 60)
                        )
                    }
                    // Make the oldest of the six the clear frequency winner.
                    store.add(
                        DrinkPreset.presets[0],
                        at: Date.now.addingTimeInterval(-5 * 60)
                    )
                }
                if ProcessInfo.processInfo.arguments.contains("-qa-select-safe-drink") {
                    selectedDrink = DrinkPreset.presets.first { $0.id == "green-tea" }
                } else if ProcessInfo.processInfo.arguments.contains("-qa-open-drink-picker")
                    || ProcessInfo.processInfo.arguments.contains("-qa-open-starbucks-catalog")
                    || ProcessInfo.processInfo.arguments.contains("-qa-seed-frequent-drinks")
                {
                    showsDrinkPicker = true
                }
                #endif
            }
        }
    }

    private var todayContent: some View {
        VStack(spacing: 14) {
            dayHeader
            selectedDrinkButton
            if
                let selectedDrink,
                let cutoff,
                let decision
            {
                DecisionCard(
                    decision: decision,
                    bedtime: bedtime,
                    estimate: bedtimeEstimate,
                    onDecline: {
                        withAnimation(reduceMotion ? nil : .snappy(duration: 0.28)) {
                            self.selectedDrink = nil
                        }
                    }
                )
                TimeWindowCard(
                    selectedDrink: selectedDrink,
                    cutoff: cutoff,
                    bedtime: bedtime,
                    afterTotal: afterTotal,
                    dailyReference: limits.dailyMg
                )
            } else {
                CurrentCaffeineCard(
                    records: store.records,
                    profile: store.profile,
                    now: now,
                    bedtime: bedtime,
                    todayTotal: CaffeineEngine.total(store.todayRecords),
                    dailyReference: limits.dailyMg
                )
            }
        }
        .padding(.horizontal, 18)
        .padding(.top, 8)
        .padding(.bottom, selectedDrink == nil ? 8 : 92)
    }

    private var dayHeader: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("今天")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(AppPalette.inkSoft)
                Text(L10n.dayHeaderDate(now))
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(AppPalette.ink)
            }
            Spacer()
            Button(action: onOpenProfile) {
                Image(systemName: "person.crop.circle")
                    .font(.title2)
                    .foregroundStyle(AppPalette.ink)
                    .frame(width: 44, height: 44)
                    .background(AppPalette.surfaceSoft, in: Circle())
                    .overlay {
                        Circle().stroke(AppPalette.line, lineWidth: 1)
                    }
            }
            .buttonStyle(.plain)
            .accessibilityLabel("我的")
            .accessibilityIdentifier("today.profile")
        }
        .frame(minHeight: 48)
    }

    private var selectedDrinkButton: some View {
        Button {
            showsDrinkPicker = true
        } label: {
            HStack(spacing: 11) {
                Image(systemName: "cup.and.saucer.fill")
                    .font(.body)
                    .foregroundStyle(AppPalette.accent)
                    .frame(width: 34, height: 34)
                    .background(AppPalette.accentSoft, in: RoundedRectangle(cornerRadius: 11))

                VStack(alignment: .leading, spacing: 2) {
                    Text(L10n.text(selectedDrink == nil ? "下一步" : "准备记录"))
                        .font(.caption2)
                        .foregroundStyle(AppPalette.inkSoft)
                    Text(
                        selectedDrink.map {
                            L10n.format("drink.summary", $0.localizedName, $0.caffeineDisplay)
                        } ?? L10n.text("先选择饮品")
                    )
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(AppPalette.ink)
                }

                Spacer()

                Text(L10n.text(selectedDrink == nil ? "选择" : "换一杯"))
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(AppPalette.accentDark)
            }
            .padding(.horizontal, 12)
            .frame(minHeight: 58)
            .background(AppPalette.surfaceSoft, in: RoundedRectangle(cornerRadius: 17))
            .overlay {
                RoundedRectangle(cornerRadius: 17)
                    .stroke(AppPalette.line, lineWidth: 1)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .animation(
            reduceMotion ? nil : .snappy(duration: 0.32),
            value: selectedDrink?.id
        )
        .accessibilityIdentifier("today.selectedDrink")
        .accessibilityValue(selectedDrink.map {
            L10n.format("drink.summary", $0.localizedName, $0.caffeineDisplay)
        } ?? L10n.text("先选择饮品"))
        .accessibilityHint("打开饮品选择器，选择后先查看睡前影响")
    }

    private var recordAction: some View {
        VStack(spacing: 6) {
            Button {
                if let selectedDrink {
                    store.add(selectedDrink)
                    self.selectedDrink = nil
                    didRecord.toggle()
                } else {
                    showsDrinkPicker = true
                }
            } label: {
                Text(L10n.text(
                    selectedDrink == nil
                        ? "选择一杯"
                        : decision?.tone == .clear || decision?.tone == .estimate
                            ? "记录这杯"
                            : "仍然记录这杯"
                ))
                    .font(.body.weight(.semibold))
                    .frame(maxWidth: .infinity, minHeight: 54)
                    // Include the label's expanded frame, not only the rendered text.
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .foregroundStyle(AppPalette.actionInk)
            .background(AppPalette.accentAction, in: RoundedRectangle(cornerRadius: 17))
            .shadow(color: AppPalette.accentAction.opacity(0.22), radius: 14, y: 8)
            .accessibilityIdentifier("today.recordCup")

            Text(L10n.text(
                selectedDrink == nil
                    ? "未选择饮品时不会生成模拟结果。"
                    : "记录前看到的是模拟结果，确认后才会保存。"
            ))
                .font(.caption2)
                .foregroundStyle(AppPalette.inkSoft)
        }
        .padding(.horizontal, 18)
        .padding(.top, 10)
        .padding(.bottom, 4)
        .background(AppPalette.canvas.opacity(0.97))
        .animation(reduceMotion ? nil : .snappy(duration: 0.28), value: afterTotal)
    }
}

private struct CurrentCaffeineCard: View {
    @Environment(\.appPalette) private var AppPalette
    let records: [CaffeineIntake]
    let profile: CaffeineProfile
    let now: Date
    let bedtime: Date
    let todayTotal: Double
    let dailyReference: Double

    private var progress: Double {
        min(1, todayTotal / dailyReference)
    }

    var body: some View {
        let currentEstimate = CaffeineEngine.estimate(records, at: now, profile: profile)

        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 14) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("当前预计剩余")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(AppPalette.inkSoft)
                    Text("\(whole(currentEstimate.typical)) mg")
                        .font(.system(size: 40, weight: .bold, design: .rounded))
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .tracking(-1.1)
                        .foregroundStyle(AppPalette.ink)
                        .contentTransition(.numericText())
                        .accessibilityIdentifier("today.currentRemaining")

                    if currentEstimate.slow >= 0.5 {
                        Text(L10n.format(
                            "current.estimateRange",
                            whole(currentEstimate.fast),
                            whole(currentEstimate.slow)
                        ))
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(AppPalette.accentDark)
                        .accessibilityIdentifier("today.currentRange")
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                Divider()
                    .overlay(AppPalette.line)
                    .frame(height: 72)

                VStack(alignment: .leading, spacing: 8) {
                    Text("今天已记录")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(AppPalette.inkSoft)
                    Text("\(whole(todayTotal)) / \(whole(dailyReference)) mg")
                        .font(.headline.monospacedDigit().weight(.semibold))
                        .foregroundStyle(AppPalette.ink)
                        .minimumScaleFactor(0.78)
                        .lineLimit(1)
                        .accessibilityIdentifier("today.recordedTotal")
                    ProgressView(value: progress)
                        .tint(AppPalette.accent)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }

            if !profile.hasAdultBaseline {
                Text("仅供健康成年人参考。可在“我的”中调整作息和个人资料。")
                    .font(.caption)
                    .foregroundStyle(AppPalette.inkSoft)
                    .accessibilityIdentifier("today.generalReference")
            } else {
                Text(L10n.text(
                    todayTotal == 0
                        ? "今天还没记录咖啡因。选择饮品后才会显示模拟建议。"
                        : "根据今天已记录的饮品估算；选择下一杯可先看睡前影响。"
                ))
                .font(.caption)
                .foregroundStyle(AppPalette.inkSoft)
            }

            if currentEstimate.slow >= 0.5 {
                CaffeineRetentionChart(
                    records: records,
                    profile: profile,
                    now: now,
                    bedtime: bedtime
                )
            }

        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppPalette.decision, in: RoundedRectangle(cornerRadius: 22))
        .overlay {
            RoundedRectangle(cornerRadius: 22)
                .stroke(AppPalette.line, lineWidth: 1)
        }
        .accessibilityElement(children: .contain)
    }
}

private struct CaffeineRetentionChart: View {
    @Environment(\.appPalette) private var AppPalette
    @State private var selectedDate: Date?

    let records: [CaffeineIntake]
    let profile: CaffeineProfile
    let now: Date
    let bedtime: Date

    private var start: Date {
        let twelveHoursAgo = now.addingTimeInterval(-12 * 3_600)
        let firstRecorded = records
            .filter { $0.takenAt <= now }
            .map(\.takenAt)
            .min() ?? now
        return max(firstRecorded, twelveHoursAgo)
    }

    private var end: Date {
        max(bedtime.addingTimeInterval(3_600), now.addingTimeInterval(4 * 3_600))
    }

    private var points: [CaffeineCurvePoint] {
        CaffeineEngine.curve(
            records,
            from: start,
            through: end,
            profile: profile,
            intervalMinutes: 30,
            including: [now, bedtime]
        )
    }

    private var current: CaffeineEstimate {
        CaffeineEngine.estimate(records, at: now, profile: profile)
    }

    private var selectedPoint: CaffeineCurvePoint? {
        guard let selectedDate else { return nil }
        let date = min(end, max(start, selectedDate))
        return CaffeineCurvePoint(
            date: date,
            estimate: CaffeineEngine.estimate(records, at: date, profile: profile)
        )
    }

    private var maximum: Double {
        max(10, points.map(\.estimate.slow).max() ?? 10)
    }

    private var yAxisUpperBound: Double {
        let paddedMaximum = max(maximum, CaffeineEngine.bedtimeReferenceMg) * 1.08
        let step: Double
        if paddedMaximum <= 100 {
            step = 25
        } else if paddedMaximum <= 200 {
            step = 50
        } else {
            step = 100
        }
        return ceil(paddedMaximum / step) * step
    }

    private var yAxisValues: [Double] {
        var values = [0, CaffeineEngine.bedtimeReferenceMg, yAxisUpperBound]
        if yAxisUpperBound > 100 {
            let midpoint = (yAxisUpperBound / 2 / 25).rounded() * 25
            if abs(midpoint - CaffeineEngine.bedtimeReferenceMg) >= 20 {
                values.append(midpoint)
            }
        }
        return Array(Set(values)).sorted()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text("体内估算留存")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(AppPalette.ink)
                Spacer()
                Text("每分钟更新")
                    .font(.caption2)
                    .foregroundStyle(AppPalette.inkSoft)
            }

            Group {
                if let selectedPoint {
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text(L10n.shortTime(selectedPoint.date))
                            .font(.caption.monospacedDigit().weight(.semibold))
                            .foregroundStyle(AppPalette.accentDark)

                        Spacer(minLength: 4)

                        VStack(alignment: .trailing, spacing: 1) {
                            Text(L10n.format(
                                "current.chartTypicalValue",
                                whole(selectedPoint.estimate.typical)
                            ))
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(AppPalette.ink)

                            Text(L10n.format(
                                "current.chartRangeValue",
                                whole(selectedPoint.estimate.fast),
                                whole(selectedPoint.estimate.slow)
                            ))
                            .font(.caption2)
                            .foregroundStyle(AppPalette.inkSoft)
                        }
                    }
                } else {
                    Label("触碰或拖动曲线查看读数", systemImage: "hand.point.up.left.fill")
                        .font(.caption)
                        .foregroundStyle(AppPalette.inkSoft)
                }
            }
            .frame(maxWidth: .infinity, minHeight: 38, alignment: .leading)
            .padding(.horizontal, 10)
            .background(AppPalette.accentSoft.opacity(0.58), in: RoundedRectangle(cornerRadius: 10))

            Chart {
                ForEach(points) { point in
                    AreaMark(
                        x: .value("时间", point.date),
                        yStart: .value("较快代谢", point.estimate.fast),
                        yEnd: .value("较慢代谢", point.estimate.slow)
                    )
                    .foregroundStyle(AppPalette.accent.opacity(0.15))
                    .interpolationMethod(.linear)
                }

                RuleMark(
                    y: .value("睡前参考", CaffeineEngine.bedtimeReferenceMg)
                )
                .foregroundStyle(AppPalette.warmText.opacity(0.72))
                .lineStyle(StrokeStyle(lineWidth: 1.2, dash: [5, 4]))
                .annotation(position: .overlay, alignment: .topLeading, spacing: 4) {
                    Text("睡前参考")
                        .font(.system(size: 8, weight: .semibold))
                        .foregroundStyle(AppPalette.warmText)
                        .padding(.horizontal, 4)
                        .padding(.vertical, 2)
                        .background(AppPalette.surface.opacity(0.86), in: Capsule())
                }

                ForEach(points) { point in
                    LineMark(
                        x: .value("时间", point.date),
                        y: .value("常见估算", point.estimate.typical)
                    )
                    .foregroundStyle(AppPalette.accentDark)
                    .lineStyle(StrokeStyle(lineWidth: 2.5, lineCap: .round))
                    .interpolationMethod(.linear)
                }

                RuleMark(x: .value("现在", now))
                    .foregroundStyle(AppPalette.warmText.opacity(0.72))
                    .lineStyle(StrokeStyle(lineWidth: 1, dash: [3, 3]))
                    .annotation(position: .top, alignment: .center) {
                        Text("现在")
                            .font(.system(size: 9, weight: .semibold))
                        .foregroundStyle(AppPalette.warmText)
                    }

                RuleMark(x: .value("计划入睡", bedtime))
                    .foregroundStyle(AppPalette.warm.opacity(0.88))
                    .lineStyle(StrokeStyle(lineWidth: 1.4, dash: [6, 4]))

                PointMark(
                    x: .value("计划入睡", bedtime),
                    y: .value("纵轴上限", yAxisUpperBound)
                )
                .foregroundStyle(Color.clear)
                .symbolSize(1)
                .annotation(position: .bottom, alignment: .trailing, spacing: 4) {
                        VStack(alignment: .trailing, spacing: 1) {
                            Text("计划入睡")
                                .fontWeight(.semibold)
                            Text(L10n.shortTime(bedtime))
                                .monospacedDigit()
                        }
                        .font(.system(size: 8))
                        .foregroundStyle(AppPalette.warmText)
                        .padding(.horizontal, 5)
                        .padding(.vertical, 3)
                        .background(AppPalette.surface.opacity(0.9), in: RoundedRectangle(cornerRadius: 5))
                        .fixedSize()
                }

                PointMark(
                    x: .value("现在", now),
                    y: .value("当前常见估算", current.typical)
                )
                .foregroundStyle(AppPalette.accentDark)
                .symbolSize(36)

                if let selectedPoint {
                    RuleMark(x: .value("所选时间", selectedPoint.date))
                        .foregroundStyle(AppPalette.inkSoft.opacity(0.76))
                        .lineStyle(StrokeStyle(lineWidth: 1))

                    PointMark(
                        x: .value("所选时间", selectedPoint.date),
                        y: .value("所选读数", selectedPoint.estimate.typical)
                    )
                    .foregroundStyle(AppPalette.accentPressed)
                    .symbolSize(54)
                }
            }
            .chartYScale(domain: 0...yAxisUpperBound)
            .chartXScale(range: .plotDimension(padding: 10))
            .chartXAxis {
                AxisMarks(values: .automatic(desiredCount: 4)) { value in
                    AxisGridLine().foregroundStyle(AppPalette.line.opacity(0.75))
                    AxisValueLabel(format: L10n.chartTimeStyle())
                        .font(.system(size: 9))
                        .foregroundStyle(AppPalette.inkSoft)
                }
            }
            .chartYAxis {
                AxisMarks(position: .trailing, values: yAxisValues) { value in
                    AxisGridLine().foregroundStyle(AppPalette.line.opacity(0.75))
                    AxisValueLabel {
                        if let amount = value.as(Double.self) {
                            Text("\(whole(amount)) mg")
                                .font(.system(
                                    size: 9,
                                    weight: abs(amount - CaffeineEngine.bedtimeReferenceMg) < 0.01
                                        ? .semibold
                                        : .regular
                                ))
                                .foregroundStyle(
                                    abs(amount - CaffeineEngine.bedtimeReferenceMg) < 0.01
                                        ? AppPalette.warmText
                                        : AppPalette.inkSoft
                                )
                        }
                    }
                }
            }
            .chartOverlay { proxy in
                GeometryReader { geometry in
                    Color.clear
                        .contentShape(Rectangle())
                        .simultaneousGesture(
                            SpatialTapGesture()
                                .onEnded { gesture in
                                    updateSelection(
                                        at: gesture.location,
                                        proxy: proxy,
                                        geometry: geometry
                                    )
                                }
                        )
                        .simultaneousGesture(
                            // A zero-distance drag captures vertical scrolling
                            // before the parent ScrollView can begin. Taps are
                            // handled above; deliberate horizontal drags scrub.
                            DragGesture(minimumDistance: 20)
                                .onChanged { gesture in
                                    updateSelection(
                                        at: gesture.location,
                                        proxy: proxy,
                                        geometry: geometry
                                    )
                                }
                        )
                }
            }
            .frame(height: 148)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("体内咖啡因估算留存曲线")
            .accessibilityValue(chartAccessibilityValue)
            .accessibilityIdentifier("today.retentionChart")

            HStack(spacing: 14) {
                Label {
                    Text("常见估算")
                } icon: {
                    Capsule()
                        .fill(AppPalette.accentDark)
                        .frame(width: 14, height: 3)
                }

                Label {
                    Text("可能范围")
                } icon: {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(AppPalette.accent.opacity(0.18))
                        .frame(width: 14, height: 8)
                }
            }
            .font(.caption2)
            .foregroundStyle(AppPalette.inkSoft)

            Text("曲线是根据记录和个人资料得到的估算，不是血液检测值。")
                .font(.caption2)
                .foregroundStyle(AppPalette.inkSoft)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .background(AppPalette.surface.opacity(0.72), in: RoundedRectangle(cornerRadius: 16))
        .overlay {
            RoundedRectangle(cornerRadius: 16)
                .stroke(AppPalette.line, lineWidth: 1)
        }
    }

    private var chartAccessibilityValue: String {
        let bedtimeEstimate = CaffeineEngine.estimate(records, at: bedtime, profile: profile)
        let base = L10n.format("current.calculatedAt", L10n.shortTime(now)) + L10n.format(
            "current.chartAccessibility",
            whole(current.typical),
            whole(current.fast),
            whole(current.slow)
        ) + L10n.format(
            "current.chartBedtimeAccessibility",
            L10n.shortTime(bedtime),
            whole(CaffeineEngine.bedtimeReferenceMg)
        ) + L10n.format(
            "current.chartBedtimeResidual",
            whole(bedtimeEstimate.typical),
            whole(bedtimeEstimate.fast),
            whole(bedtimeEstimate.slow)
        )

        guard let selectedPoint else { return base }
        return base + L10n.format(
            "current.chartSelectedAccessibility",
            L10n.shortTime(selectedPoint.date),
            whole(selectedPoint.estimate.typical),
            whole(selectedPoint.estimate.fast),
            whole(selectedPoint.estimate.slow)
        )
    }

    private func updateSelection(
        at location: CGPoint,
        proxy: ChartProxy,
        geometry: GeometryProxy
    ) {
        guard let plotFrame = proxy.plotFrame else { return }
        let frame = geometry[plotFrame]
        let xPosition = location.x - frame.origin.x
        guard (0...frame.width).contains(xPosition) else { return }
        selectedDate = proxy.value(atX: xPosition, as: Date.self)
    }
}

private struct DecisionCard: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.appPalette) private var AppPalette
    let decision: Decision
    let bedtime: Date
    let estimate: CaffeineEstimate
    let onDecline: (() -> Void)?

    private var tint: Color {
        switch decision.tone {
        case .estimate, .clear: AppPalette.accentDark
        case .caution: AppPalette.warmText
        case .stop: AppPalette.danger
        }
    }

    private var background: Color {
        switch decision.tone {
        case .estimate, .clear: AppPalette.decision
        case .caution: AppPalette.warmSoft
        case .stop: AppPalette.dangerSoft
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            Label("饮用前估算", systemImage: "circle.fill")
                .font(.caption.weight(.semibold))
                .foregroundStyle(tint)
                .symbolRenderingMode(.monochrome)

            Text(decision.title)
                .font(.system(.largeTitle, design: .default, weight: .bold))
                .tracking(-1.1)
                .foregroundStyle(AppPalette.ink)
                .contentTransition(.opacity)

            Text(L10n.format(
                "decision.bedtimeResidual",
                L10n.shortTime(bedtime),
                whole(estimate.fast),
                whole(estimate.slow)
            ))
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(AppPalette.ink)

            Text(decision.body)
                .font(.caption)
                .foregroundStyle(AppPalette.inkSoft)

            if let onDecline {
                Button(action: onDecline) {
                    Label("取消，不喝这杯", systemImage: "xmark.circle.fill")
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity, minHeight: 44)
                }
                .buttonStyle(.plain)
                .foregroundStyle(tint)
                .background(AppPalette.surface.opacity(0.72), in: RoundedRectangle(cornerRadius: 14))
                .overlay {
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(tint.opacity(0.24), lineWidth: 1)
                }
                .accessibilityHint("取消本次模拟，不会保存任何记录")
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(background, in: RoundedRectangle(cornerRadius: 22))
        .overlay {
            RoundedRectangle(cornerRadius: 22)
                .stroke(decision.tone == .clear ? AppPalette.line : tint.opacity(0.32), lineWidth: 1)
        }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("today.bedtimeForecast")
        .accessibilityValue(L10n.format(
            "decision.bedtimeResidual",
            L10n.shortTime(bedtime),
            whole(estimate.fast),
            whole(estimate.slow)
        ))
        .animation(
            reduceMotion ? nil : .snappy(duration: 0.34),
            value: decision.title
        )
    }
}

private struct TimeWindowCard: View {
    @Environment(\.appPalette) private var AppPalette
    let selectedDrink: DrinkPreset
    let cutoff: Date
    let bedtime: Date
    let afterTotal: Double
    let dailyReference: Double

    private var progress: Double {
        min(1, afterTotal / dailyReference)
    }

    private var statusTitle: String {
        switch CaffeineEngine.dailyStatus(
            totalMg: afterTotal,
            referenceMg: dailyReference
        ) {
        case .below: L10n.text("仍在参考范围")
        case .approaching: L10n.text("接近每日参考量")
        case .reached: L10n.text("已到每日参考量")
        }
    }

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("今天的时间窗口")
                        .font(.caption2)
                        .foregroundStyle(AppPalette.inkSoft)
                    Text(statusTitle)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(AppPalette.ink)
                }
                Spacer()
                Text("估算范围")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(AppPalette.accentDark)
                    .padding(.horizontal, 9)
                    .frame(minHeight: 26)
                    .background(AppPalette.accentSoft, in: Capsule())
            }

            VStack(spacing: 12) {
                TimelineRow(
                    title: L10n.format("timeline.currentDrink", selectedDrink.localizedName),
                    value: selectedDrink.caffeineDisplay,
                    color: AppPalette.accent,
                    systemImage: "circle.fill"
                )
                TimelineRow(
                    title: "最晚时间估算",
                    value: L10n.shortTime(cutoff),
                    color: AppPalette.accent,
                    systemImage: "circle"
                )
                TimelineRow(
                    title: "计划入睡",
                    value: L10n.shortTime(bedtime),
                    color: AppPalette.warm,
                    systemImage: "circle.fill"
                )
            }

            Divider()
                .overlay(AppPalette.line)

            VStack(spacing: 9) {
                HStack {
                    Text("喝完后的今日总量")
                        .font(.caption)
                        .foregroundStyle(AppPalette.inkSoft)
                    Spacer()
                    Text(
                        "\(whole(afterTotal)) / \(whole(dailyReference)) mg"
                    )
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppPalette.ink)
                    .contentTransition(.numericText())
                }
                ProgressView(value: progress)
                    .tint(AppPalette.accent)
            }
        }
        .padding(18)
        .background(AppPalette.surface.opacity(0.94), in: RoundedRectangle(cornerRadius: 22))
        .overlay {
            RoundedRectangle(cornerRadius: 22)
                .stroke(AppPalette.line, lineWidth: 1)
        }
    }
}

private struct TimelineRow: View {
    @Environment(\.appPalette) private var AppPalette
    let title: String
    let value: String
    let color: Color
    let systemImage: String

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: systemImage)
                .font(.caption2)
                .foregroundStyle(color)
                .frame(width: 18)
            Text(L10n.text(title))
                .font(.caption)
                .foregroundStyle(AppPalette.inkSoft)
            Spacer()
            Text(value)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(AppPalette.ink)
        }
        .accessibilityElement(children: .combine)
    }
}

struct DrinkPickerSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.appPalette) private var AppPalette
    @EnvironmentObject private var store: CaffeineStore
    @Binding var selection: DrinkPreset?
    @State private var customName = ""
    @State private var customMg = "80"

    private var normalizedCustomName: String {
        customName.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var customCaffeineMg: Double? {
        Double(customMg.replacingOccurrences(of: ",", with: "."))
            .flatMap { $0 > 0 && $0 <= 1_000 ? $0 : nil }
    }

    private var canSaveCustomDrink: Bool {
        !normalizedCustomName.isEmpty && customCaffeineMg != nil
    }

    private var hidesRestaurantSectionForPackagedQA: Bool {
        #if DEBUG
        ProcessInfo.processInfo.arguments.contains("-qa-show-packaged-picker")
        #else
        false
        #endif
    }

    private var market: ProductMarket { store.localization.market }

    private var frequentDrinksForDisplay: [DrinkPreset] {
        Array(
            store.frequentDrinks(limit: .max)
                .filter {
                    DrinkPreset.isVisibleInPicker(
                        $0,
                        market: market
                    )
                }
                .prefix(5)
        )
    }

    private var commonPackagedDrinksForDisplay: [DrinkPreset] {
        DrinkPreset.commonPackagedDrinkPresets
    }

    private var countryPackagedDrinksForDisplay: [DrinkPreset] {
        DrinkPreset.countryPackagedDrinks(for: market)
    }

    private var countrySectionTitle: String {
        switch market {
        case .international: ""
        case .china: "中国大陆常见饮品"
        case .japan: "日本常见饮品"
        case .unitedStates: "美国常见饮品"
        }
    }

    private var countrySectionFooter: String {
        switch market {
        case .international:
            ""
        case .china:
            "china.catalogEvidence"
        case .japan:
            "这里只显示日本市场核对过的包装饮品，并保留当地日文商品名。"
        case .unitedStates:
            "这里只显示美国市场核对过的包装规格，并保留当地英文商品名与 fl oz 规格。"
        }
    }

    var body: some View {
        NavigationStack {
            List {
                let frequentDrinks = frequentDrinksForDisplay
                if !frequentDrinks.isEmpty {
                    Section {
                        ForEach(frequentDrinks) { drink in
                            Button {
                                selection = drink
                                dismiss()
                            } label: {
                                drinkRow(drink)
                            }
                            .accessibilityIdentifier("drinkPicker.drink.frequent.\(drink.id)")
                            .accessibilityAddTraits(selection?.id == drink.id ? .isSelected : [])
                        }
                    } header: {
                        Text("常用饮品")
                    } footer: {
                        Text("按记录次数排序，最多显示 5 个；同次数优先显示最近喝过的。")
                    }
                    .listRowBackground(AppPalette.accentSoft.opacity(0.72))
                }

                if !store.customDrinks.isEmpty {
                    Section {
                        ForEach(store.customDrinks) { drink in
                            Button {
                                selection = drink
                                dismiss()
                            } label: {
                                drinkRow(drink)
                            }
                            .accessibilityIdentifier("drinkPicker.drink.custom.\(drink.id)")
                            .accessibilityAddTraits(selection?.id == drink.id ? .isSelected : [])
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    store.deleteCustomDrink(drink)
                                    if selection?.id == drink.id {
                                        selection = nil
                                    }
                                } label: {
                                    Label("删除", systemImage: "trash")
                                }
                            }
                        }
                    } header: {
                        Text("我的饮品")
                    } footer: {
                        Text("向左轻扫可删除自己保存的饮品。")
                    }
                    .listRowBackground(AppPalette.accentSoft.opacity(0.72))
                }

                if !hidesRestaurantSectionForPackagedQA {
                    Section {
                        ForEach(DrinkPreset.quickEstimateFamilies) { family in
                            quickEstimateRow(family)
                        }
                    } header: {
                        Text("餐厅 / 咖啡店")
                    } footer: {
                        Text("点 S、M 或 L 立即选择。这里是跨品牌目安，咖啡按杯量或浓缩份数、茶饮按常见冲泡浓度估算。")
                    }
                    .listRowBackground(AppPalette.surfaceSoft)
                }

                Section {
                    ForEach(commonPackagedDrinksForDisplay) { drink in
                        Button {
                            selection = drink
                            dismiss()
                        } label: {
                            packagedDrinkRow(drink)
                        }
                        .accessibilityIdentifier("drinkPicker.drink.common.\(drink.id)")
                        .accessibilityAddTraits(selection?.id == drink.id ? .isSelected : [])
                    }
                } header: {
                    Text("通用瓶装与罐装")
                } footer: {
                    Text("无法确认具体品牌时使用的通用估算；包装标有咖啡因毫克数时请以包装为准。")
                }
                .listRowBackground(AppPalette.accentSoft.opacity(0.5))

                if !countryPackagedDrinksForDisplay.isEmpty {
                    Section {
                        ForEach(countryPackagedDrinksForDisplay) { drink in
                            Button {
                                selection = drink
                                dismiss()
                            } label: {
                                packagedDrinkRow(drink)
                            }
                            .accessibilityIdentifier("drinkPicker.drink.country.\(drink.id)")
                            .accessibilityAddTraits(selection?.id == drink.id ? .isSelected : [])
                        }
                    } header: {
                        Text(L10n.text(countrySectionTitle))
                    } footer: {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(L10n.text(countrySectionFooter))
                            if market == .china {
                                Link("中国茶饮检测来源（2023）", destination: URL(string: "https://www.sohu.com/a/727389518_100661")!)
                                Link("力保健中国配方与含量", destination: URL(string: "https://www.libaojian.cn/productKing2.html")!)
                            }
                        }
                    }
                    .listRowBackground(AppPalette.accentSoft.opacity(0.5))
                }

                Section {
                    TextField("饮品名称", text: $customName)
                        .accessibilityIdentifier("drinkPicker.customName")
                    TextField("咖啡因 mg", text: $customMg)
                        .keyboardType(.decimalPad)
                        .accessibilityIdentifier("drinkPicker.customCaffeine")
                    Button("保存并使用") {
                        guard
                            let mg = customCaffeineMg,
                            let drink = store.saveCustomDrink(
                                name: normalizedCustomName,
                                caffeineMg: mg
                            )
                        else { return }
                        selection = drink
                        dismiss()
                    }
                    .foregroundStyle(AppPalette.accentDark)
                    .disabled(!canSaveCustomDrink)
                    .accessibilityIdentifier("drinkPicker.saveCustom")
                } header: {
                    Text("自定义饮品")
                } footer: {
                    Text("保存后，下次可以从“我的饮品”直接选择。")
                }
                .listRowBackground(AppPalette.surfaceSoft)
            }
            .accessibilityIdentifier("drinkPicker.list")
            .scrollContentBackground(.hidden)
            .background(AppPalette.canvas)
            .navigationTitle("选择下一杯")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(AppPalette.canvas.opacity(0.92), for: .navigationBar)
        }
    }

    private func drinkRow(_ drink: DrinkPreset) -> some View {
        HStack {
            Text(drink.localizedName)
                .foregroundStyle(AppPalette.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.82)
                .allowsTightening(true)
            Spacer(minLength: 12)
            Text(drink.caffeineDisplay)
                .foregroundStyle(AppPalette.inkSoft)
                .fixedSize(horizontal: true, vertical: false)
            if selection?.id == drink.id {
                Image(systemName: "checkmark")
                    .foregroundStyle(AppPalette.accent)
            }
        }
        .frame(minHeight: 44)
        .contentShape(Rectangle())
    }

    private func packagedDrinkRow(_ drink: DrinkPreset) -> some View {
        HStack(spacing: 12) {
            Image(systemName: drink.id.contains("monster") || drink.id.contains("red-bull")
                ? "bolt.fill"
                : "waterbottle.fill")
                .font(.caption.weight(.semibold))
                .foregroundStyle(AppPalette.accentDark)
                .frame(width: 32, height: 32)
                .background(AppPalette.accentSoft, in: RoundedRectangle(cornerRadius: 10))

            VStack(alignment: .leading, spacing: 3) {
                Text(drink.localizedName)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppPalette.ink)
                    .lineLimit(2)
                    .minimumScaleFactor(0.82)
                if drink.id.hasPrefix("estimate-cn-tea-") {
                    Text("2023 年中国市场检测样本 · 估算")
                        .font(.caption2)
                        .foregroundStyle(AppPalette.inkSoft)
                }
            }

            Spacer(minLength: 8)

            Text(drink.caffeineDisplay)
                .font(.subheadline.monospacedDigit())
                .foregroundStyle(AppPalette.inkSoft)
                .fixedSize(horizontal: true, vertical: false)

            if selection?.id == drink.id {
                Image(systemName: "checkmark")
                    .foregroundStyle(AppPalette.accent)
            }
        }
        .frame(minHeight: 48)
        .contentShape(Rectangle())
    }

    private func quickEstimateRow(_ family: QuickDrinkFamily) -> some View {
        HStack(spacing: 10) {
            Text(family.localizedTitle)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(AppPalette.ink)
                .lineLimit(2)
                .minimumScaleFactor(0.85)
            .frame(maxWidth: .infinity, alignment: .leading)

            HStack(spacing: 6) {
                ForEach(family.options) { option in
                    Button {
                        selection = option.drink
                        dismiss()
                    } label: {
                        VStack(spacing: 0) {
                            Text(market.cupSizeLabel(option.size))
                                .font(.caption2.weight(.semibold))
                            if let volumeMl = option.drink.volumeMl {
                                Text(L10n.format(
                                    "drink.ml",
                                    String(Int(volumeMl.rounded()))
                                ))
                                .font(.system(size: 9.5, weight: .medium, design: .rounded))
                                .foregroundStyle(AppPalette.inkSoft)
                            }
                            Text(L10n.format(
                                "drink.mg",
                                String(Int(option.drink.caffeineMg.rounded()))
                            ))
                            .font(.caption2.monospacedDigit())
                        }
                        .foregroundStyle(
                            selection?.id == option.id
                                ? AppPalette.actionInk
                                : AppPalette.ink
                        )
                        .frame(width: 56, height: 54)
                        .background(
                            selection?.id == option.id
                                ? AppPalette.accentAction
                                : AppPalette.accentSoft.opacity(0.7),
                            in: RoundedRectangle(cornerRadius: 11)
                        )
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("drinkPicker.drink.quick.\(option.id)")
                    .accessibilityAddTraits(selection?.id == option.id ? .isSelected : [])
                    .accessibilityLabel(L10n.format(
                        "quickEstimate.accessibility",
                        family.localizedTitle,
                        market.cupSizeLabel(option.size),
                        String(Int((option.drink.volumeMl ?? 0).rounded())),
                        String(Int(option.drink.caffeineMg.rounded()))
                    ))
                }
            }
        }
        .padding(.vertical, 1)
    }
}

private struct HistoryDayGroup: Identifiable {
    let day: Date
    let records: [CaffeineIntake]

    var id: Date { day }
}

struct HistoryView: View {
    @EnvironmentObject private var store: CaffeineStore
    @Environment(\.appPalette) private var AppPalette
    @State private var deletedRecord: CaffeineStore.DeletedRecord?
    @State private var pendingDeletion: CaffeineIntake?
    @State private var showsDeletionConfirmation = false
    @State private var showsDeletionExpired = false

    private var dayGroups: [HistoryDayGroup] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: store.allRecords) {
            calendar.startOfDay(for: $0.takenAt)
        }
        return grouped
            .map { day, records in
                HistoryDayGroup(
                    day: day,
                    records: records.sorted { $0.takenAt > $1.takenAt }
                )
            }
            .sorted { $0.day > $1.day }
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                AppPalette.canvas.ignoresSafeArea()

                TimelineView(.periodic(from: .now, by: 60)) { timeline in
                    Group {
                        if store.allRecords.isEmpty {
                            ContentUnavailableView {
                                Label("还没有咖啡因记录", systemImage: "cup.and.saucer")
                            } description: {
                                Text("回到“今天”记录一杯，之后可以在这里长期查看。")
                            }
                        } else {
                            List {
                                Section {
                                    Label("历史记录保存在这台设备", systemImage: "lock.fill")
                                        .font(.subheadline.weight(.semibold))
                                } footer: {
                                    Text("除非清除本机数据，记录不会自动消失；记录后 1 小时内可以左滑删除。")
                                }
                                .listRowBackground(AppPalette.accentSoft.opacity(0.62))

                                ForEach(dayGroups) { group in
                                    Section {
                                        ForEach(group.records) { intake in
                                            historyRow(intake, now: timeline.date)
                                        }
                                    } header: {
                                        HStack {
                                            Text(dayTitle(group.day))
                                            Spacer()
                                            Text(L10n.format(
                                                "history.daySummary",
                                                group.records.count,
                                                whole(CaffeineEngine.total(group.records))
                                            ))
                                            .font(.caption2.monospacedDigit())
                                            .foregroundStyle(AppPalette.inkSoft)
                                        }
                                    }
                                }
                            }
                            .scrollContentBackground(.hidden)
                        }
                    }
                }

                if let deletedRecord {
                    HStack {
                        Text("记录已删除")
                            .font(.caption)
                        Spacer()
                        Button("撤销") {
                            store.restore(deletedRecord)
                            self.deletedRecord = nil
                        }
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(AppPalette.accentSoft)
                        .accessibilityIdentifier("history.undo")
                    }
                    .padding(.horizontal, 15)
                    .frame(minHeight: 48)
                    .background(AppPalette.ink, in: RoundedRectangle(cornerRadius: 15))
                    .foregroundStyle(.white)
                    .padding(16)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .navigationTitle("咖啡因记录")
            .toolbarBackground(AppPalette.canvas.opacity(0.92), for: .navigationBar)
            .alert("确认删除这条记录？", isPresented: $showsDeletionConfirmation, presenting: pendingDeletion) { intake in
                Button("取消", role: .cancel) {
                    pendingDeletion = nil
                }
                .accessibilityIdentifier("history.cancelDelete")
                Button("删除", role: .destructive) {
                    deleteRecord(intake)
                    pendingDeletion = nil
                }
                .accessibilityIdentifier("history.confirmDelete")
            } message: { intake in
                Text(L10n.format(
                    "history.deleteConfirmationDetail",
                    intake.displayName,
                    L10n.shortTime(intake.takenAt),
                    intake.caffeineDisplay
                ))
            }
            .alert("已超过 1 小时，无法删除", isPresented: $showsDeletionExpired) {
                Button("好", role: .cancel) {}
            }
        }
    }

    private func historyRow(_ intake: CaffeineIntake, now: Date) -> some View {
        let canDelete = store.canDelete(intake, at: now)

        return HStack(spacing: 13) {
            Text(L10n.shortTime(intake.takenAt))
                .font(.caption.weight(.semibold))
                .foregroundStyle(AppPalette.accentDark)
                .frame(width: 48, alignment: .leading)

            VStack(alignment: .leading, spacing: 3) {
                Text(intake.displayName)
                    .font(.subheadline.weight(.semibold))
                Text(intake.caffeineDisplay)
                    .font(.caption)
                    .foregroundStyle(AppPalette.inkSoft)
            }

            Spacer()

            if canDelete {
                Button(role: .destructive) {
                    requestDeletion(intake)
                } label: {
                    Text("可删除")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(AppPalette.accentDark)
                        .frame(minWidth: 44, minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.borderless)
                .accessibilityLabel("删除")
                .accessibilityIdentifier("history.delete.\(intake.id.uuidString)")
            } else {
                Image(systemName: "lock.fill")
                    .font(.caption2)
                    .foregroundStyle(AppPalette.inkSoft.opacity(0.72))
                    .accessibilityLabel("已超过 1 小时，无法删除")
                    .accessibilityIdentifier("history.locked.\(intake.id.uuidString)")
            }
        }
        .frame(minHeight: 54)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("history.row.\(intake.id.uuidString)")
        .swipeActions {
            if canDelete {
                // A destructive swipe role can visually remove the row before
                // the user confirms. Only the alert's final action is destructive.
                Button {
                    requestDeletion(intake)
                } label: {
                    Label("删除", systemImage: "trash")
                }
                .tint(AppPalette.danger)
                .accessibilityIdentifier("history.swipeDelete.\(intake.id.uuidString)")
            }
        }
        .accessibilityHint(canDelete ? "1 小时内可删除" : "已超过 1 小时，无法删除")
        .listRowBackground(AppPalette.surfaceSoft)
    }

    private func requestDeletion(_ intake: CaffeineIntake) {
        pendingDeletion = intake
        showsDeletionConfirmation = true
    }

    private func deleteRecord(_ intake: CaffeineIntake) {
        // Check again at confirmation, including time spent with the alert open.
        guard let deletedRecord = store.delete(intake, at: .now) else {
            showsDeletionExpired = true
            return
        }
        self.deletedRecord = deletedRecord
    }

    private func dayTitle(_ day: Date) -> String {
        let calendar = Calendar.current
        if calendar.isDateInToday(day) {
            return L10n.text("今天")
        }
        if calendar.isDateInYesterday(day) {
            return L10n.text("昨天")
        }
        return L10n.historyDate(day)
    }
}

private struct TrendsView: View {
    @EnvironmentObject private var store: CaffeineStore
    @Environment(\.appPalette) private var AppPalette
    @State private var period = TrendPeriod.week
    @State private var showsAnnualReport = false

    private var summary: CaffeineTrendSummary {
        CaffeineTrendEngine.summarize(
            records: store.records,
            profile: store.profile,
            period: period,
            endDate: store.calculationDate
        )
    }

    private var dailyReference: Double {
        CaffeineEngine.referenceLimits(for: store.profile).dailyMg
    }

    private let metricColumns = [
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10),
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                AppPalette.canvas.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 14) {
                        Picker("统计周期", selection: $period) {
                            Text("7 天").tag(TrendPeriod.week)
                            Text("30 天").tag(TrendPeriod.month)
                        }
                        .pickerStyle(.segmented)

                        if summary.recordedDayCount == 0 {
                            ContentUnavailableView(
                                "还没有趋势数据",
                                systemImage: "chart.xyaxis.line",
                                description: Text("记录第一杯后，这里会生成摄入与睡前残留趋势。")
                            )
                            .frame(minHeight: 420)
                        } else {
                            trendContent
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.vertical, 12)
                }
                .scrollIndicators(.hidden)
            }
            .navigationTitle("趋势")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showsAnnualReport = true
                    } label: {
                        Label(L10n.text("年度报告"), systemImage: "calendar")
                    }
                    .accessibilityIdentifier("annualReport.open")
                }
            }
            .sheet(isPresented: $showsAnnualReport) {
                AnnualReportView(records: store.records, theme: store.theme, now: store.calculationDate)
            }
            .toolbarBackground(AppPalette.canvas.opacity(0.92), for: .navigationBar)
        }
    }

    private var trendContent: some View {
        VStack(spacing: 14) {
            LazyVGrid(columns: metricColumns, spacing: 10) {
                TrendMetricCard(
                    title: "日均摄入",
                    value: L10n.format("%.0f mg", summary.averageDailyMg),
                    detail: L10n.format("按全部 %d 天计算", period.dayCount)
                )
                TrendMetricCard(
                    title: "常喝时段",
                    value: timeBandTitle(summary.mostCommonTimeBand),
                    detail: L10n.format("共 %d 次记录", store.recordsInTrendPeriod(period, now: store.calculationDate).count)
                )
                TrendMetricCard(
                    title: "睡前平均残留",
                    value: L10n.format("%.0f mg", summary.averageBedtimeResidualMg),
                    detail: L10n.format("统计 %d 个记录日", summary.recordedDayCount)
                )
                TrendMetricCard(
                    title: "达到每日参考量",
                    value: L10n.format("%d 天", summary.daysAtOrAboveReference),
                    detail: L10n.format("每日参考 %.0f mg", dailyReference)
                )
            }

            TrendChartCard(title: "每日摄入", subtitle: "柱形越高，代表当天记录的总量越多") {
                Chart {
                    ForEach(summary.days) { day in
                        BarMark(
                            x: .value("日期", day.date, unit: .day),
                            y: .value("咖啡因 mg", day.totalMg)
                        )
                        .foregroundStyle(AppPalette.accent.gradient)
                        .cornerRadius(3)
                    }
                    RuleMark(y: .value("每日参考", dailyReference))
                        .foregroundStyle(AppPalette.danger.opacity(0.7))
                        .lineStyle(StrokeStyle(lineWidth: 1, dash: [5, 4]))
                }
                .chartYAxis {
                    AxisMarks(position: .leading) {
                        AxisGridLine().foregroundStyle(AppPalette.line.opacity(0.65))
                        AxisValueLabel()
                    }
                }
                .chartXAxis {
                    AxisMarks(values: .automatic(desiredCount: period == .week ? 7 : 5)) {
                        AxisValueLabel(format: .dateTime.month(.defaultDigits).day())
                    }
                }
                .frame(height: 190)
            }

            TrendChartCard(title: "睡前残留趋势", subtitle: "按当前资料中的通常入睡时间估算") {
                Chart {
                    ForEach(summary.days.filter { $0.recordCount > 0 }) { day in
                        LineMark(
                            x: .value("日期", day.date, unit: .day),
                            y: .value("睡前残留 mg", day.bedtimeResidualMg)
                        )
                        .foregroundStyle(AppPalette.warm)
                        .interpolationMethod(.catmullRom)
                        .lineStyle(StrokeStyle(lineWidth: 2.5, lineCap: .round))

                        PointMark(
                            x: .value("日期", day.date, unit: .day),
                            y: .value("睡前残留 mg", day.bedtimeResidualMg)
                        )
                        .foregroundStyle(AppPalette.warm)
                    }
                    RuleMark(y: .value("睡前参考线", CaffeineEngine.bedtimeReferenceMg))
                        .foregroundStyle(AppPalette.danger.opacity(0.75))
                        .lineStyle(StrokeStyle(lineWidth: 1, dash: [5, 4]))
                        .annotation(position: .top, alignment: .trailing) {
                            Text(L10n.format("睡前参考 %.0f mg", CaffeineEngine.bedtimeReferenceMg))
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(AppPalette.danger)
                        }
                }
                .chartYAxis {
                    AxisMarks(position: .leading) {
                        AxisGridLine().foregroundStyle(AppPalette.line.opacity(0.65))
                        AxisValueLabel()
                    }
                }
                .chartXAxis {
                    AxisMarks(values: .automatic(desiredCount: period == .week ? 7 : 5)) {
                        AxisValueLabel(format: .dateTime.month(.defaultDigits).day())
                    }
                }
                .frame(height: 190)
            }

            Text("日均摄入包含没有记录的日期；睡前平均残留只统计有记录的日期，并按当前资料中的通常入睡时间估算。")
                .font(.caption)
                .foregroundStyle(AppPalette.inkSoft)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 2)
        }
    }

    private func timeBandTitle(_ band: IntakeTimeBand?) -> String {
        guard let band else { return L10n.text("—") }
        switch band {
        case .morning: return L10n.text("清晨 05–09")
        case .lateMorning: return L10n.text("上午 09–12")
        case .afternoon: return L10n.text("下午 12–17")
        case .evening: return L10n.text("傍晚 17–21")
        case .night: return L10n.text("夜间 21–05")
        }
    }
}

private extension CaffeineStore {
    func recordsInTrendPeriod(_ period: TrendPeriod, now: Date = .now) -> [CaffeineIntake] {
        let calendar = Calendar.current
        let end = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: now)) ?? now
        let start = calendar.date(byAdding: .day, value: -period.dayCount, to: end) ?? .distantPast
        return records.filter { $0.takenAt >= start && $0.takenAt < end }
    }
}

private struct TrendMetricCard: View {
    @Environment(\.appPalette) private var AppPalette
    let title: LocalizedStringKey
    let value: String
    let detail: String

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title)
                .font(.caption)
                .foregroundStyle(AppPalette.inkSoft)
            Text(value)
                .font(.title3.weight(.bold))
                .foregroundStyle(AppPalette.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
            Text(detail)
                .font(.caption2)
                .foregroundStyle(AppPalette.inkSoft)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity, minHeight: 92, alignment: .leading)
        .padding(14)
        .background(AppPalette.surfaceSoft, in: RoundedRectangle(cornerRadius: 18))
        .overlay {
            RoundedRectangle(cornerRadius: 18).stroke(AppPalette.line, lineWidth: 1)
        }
    }
}

private struct TrendChartCard<Content: View>: View {
    @Environment(\.appPalette) private var AppPalette
    let title: LocalizedStringKey
    let subtitle: LocalizedStringKey
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(AppPalette.ink)
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(AppPalette.inkSoft)
            }
            content
        }
        .padding(16)
        .background(AppPalette.surface, in: RoundedRectangle(cornerRadius: 22))
        .overlay {
            RoundedRectangle(cornerRadius: 22).stroke(AppPalette.line, lineWidth: 1)
        }
    }
}

struct ProfileView: View {
    @EnvironmentObject private var store: CaffeineStore
    @Environment(\.appPalette) private var AppPalette
    let onReset: () -> Void
    @State private var age = ""
    @State private var bedtime = Date()
    @State private var wakeTime = Date()
    @State private var weight = ""
    @State private var smokingLevel = SmokingLevel.none
    @State private var usesEstrogenMedication = false
    @State private var reproductiveStatus = ReproductiveStatus.notApplicable
    @State private var hasLiverCondition = false
    @State private var usesKnownInteractingMedication = false
    @State private var saved = false
    @State private var showsDeleteConfirmation = false
    @State private var showsExporter = false

    private var ageValue: Int? {
        Int(age).flatMap { (18...100).contains($0) ? $0 : nil }
    }

    private var weightValue: Double? {
        Double(weight.replacingOccurrences(of: ",", with: "."))
            .flatMap { (30...300).contains($0) ? $0 : nil }
    }

    private var canSave: Bool {
        (age.isEmpty || ageValue != nil) && (weight.isEmpty || weightValue != nil)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack {
                        TextField("年龄", text: $age)
                            .keyboardType(.numberPad)
                            .accessibilityIdentifier("profile.age")
                        Text("岁")
                            .foregroundStyle(AppPalette.inkSoft)
                    }
                    HStack {
                        TextField("体重", text: $weight)
                            .keyboardType(.decimalPad)
                            .accessibilityIdentifier("profile.weight")
                        Text("kg")
                            .foregroundStyle(AppPalette.inkSoft)
                    }
                    DatePicker(
                        "通常几点睡",
                        selection: $bedtime,
                        displayedComponents: .hourAndMinute
                    )
                    DatePicker(
                        "通常几点起",
                        selection: $wakeTime,
                        displayedComponents: .hourAndMinute
                    )
                } header: {
                    Text("你的基准（选填）")
                } footer: {
                    Text("年龄和体重可留空。估算仅供健康成年人参考，不是医疗建议。")
                }
                .listRowBackground(AppPalette.surfaceSoft)

                Section {
                    Picker("卷烟", selection: $smokingLevel) {
                        ForEach(SmokingLevel.allCases) { level in
                            Text(level.title).tag(level)
                        }
                    }
                    Toggle("含雌激素的避孕药或激素治疗", isOn: $usesEstrogenMedication)
                    Picker("妊娠与哺乳", selection: $reproductiveStatus) {
                        ForEach(ReproductiveStatus.allCases) { status in
                            Text(status.title).tag(status)
                        }
                    }
                } header: {
                    Text("代谢影响因素")
                } footer: {
                    Text("卷烟、含雌激素药物与妊娠阶段会调整半衰期中心和范围；体重只调整剂量参考。")
                }
                .listRowBackground(AppPalette.surfaceSoft)

                Section {
                    Toggle("医生告知我有肝功能问题", isOn: $hasLiverCondition)
                    Toggle("药物会影响咖啡因代谢", isOn: $usesKnownInteractingMedication)
                } header: {
                    Text("模型适用边界")
                } footer: {
                    Text("勾选后仍可记录，但 App 不会给出“现在可以喝”的结论。")
                }
                .listRowBackground(AppPalette.surfaceSoft)

                Section {
                    Button {
                        saveProfile()
                    } label: {
                        Label("保存资料", systemImage: "checkmark.circle.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(AppPrimaryButtonStyle(palette: AppPalette))
                    .disabled(!canSave)
                    .accessibilityIdentifier("profile.save")
                } footer: {
                    if !canSave {
                        Text("如填写，年龄需为 18–100 岁，体重需为 30–300 kg。")
                            .foregroundStyle(AppPalette.danger)
                    }
                }
                .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                .listRowBackground(Color.clear)

                Section {
                    Picker(
                        "语言与饮品地区",
                        selection: Binding(
                            get: { store.localizationPreference },
                            set: { store.updateLocalizationPreference($0) }
                        )
                    ) {
                        ForEach(LocalizationPreference.allCases) { preference in
                            Text(L10n.text(preference.titleKey))
                                .tag(preference)
                        }
                    }
                } header: {
                    Text("语言与地区")
                } footer: {
                    Text("跟随系统会同时读取系统语言与地区。未完成当地饮品调研的地区只显示国际通用目录，不会套用其他国家的品牌数据。")
                }
                .listRowBackground(AppPalette.surfaceSoft)

                Section {
                    ForEach(AppTheme.allCases) { theme in
                        Button {
                            store.updateTheme(theme)
                            AppIconManager.apply(theme)
                        } label: {
                            HStack(spacing: 12) {
                                ThemeSwatches(theme: theme)

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(theme.title)
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(AppPalette.ink)
                                    Text(theme.subtitle)
                                        .font(.caption)
                                        .foregroundStyle(AppPalette.inkSoft)
                                }

                                Spacer()

                                if store.theme == theme {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundStyle(AppPalette.accentDark)
                                }
                            }
                            .frame(minHeight: 48)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .listRowBackground(
                            store.theme == theme
                                ? AppPalette.accentSoft
                                : AppPalette.surfaceSoft
                        )
                        .accessibilityLabel(theme.title)
                        .accessibilityValue(
                            store.theme == theme ? L10n.text("已选择") : theme.subtitle
                        )
                    }
                } header: {
                    Text("外观")
                } footer: {
                    Text("主题与桌面图标会一起切换，只保存在这台设备。iOS 会显示一次图标更改确认。")
                }

                Section("计算依据") {
                    Link(
                        "EFSA 咖啡因安全评估",
                        destination: URL(string: "https://www.efsa.europa.eu/en/topics/topic/caffeine")!
                    )
                    Link(
                        "咖啡因药代动力学系统分析",
                        destination: URL(string: "https://pmc.ncbi.nlm.nih.gov/articles/PMC8914174/")!
                    )
                }
                .listRowBackground(AppPalette.surfaceSoft)

                Section {
                    Button {
                        showsExporter = true
                    } label: {
                        Label("导出记录 CSV", systemImage: "square.and.arrow.up")
                    }
                    .accessibilityIdentifier("profile.exportCSV")
                    NavigationLink {
                        PrivacyPolicyView()
                    } label: {
                        Label("隐私政策", systemImage: "hand.raised.fill")
                    }
                    .accessibilityIdentifier("profile.privacy")

                    Button(role: .destructive) {
                        showsDeleteConfirmation = true
                    } label: {
                        Label("删除所有本机数据", systemImage: "trash")
                    }
                } header: {
                    Text("隐私与数据")
                } footer: {
                    Text("个人资料和记录仅保存在本机。删除 App 或清除数据前，可导出记录 CSV。")
                }
                .listRowBackground(AppPalette.surfaceSoft)
            }
            .scrollContentBackground(.hidden)
            .background(AppPalette.canvas)
            .navigationTitle("我的")
            .toolbarBackground(AppPalette.canvas.opacity(0.92), for: .navigationBar)
            .onAppear {
                age = store.profile.ageYears.map(String.init) ?? ""
                weight = store.profile.weightKg.map { String(format: "%.1f", $0) } ?? ""
                bedtime = time(
                    hour: store.profile.bedtimeHour,
                    minute: store.profile.bedtimeMinute
                )
                wakeTime = time(
                    hour: store.profile.wakeHour,
                    minute: store.profile.wakeMinute
                )
                smokingLevel = store.profile.smokingLevel
                usesEstrogenMedication = store.profile.usesEstrogenMedication
                reproductiveStatus = store.profile.reproductiveStatus
                hasLiverCondition = store.profile.hasLiverCondition
                usesKnownInteractingMedication = store.profile.usesKnownInteractingMedication
            }
            .sensoryFeedback(.success, trigger: saved)
            .confirmationDialog(
                "删除所有本机数据？",
                isPresented: $showsDeleteConfirmation,
                titleVisibility: .visible
            ) {
                Button("永久删除", role: .destructive) {
                    AppIconManager.resetToPrimary()
                    store.deleteAllLocalData()
                    onReset()
                }
                Button("取消", role: .cancel) {}
            } message: {
                Text("这会删除咖啡因记录、自定义饮品、个人资料和主题设置，且无法撤销。")
            }
            .fileExporter(
                isPresented: $showsExporter,
                document: CaffeineCSVDocument(text: CaffeineExport.csv(records: store.allRecords)),
                contentType: .commaSeparatedText,
                defaultFilename: "caffeine-rhythm-\(Date.now.formatted(.iso8601.year().month().day()))"
            ) { _ in }
        }
    }

    private func time(hour: Int, minute: Int) -> Date {
        Calendar.current.date(
            bySettingHour: hour,
            minute: minute,
            second: 0,
            of: .now
        ) ?? .now
    }

    private func saveProfile() {
        guard canSave else { return }
        let bedtimeParts = Calendar.current.dateComponents([.hour, .minute], from: bedtime)
        let wakeParts = Calendar.current.dateComponents([.hour, .minute], from: wakeTime)
        store.updateProfile(
            CaffeineProfile(
                ageYears: ageValue,
                bedtimeHour: bedtimeParts.hour ?? 23,
                bedtimeMinute: bedtimeParts.minute ?? 0,
                wakeHour: wakeParts.hour ?? 7,
                wakeMinute: wakeParts.minute ?? 0,
                weightKg: weightValue,
                smokingLevel: smokingLevel,
                usesEstrogenMedication: usesEstrogenMedication,
                reproductiveStatus: reproductiveStatus,
                hasLiverCondition: hasLiverCondition,
                usesKnownInteractingMedication: usesKnownInteractingMedication
            )
        )
        saved.toggle()
    }
}

private struct PrivacyPolicyView: View {
    @Environment(\.appPalette) private var AppPalette

    var body: some View {
        List {
            Section("我们保存什么") {
                Text("年龄、体重、通常作息、你主动选择的代谢影响因素、自定义饮品、咖啡因记录和主题设置。")
                Text("这些资料只用于在设备上生成咖啡因总量、剩余量范围和睡前影响估算。")
            }

            Section("资料如何处理") {
                Label("个人资料和饮用记录仅保存在本机。", systemImage: "iphone")
                    .accessibilityIdentifier("privacy.localStorage")
                Label("不接入广告或第三方分析 SDK", systemImage: "eye.slash")
                Label("不用于跟踪或出售", systemImage: "person.crop.circle.badge.xmark")
            }

            Section("保留与删除") {
                Text("资料会保留到你删除 App 或在“我的 → 隐私与数据”中选择“删除所有本机数据”为止。")
                Text("年度报告在本机生成。只有你主动导出 CSV 或分享报告时，数据才会发送至你选择的位置。")
            }

            Section("健康信息说明") {
                Text("本 App 提供基于公开研究的估算与参考范围，不提供诊断、治疗或个体医疗建议。出现不适、妊娠或哺乳、肝功能问题，或正在使用可能影响咖啡因代谢的药物时，请咨询医生或药师。")
            }

            Section {
                Text("2026-12-16")
                    .foregroundStyle(AppPalette.inkSoft)
            }
        }
        .scrollContentBackground(.hidden)
        .background(AppPalette.canvas)
        .navigationTitle("隐私政策")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct ThemeSwatches: View {
    let theme: AppTheme

    private var colors: [Color] {
        let palette = theme.palette
        return [palette.canvas, palette.accent, palette.warm]
    }

    var body: some View {
        HStack(spacing: -5) {
            ForEach(Array(colors.enumerated()), id: \.offset) { _, color in
                Circle()
                    .fill(color)
                    .frame(width: 25, height: 25)
                    .overlay {
                        Circle().stroke(.black.opacity(0.07), lineWidth: 0.5)
                    }
            }
        }
        .frame(width: 56, alignment: .leading)
        .accessibilityHidden(true)
    }
}
