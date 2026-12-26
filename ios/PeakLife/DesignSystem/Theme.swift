import SwiftUI

// MARK: - Palette (warm paper, ink text, one deep-green accent)
// Mirrors web/theme.css. Change tokens here, every screen follows.

enum AppColor {
    static let canvas = Color(hex: 0xF4F2EC)
    static let canvasLift = Color(hex: 0xEFEDE6)
    static let card = Color(hex: 0xFFFFFF)
    static let cardElevated = Color(hex: 0xFFFFFF)

    /// Filled quiet blocks: stat tiles, chips, icon wells.
    static let wash = Color(hex: 0xEEEAE3)

    /// Soft card shadow. One value, used sparingly.
    static let shadow = Color.black.opacity(0.05)

    /// Dedicated surface for sheets.
    static let sheet = Color(hex: 0xF4F2EC)

    /// Dark surface, used only where it helps: photo scrims and dark blocks.
    static let inkSurface = Color(hex: 0x171915)

    static let stroke = Color.black.opacity(0.10)
    static let strokeStrong = Color.black.opacity(0.16)

    static let textPrimary = Color(hex: 0x141613)
    static let textSecondary = Color(hex: 0x5B6058)
    static let textTertiary = Color(hex: 0x8A8E85)
    static let inkOnAccent = Color.white

    /// One signature accent.
    static let accent = Color(hex: 0x33513A)
    static let accentBright = Color(hex: 0x476D4E)
    static let accentDeep = Color(hex: 0x24392A)
    static let accentSoft = Color(hex: 0xE8EFE3)

    // Muted pillar tones, for data only.
    static let body = Color(hex: 0x33513A)
    static let sleep = Color(hex: 0x4C6285)
    static let diet = Color(hex: 0xA4703F)
    static let mind = Color(hex: 0x7C6088)

    static let water = Color(hex: 0x3D6E74)
    static let danger = Color(hex: 0xA9433C)
}

extension Color {
    init(hex: UInt32, alpha: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: alpha
        )
    }
}

// MARK: - Imagery
// Photographs carry white text, so they keep one dark scrim. No blur, no rim.

enum Glass {
    static let photoScrim = LinearGradient(
        stops: [
            .init(color: Color(hex: 0x0C0E0B).opacity(0.0), location: 0.0),
            .init(color: Color(hex: 0x0C0E0B).opacity(0.28), location: 0.56),
            .init(color: Color(hex: 0x0C0E0B).opacity(0.82), location: 1.0)
        ],
        startPoint: .top,
        endPoint: .bottom
    )

    static let rim = Color.black.opacity(0.10)
    static let rimSoft = Color.black.opacity(0.08)

    static let fill = Color.white
    static let fillStrong = Color.white
    static let fillQuiet = Color(hex: 0xF1EEE7)
    static let base = Color.white
    static let baseSolid = Color.white
    static let sheen = Color.white
}

// MARK: - Layout (4pt grid, restrained radii)

enum Layout {
    static let screenPadding: CGFloat = 20
    static let cardRadius: CGFloat = 20
    static let cardPadding: CGFloat = 20
    static let sectionSpacing: CGFloat = 16
    static let minTap: CGFloat = 44

    // Radius scale
    static let radiusXS: CGFloat = 10
    static let radiusSM: CGFloat = 14
    static let radiusMD: CGFloat = 16
    static let radiusLG: CGFloat = 22
    static let radiusXL: CGFloat = 28

    // Nested radii
    static let nestedPadding: CGFloat = 14
    static let nestedRadius: CGFloat = 14

    // Spacing scale
    static let sp1: CGFloat = 4
    static let sp2: CGFloat = 8
    static let sp3: CGFloat = 12
    static let sp4: CGFloat = 16
    static let sp5: CGFloat = 20
    static let sp6: CGFloat = 24
    static let sp7: CGFloat = 28
    static let sp8: CGFloat = 32
}

// MARK: - Type scale (SF Pro, tight display tracking)

enum TypeScale {
    static let displayXL: CGFloat = 34
    static let displayL: CGFloat = 30
    static let displayM: CGFloat = 24
    static let title: CGFloat = 20
    static let body: CGFloat = 15
    static let small: CGFloat = 13
    static let micro: CGFloat = 11
    static let nano: CGFloat = 9
}

// MARK: - Motion (short, quiet)

enum Motion {
    /// 160 ms press response.
    static let fast = Animation.spring(duration: 0.16, bounce: 0)
    /// 280 ms default transition.
    static let base = Animation.spring(duration: 0.28, bounce: 0.05)
    /// 320 ms settle.
    static let settle = Animation.spring(duration: 0.32, bounce: 0.04)
    /// 380 ms screen-level change.
    static let slow = Animation.spring(duration: 0.38, bounce: 0.02)

    // Legacy names used across the app, re-pointed at the new curves.
    static let spring = base
    static let snappy = fast
    static let gentle = slow
    static let sweep = Animation.easeOut(duration: 0.7)
}

// MARK: - Type helpers

extension Font {
    /// Screen titles and big numerals: tight tracking applied by the view.
    static func display(_ size: CGFloat, _ weight: Font.Weight = .semibold) -> Font {
        .system(size: size, weight: weight, design: .default)
    }

    /// Numerals stay tabular so live values never shift layout.
    static func number(_ size: CGFloat, _ weight: Font.Weight = .medium) -> Font {
        .system(size: size, weight: weight, design: .default).monospacedDigit()
    }
}

// MARK: - Haptics

enum Haptics {
    enum ImpactStyle { case light, medium, heavy }

    static func impact(_ style: ImpactStyle) {
        #if canImport(UIKit)
        switch style {
        case .light:
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        case .medium:
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        case .heavy:
            UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
        }
        #endif
    }

    static func success() {
        #if canImport(UIKit)
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        #endif
    }
}

// MARK: - Copy

enum Copy {
    static let appName = "PeakLife"
    static let tagline = "One score for body, sleep, food and mind."
}
