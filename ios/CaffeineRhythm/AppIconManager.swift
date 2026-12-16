import UIKit

extension AppTheme {
    var alternateIconName: String? {
        switch self {
        case .peachMilk: "AppIconPeachMilk"
        case .grapefruit: "AppIconGrapefruit"
        case .apricot: "AppIconApricot"
        case .mistBlue: nil
        case .sage: "AppIconSage"
        }
    }
}

@MainActor
enum AppIconManager {
    static func apply(_ theme: AppTheme) {
        let application = UIApplication.shared
        guard application.supportsAlternateIcons else { return }
        guard application.alternateIconName != theme.alternateIconName else { return }
        application.setAlternateIconName(theme.alternateIconName)
    }

    static func resetToPrimary() {
        let application = UIApplication.shared
        guard application.supportsAlternateIcons else { return }
        guard application.alternateIconName != nil else { return }
        application.setAlternateIconName(nil)
    }
}
