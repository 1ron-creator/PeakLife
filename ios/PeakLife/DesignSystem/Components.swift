import SwiftUI

// MARK: - Canvas
// Flat warm paper. No glow, no ambient colour.

struct ScreenCanvas: View {
    /// Kept so existing call sites compile. The canvas no longer glows.
    var glow: Color = AppColor.accent

    var body: some View {
        AppColor.canvas
            .ignoresSafeArea()
            .allowsHitTesting(false)
    }
}

// MARK: - Surfaces
// Flat white cards with one hairline border. No blur, no shadow.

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
            .overlay(shape.strokeBorder(border, lineWidth: 1))
            .shadow(color: weight == .quiet ? .clear : AppColor.shadow, radius: 14, x: 0, y: 6)
    }

    private var surface: Color {
        switch weight {
        case .quiet: return AppColor.wash
        case .regular: return AppColor.card
        case .strong: return AppColor.cardElevated
        }
    }

    private var border: Color { Color.clear }
}

struct GlassCapsule: ViewModifier {
    var weight: GlassWeight

    func body(content: Content) -> some View {
        content.background {
            Capsule(style: .continuous)
                .fill(weight == .quiet ? AppColor.card : AppColor.canvasLift)
                .overlay(Capsule(style: .continuous).strokeBorder(AppColor.stroke, lineWidth: 1))
        }
    }
}

extension View {
    /// Paper card. `radius` follows the restrained radius scale.
    func glass(_ weight: GlassWeight = .regular, radius: CGFloat = Layout.cardRadius) -> some View {
        modifier(GlassSurface(weight: weight, radius: radius, padding: nil))
    }

    /// Quiet pill for small controls and badges.
    func glassCapsule(_ weight: GlassWeight = .quiet) -> some View {
        modifier(GlassCapsule(weight: weight))
    }

    /// Card with the shared padding inside it.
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
            .glass(.regular, radius: radius)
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
                .tracking(TypeScale.title * -0.02)
                .foregroundStyle(AppColor.textPrimary)
            Spacer(minLength: Layout.sp2)
            if let trailing = trailing {
                Button {
                    action?()
                } label: {
                    HStack(spacing: 3) {
                        Text(trailing)
                        Image(systemName: "chevron.right").font(.system(size: 10, weight: .semibold))
                    }
                    .font(.display(13, .medium))
                    .foregroundStyle(AppColor.textSecondary)
                    .frame(minHeight: Layout.minTap, alignment: .trailing)
                }
                .buttonStyle(.plain)
                .disabled(action == nil)
            }
        }
    }
}

// MARK: - Small label above a value

struct Eyebrow: View {
    var text: String

    var body: some View {
        Text(text)
            .font(.display(TypeScale.micro, .semibold))
            .tracking(1.0)
            .textCase(.uppercase)
            .foregroundStyle(AppColor.textTertiary)
    }
}

// MARK: - Metric tile

struct MetricTile: View {
    var icon: String? = nil
    var title: String
    var value: String
    var unit: String? = nil
    var tint: Color = AppColor.textPrimary

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 6) {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(AppColor.textTertiary)
                }
                Text(title)
                    .font(.display(TypeScale.micro, .medium))
                    .foregroundStyle(AppColor.textSecondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
            HStack(alignment: .firstTextBaseline, spacing: 3) {
                Text(value)
                    .font(.number(21, .medium))
                    .foregroundStyle(tint)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                if let unit = unit {
                    Text(unit)
                        .font(.display(TypeScale.small, .regular))
                        .foregroundStyle(AppColor.textTertiary)
                }
            }
        }
        .frame(maxWidth: .infinity, minHeight: 92, alignment: .leading)
        .padding(Layout.nestedPadding)
        .glass(.quiet, radius: Layout.radiusMD)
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
                        .font(.system(size: 14, weight: .semibold))
                }
                Text(title)
                    .font(.display(16, .semibold))
            }
            .foregroundStyle(AppColor.inkOnAccent)
            .frame(maxWidth: .infinity)
            .frame(minHeight: 52)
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
                    Image(systemName: systemImage).font(.system(size: 12, weight: .semibold))
                }
                Text(title).font(.display(TypeScale.small, .semibold))
            }
            .foregroundStyle(AppColor.textPrimary)
            .padding(.horizontal, Layout.sp4)
            .frame(minHeight: Layout.minTap)
            .background {
                Capsule(style: .continuous)
                    .strokeBorder(AppColor.strokeStrong, lineWidth: 1)
            }
        }
        .buttonStyle(PressableStyle())
    }
}

/// Press: a small scale change. Transform and opacity only.
struct PressableStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.975 : 1)
            .opacity(configuration.isPressed ? 0.9 : 1)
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
                .font(.display(TypeScale.small, .medium))
                .foregroundStyle(isSelected ? AppColor.inkOnAccent : AppColor.textSecondary)
                .padding(.horizontal, Layout.nestedPadding)
                .frame(minHeight: Layout.minTap)
                .background {
                    Capsule(style: .continuous)
                        .fill(isSelected ? AppColor.textPrimary : AppColor.wash)
                }
        }
        .buttonStyle(PressableStyle())
    }
}

// MARK: - Photo hero

struct PhotoHero<Content: View>: View {
    var imageName: String
    var height: CGFloat = 240
    /// Edge-to-edge: escapes the screen gutter and drops the rounded corners.
    var bleed: Bool = false
    @ViewBuilder var content: () -> Content

    private var shape: AnyShape {
        bleed
            ? AnyShape(Rectangle())
            : AnyShape(RoundedRectangle(cornerRadius: Layout.radiusXL, style: .continuous))
    }

    var body: some View {
        // The photo is measured against the real width, so a wide image can
        // never push the card past the screen.
        GeometryReader { geo in
            ZStack(alignment: .bottomLeading) {
                Image(imageName)
                    .resizable()
                    .scaledToFill()
                    .frame(width: geo.size.width, height: height)
                    .clipped()

                Glass.photoScrim

                content()
                    .padding(Layout.cardPadding)
                    .frame(width: geo.size.width, alignment: .leading)
            }
            .frame(width: geo.size.width, height: height)
            .clipShape(shape)
            .shadow(color: bleed ? .clear : AppColor.shadow, radius: 18, x: 0, y: 10)
        }
        .padding(.horizontal, bleed ? -Layout.screenPadding : 0)
        .frame(height: height)
    }
}

// MARK: - Small pieces

struct TagLabel: View {
    var text: String
    var tint: Color = Color.white

    var body: some View {
        // A dark capsule keeps the tag readable on a bright photo.
        Text(text)
            .font(.display(10, .semibold))
            .textCase(.uppercase)
            .tracking(0.9)
            .foregroundStyle(tint)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background {
                Capsule(style: .continuous)
                    .fill(Color.black.opacity(0.32))
                    .overlay(Capsule(style: .continuous).strokeBorder(Color.white.opacity(0.28), lineWidth: 1))
            }
    }
}

struct CheckCircle: View {
    var isOn: Bool
    var tint: Color = AppColor.accent

    var body: some View {
        ZStack {
            Circle()
                .fill(isOn ? tint : Color.clear)
            Circle()
                .strokeBorder(isOn ? tint : AppColor.strokeStrong, lineWidth: 1.5)
            if isOn {
                Image(systemName: "checkmark")
                    .font(.system(size: 10, weight: .bold))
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
                .font(.display(TypeScale.body, .semibold))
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
            if let subtitle = subtitle {
                Eyebrow(text: subtitle)
            }
            Text(title)
                .font(.display(TypeScale.displayXL, .semibold))
                .tracking(TypeScale.displayXL * -0.03)
                .foregroundStyle(AppColor.textPrimary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
