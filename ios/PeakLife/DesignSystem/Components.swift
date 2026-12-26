import SwiftUI

// MARK: - Canvas
// Flat dark background. No glow, no ambient colour.

struct ScreenCanvas: View {
    /// Kept so existing call sites compile. The canvas no longer glows.
    var glow: Color = AppColor.accent

    var body: some View {
        AppColor.canvas
            .ignoresSafeArea()
            .allowsHitTesting(false)
    }
}

// MARK: - Surface

enum GlassWeight {
    case quiet, regular, strong
}

struct GlassSurface: ViewModifier {
    var weight: GlassWeight
    var radius: CGFloat
    var padding: CGFloat?

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)

        content
            .padding(padding ?? 0)
            .background(shape.fill(surface))
            .overlay(shape.strokeBorder(AppColor.stroke, lineWidth: 1))
    }

    private var surface: Color {
        switch weight {
        case .quiet: return Color.white.opacity(0.045)
        case .regular: return AppColor.card
        case .strong: return AppColor.cardElevated
        }
    }
}

struct GlassCapsule: ViewModifier {
    var weight: GlassWeight

    func body(content: Content) -> some View {
        content.background {
            Capsule(style: .continuous)
                .fill(surface)
                .overlay(Capsule(style: .continuous).strokeBorder(AppColor.stroke, lineWidth: 1))
        }
    }

    private var surface: Color {
        switch weight {
        case .quiet: return Color.white.opacity(0.05)
        case .regular: return AppColor.card
        case .strong: return AppColor.cardElevated
        }
    }
}

extension View {
    /// Crystal glass panel. `radius` should follow the nested-radius rule.
    func glass(_ weight: GlassWeight = .regular, radius: CGFloat = Layout.cardRadius) -> some View {
        modifier(GlassSurface(weight: weight, radius: radius, padding: nil))
    }

    /// Crystal glass pill for small controls and badges.
    func glassCapsule(_ weight: GlassWeight = .quiet) -> some View {
        modifier(GlassCapsule(weight: weight))
    }

    /// Glass panel with the shared card padding inside it.
    func card(elevated: Bool = false, radius: CGFloat = Layout.cardRadius) -> some View {
        modifier(CardSurface(elevated: elevated, radius: radius))
    }
}

struct CardSurface: ViewModifier {
    var elevated: Bool
    var radius: CGFloat

    func body(content: Content) -> some View {
        content
            .padding(Layout.cardPadding)
            .glass(elevated ? .strong : .regular, radius: radius)
    }
}

// MARK: - Section header

struct SectionHeader: View {
    var title: String
    var trailing: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .font(.display(TypeScale.title, .semibold))
                .tracking(TypeScale.title * -0.03)
                .foregroundStyle(AppColor.textPrimary)
            Spacer(minLength: Layout.sp2)
            if let trailing = trailing {
                Button {
                    action?()
                } label: {
                    HStack(spacing: 2) {
                        Text(trailing)
                        Image(systemName: "chevron.right").font(.system(size: 10, weight: .bold))
                    }
                    .font(.display(13, .semibold))
                    .foregroundStyle(AppColor.textSecondary)
                    .frame(minHeight: Layout.minTap, alignment: .trailing)
                }
                .buttonStyle(.plain)
                .disabled(action == nil)
            }
        }
    }
}

// MARK: - Metric tile

struct MetricTile: View {
    var icon: String
    var title: String
    var value: String
    var unit: String? = nil
    var tint: Color = AppColor.textPrimary

    var body: some View {
        VStack(alignment: .leading, spacing: Layout.sp2) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 10, weight: .semibold))
                Text(title)
                    .font(.display(TypeScale.micro, .medium))
                    .lineLimit(1)
            }
            .foregroundStyle(AppColor.textSecondary)

            HStack(alignment: .firstTextBaseline, spacing: 3) {
                Text(value)
                    .font(.number(19, .semibold))
                    .foregroundStyle(tint)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                if let unit = unit {
                    Text(unit)
                        .font(.display(TypeScale.micro, .medium))
                        .foregroundStyle(AppColor.textTertiary)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Layout.nestedPadding)
        .glass(.quiet, radius: Layout.radiusSM)
    }
}

// MARK: - Buttons

struct PrimaryPillButton: View {
    var title: String
    var systemImage: String? = nil
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Layout.sp2) {
                if let systemImage = systemImage {
                    Image(systemName: systemImage)
                        .font(.system(size: 14, weight: .bold))
                }
                Text(title)
                    .font(.display(16, .semibold))
            }
            .foregroundStyle(AppColor.inkOnAccent)
            .frame(maxWidth: .infinity)
            .frame(minHeight: 54)
            .background(Capsule(style: .continuous).fill(AppColor.accent))
        }
        .buttonStyle(PressableStyle())
    }
}

struct GhostPillButton: View {
    var title: String
    var systemImage: String? = nil
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if let systemImage = systemImage {
                    Image(systemName: systemImage).font(.system(size: 12, weight: .bold))
                }
                Text(title).font(.display(TypeScale.body, .semibold))
            }
            .foregroundStyle(AppColor.textPrimary)
            .padding(.horizontal, Layout.sp4)
            .frame(minHeight: Layout.minTap)
            .background {
                Capsule(style: .continuous)
                    .fill(Color.white.opacity(0.06))
                    .overlay(Capsule(style: .continuous).strokeBorder(AppColor.stroke, lineWidth: 1))
            }
        }
        .buttonStyle(PressableStyle())
    }
}

/// Press: scale down plus a specular lift, transform and opacity only.
struct PressableStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.965 : 1)
            .brightness(configuration.isPressed ? 0.06 : 0)
            .opacity(configuration.isPressed ? 0.94 : 1)
            .animation(Motion.fast, value: configuration.isPressed)
    }
}

// MARK: - Chip

struct Chip: View {
    var title: String
    var isSelected: Bool
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.display(13, .semibold))
                .foregroundStyle(isSelected ? AppColor.inkOnAccent : AppColor.textSecondary)
                .padding(.horizontal, Layout.nestedPadding)
                .frame(minHeight: 38)
                .background {
                    Capsule(style: .continuous)
                        .fill(isSelected ? AppColor.accent : Color.white.opacity(0.06))
                        .overlay(
                            Capsule(style: .continuous)
                                .strokeBorder(isSelected ? Color.clear : AppColor.stroke, lineWidth: 1)
                        )
                }
        }
        .buttonStyle(PressableStyle())
    }
}

// MARK: - Photo hero

struct PhotoHero<Content: View>: View {
    var imageName: String
    var height: CGFloat = 190
    /// Edge-to-edge: escapes the screen gutter and drops the rounded corners.
    var bleed: Bool = false
    @ViewBuilder var content: () -> Content

    private var shape: AnyShape {
        bleed
            ? AnyShape(Rectangle())
            : AnyShape(RoundedRectangle(cornerRadius: Layout.radiusLG, style: .continuous))
    }

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            Image(imageName)
                .resizable()
                .scaledToFill()
                .frame(maxWidth: .infinity)
                .frame(height: height)
                .clipped()

            Glass.photoScrim

            content()
                .padding(Layout.cardPadding)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(height: height)
        .frame(maxWidth: .infinity)
        .clipShape(shape)
        .overlay {
            if !bleed {
                RoundedRectangle(cornerRadius: Layout.radiusLG, style: .continuous)
                    .strokeBorder(AppColor.stroke, lineWidth: 1)
            }
        }
        .padding(.horizontal, bleed ? -Layout.screenPadding : 0)
    }
}

// MARK: - Small pieces

struct TagLabel: View {
    var text: String
    var tint: Color = AppColor.accent

    var body: some View {
        Text(text)
            .font(.display(10, .semibold))
            .textCase(.uppercase)
            .tracking(0.8)
            .foregroundStyle(tint)
            .padding(.horizontal, Layout.sp2)
            .padding(.vertical, 5)
            .background {
                Capsule(style: .continuous)
                    .fill(tint.opacity(0.14))
                    .overlay(Capsule(style: .continuous).strokeBorder(tint.opacity(0.28), lineWidth: 1))
            }
    }
}

struct CheckCircle: View {
    var isOn: Bool
    var tint: Color = AppColor.accent

    var body: some View {
        ZStack {
            Circle()
                .fill(AppColor.card)
            Circle()
                .strokeBorder(isOn ? tint : AppColor.strokeStrong, lineWidth: 1.5)
            if isOn {
                Circle().fill(tint).frame(width: 15, height: 15)
                Image(systemName: "checkmark")
                    .font(.system(size: 8, weight: .black))
                    .foregroundStyle(AppColor.inkOnAccent)
            }
        }
        .frame(width: 24, height: 24)
        .frame(width: Layout.minTap, height: Layout.minTap)
        .contentShape(Rectangle())
    }
}

struct EmptyHint: View {
    var icon: String
    var title: String
    var message: String

    var body: some View {
        VStack(spacing: Layout.sp2) {
            Image(systemName: icon)
                .font(.system(size: 22, weight: .regular))
                .foregroundStyle(AppColor.textTertiary)
            Text(title)
                .font(.display(15, .semibold))
                .foregroundStyle(AppColor.textPrimary)
            Text(message)
                .font(.display(TypeScale.small, .regular))
                .foregroundStyle(AppColor.textSecondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 22)
    }
}

struct ScreenTitle: View {
    var title: String
    var subtitle: String?

    var body: some View {
        VStack(alignment: .leading, spacing: Layout.sp1) {
            Text(title)
                .font(.display(TypeScale.displayXL, .bold))
                .tracking(TypeScale.displayXL * -0.03)
                .foregroundStyle(AppColor.textPrimary)
            if let subtitle = subtitle {
                Text(subtitle)
                    .font(.display(13, .regular))
                    .foregroundStyle(AppColor.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
