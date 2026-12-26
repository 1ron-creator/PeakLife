import SwiftUI

// MARK: - Palette (dark first, lime accent)
// Mirrors web/theme.css. Change tokens here, every screen follows.

enum AppColor {
    static let canvas = Color(hex: 0x070807)
    static let canvasLift = Color(hex: 0x0A0C0B)
    static let card = Color(hex: 0x111413)
    static let cardElevated = Color(hex: 0x181C1A)

    /// Dedicated surface for sheets: clear, but text stays legible over photos.
    static let sheet = Color(hex: 0x090B09)

    static let stroke = Color.white.opacity(0.10)
    static let strokeStrong = Color.white.opacity(0.20)

    static let textPrimary = Color.white
    static let textSecondary = Color.white.opacity(0.68)   // AA on canvas
    static let textTertiary = Color.white.opacity(0.54)    // AA for small labels
    static let inkOnAccent = Color(hex: 0x070A02)

    /// Lime action color from the PeakLife brief.
    static let accent = Color(hex: 0xC6F24E)
    static let accentBright = Color(hex: 0xD9FF74)
    static let accentDeep = Color(hex: 0x9BD62F)

    // Pillars
    static let body = Color(hex: 0xC6F24E)
    static let sleep = Color(hex: 0x8FA8FF)
    static let diet = Color(hex: 0xFFB35C)
    static let mind = Color(hex: 0xC894FF)

    static let water = Color(hex: 0x6FDFE9)
    static let danger = Color(hex: 0xFF6B6B)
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

// MARK: - Crystal glass material
// Three stacked layers, same order as the web build:
// dark base -> translucent white fill -> 1px specular rim.
// A system material sits under them to scatter the photo (low blur, sharp photo).

enum Glass {
    /// Blur budget, 6–14 pt. The system material stays near this range.
    static let blurBudget: CGFloat = 12
    static let saturation: Double = 1.45

    static let base = LinearGradient(
        colors: [Color(hex: 0x090C0A).opacity(0.36), Color(hex: 0x090C0A).opacity(0.54)],
        startPoint: .top,
        endPoint: .bottom
    )

    /// For surfaces that carry text over bright imagery.
    static let baseSolid = LinearGradient(
        colors: [Color(hex: 0x060807).opacity(0.80), Color(hex: 0x060807).opacity(0.90)],
        startPoint: .top,
        endPoint: .bottom
    )

    static let fill = LinearGradient(
        stops: [
            .init(color: Color.white.opacity(0.075), location: 0.0),
            .init(color: Color.white.opacity(0.022), location: 0.46),
            .init(color: Color.white.opacity(0.038), location: 1.0)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let fillStrong = LinearGradient(
        stops: [
            .init(color: Color.white.opacity(0.10), location: 0.0),
            .init(color: Color.white.opacity(0.038), location: 0.48),
            .init(color: Color.white.opacity(0.056), location: 1.0)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let fillQuiet = LinearGradient(
        stops: [
            .init(color: Color.white.opacity(0.052), location: 0.0),
            .init(color: Color.white.opacity(0.018), location: 0.60),
            .init(color: Color.white.opacity(0.028), location: 1.0)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    /// Razor-thin specular rim: bright top edge, cool dispersion at the bottom.
    static let rim = LinearGradient(
        stops: [
            .init(color: Color.white.opacity(0.86), location: 0.0),
            .init(color: Color.white.opacity(0.20), location: 0.22),
            .init(color: Color.white.opacity(0.05), location: 0.60),
            .init(color: Color(hex: 0xAAE8FF).opacity(0.34), location: 1.0)
        ],
        startPoint: .top,
        endPoint: .bottom
    )

    static let rimSoft = LinearGradient(
        stops: [
            .init(color: Color.white.opacity(0.50), location: 0.0),
            .init(color: Color.white.opacity(0.08), location: 0.30),
            .init(color: Color.white.opacity(0.03), location: 0.66),
            .init(color: Color(hex: 0xAAE8FF).opacity(0.22), location: 1.0)
        ],
        startPoint: .top,
        endPoint: .bottom
    )

    /// Inner top-down sheen, used as a pressed specular pulse.
    static let sheen = LinearGradient(
        colors: [Color.white.opacity(0.34), Color.white.opacity(0.02)],
        startPoint: .top,
        endPoint: .bottom
    )

    static let photoScrim = LinearGradient(
        stops: [
            .init(color: Color.black.opacity(0.04), location: 0.0),
            .init(color: Color.black.opacity(0.12), location: 0.42),
            .init(color: Color.black.opacity(0.52), location: 0.76),
            .init(color: Color.black.opacity(0.90), location: 1.0)
        ],
        startPoint: .top,
        endPoint: .bottom
    )
}

// MARK: - Layout (4pt / 8pt grid, nested radii)

enum Layout {
    static let screenPadding: CGFloat = 20
    static let cardRadius: CGFloat = 26
    static let cardPadding: CGFloat = 18
    static let sectionSpacing: CGFloat = 16
    static let minTap: CGFloat = 44

    // Radius scale
    static let radiusXS: CGFloat = 12
    static let radiusSM: CGFloat = 16
    static let radiusMD: CGFloat = 20
    static let radiusLG: CGFloat = 26
    static let radiusXL: CGFloat = 34

    // Nested radii: inner = outer - padding
    static let nestedPadding: CGFloat = 14
    static let nestedRadius: CGFloat = radiusLG - nestedPadding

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

// MARK: - Type scale (SF Pro / rounded system, tight display tracking)

enum TypeScale {
    static let displayXL: CGFloat = 34
    static let displayL: CGFloat = 30
    static let displayM: CGFloat = 24
    static let title: CGFloat = 17
    static let body: CGFloat = 14
    static let small: CGFloat = 12.5
    static let micro: CGFloat = 11
    static let nano: CGFloat = 9
}

// MARK: - Motion (tuned springs: short, low bounce, transform/opacity only)

enum Motion {
    /// 170 ms press response.
    static let fast = Animation.spring(duration: 0.17, bounce: 0)
    /// 340 ms default transition.
    static let base = Animation.spring(duration: 0.34, bounce: 0.12)
    /// 460 ms settle with a little life.
    static let settle = Animation.spring(duration: 0.46, bounce: 0.16)
    /// 520 ms screen-level change.
    static let slow = Animation.spring(duration: 0.52, bounce: 0.08)

    // Legacy names used across the app, re-pointed at the new curves.
    static let spring = base
    static let snappy = fast
    static let gentle = slow
    static let sweep = Animation.easeOut(duration: 1.0)
}

// MARK: - Type helpers

extension Font {
    /// Screen titles and big numerals: rounded, tight tracking applied by the view.
    static func display(_ size: CGFloat, _ weight: Font.Weight = .bold) -> Font {
        .system(size: size, weight: weight, design: .rounded)
    }

    /// Numerals stay tabular so live values never shift layout.
    static func number(_ size: CGFloat, _ weight: Font.Weight = .semibold) -> Font {
        .system(size: size, weight: weight, design: .rounded).monospacedDigit()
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
