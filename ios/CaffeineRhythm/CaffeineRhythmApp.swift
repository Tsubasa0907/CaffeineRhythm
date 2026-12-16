import SwiftUI

@main
struct CaffeineRhythmApp: App {
    @StateObject private var store = CaffeineStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .environment(\.locale, store.localization.locale)
                .id(store.localizationPreference)
        }
    }
}
