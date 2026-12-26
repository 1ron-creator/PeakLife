import SwiftUI

// MARK: - Bar chart

struct WeekBars: View {
    var values: [Double]
    var labels: [String]
    var tint: Color = AppColor.accent
    var height: CGFloat = 96

    private var maxValue: Double {
        max(values.max() ?? 1, 1)
    }

    var body: some View {
        VStack(spacing: Layout.sp2) {
            HStack(alignment: .bottom, spacing: 6) {
                ForEach(values.indices, id: \.self) { index in
                    ZStack(alignment: .bottom) {
                        RoundedRectangle(cornerRadius: 5, style: .continuous)
                            .fill(Color.white.opacity(0.05))
                            .frame(maxWidth: .infinity)

                        RoundedRectangle(cornerRadius: 5, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: barColors(for: index),
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .frame(height: barHeight(for: index))
                            .overlay(
                                RoundedRectangle(cornerRadius: 5, style: .continuous)
                                    .strokeBorder(Color.white.opacity(0.10), lineWidth: 1)
                            )
                    }
                    .frame(maxWidth: .infinity)
                    .animation(Motion.base, value: values)
                }
            }
            .frame(height: height, alignment: .bottom)
            .overlay(alignment: .bottom) {
                Rectangle()
                    .fill(Color.white.opacity(0.08))
                    .frame(height: 0.5)
            }

            HStack(spacing: 6) {
                ForEach(labels.indices, id: \.self) { index in
                    Text(labels[index])
                        .font(.number(9, .medium))
                        .foregroundStyle(AppColor.textTertiary)
                        .frame(maxWidth: .infinity)
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Bar chart")
    }

    private func barHeight(for index: Int) -> CGFloat {
        guard index < values.count else { return 3 }
        let value = values[index]
        guard value > 0 else { return 3 }
        return max(8, CGFloat(value / maxValue) * height)
    }

    private func barColors(for index: Int) -> [Color] {
        guard index < values.count, values[index] > 0 else {
            return [Color.white.opacity(0.06), Color.white.opacity(0.04)]
        }
        if index == values.count - 1 {
            return [tint, tint.opacity(0.75)]
        }
        return [tint.opacity(0.55), tint.opacity(0.30)]
    }
}

// MARK: - Score line

struct ChartPoint: Identifiable, Hashable {
    var id = UUID()
    var label: String
    var value: Double
}

struct ScoreLine: View {
    var points: [ChartPoint]
    var tint: Color = AppColor.accent
    var height: CGFloat = 130

    @State private var drawn: CGFloat = 0

    var body: some View {
        GeometryReader { geo in
            let inset: CGFloat = 8
            let rect = CGRect(origin: .zero, size: geo.size).insetBy(dx: inset, dy: inset)
            let normalized = normalizedPoints(in: rect)

            ZStack {
                grid(in: rect)

                if normalized.count > 1 {
                    areaPath(normalized, in: rect)
                        .fill(
                            LinearGradient(
                                colors: [tint.opacity(0.30), tint.opacity(0.02)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .opacity(Double(drawn))

                    linePath(normalized)
                        .trim(from: 0, to: drawn)
                        .stroke(
                            LinearGradient(colors: [tint.opacity(0.45), tint, Color.white.opacity(0.9)], startPoint: .leading, endPoint: .trailing),
                            style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round)
                        )
                        .shadow(color: tint.opacity(0.45), radius: 6)

                    ForEach(normalized.indices, id: \.self) { index in
                        Circle()
                            .fill(index == normalized.count - 1 ? tint : AppColor.canvas)
                            .overlay(Circle().strokeBorder(tint, lineWidth: 1.5))
                            .frame(width: index == normalized.count - 1 ? 8 : 5, height: index == normalized.count - 1 ? 8 : 5)
                            .position(normalized[index])
                            .opacity(Double(drawn))
                    }
                }
            }
        }
        .frame(height: height)
        .onAppear {
            drawn = 0
            withAnimation(Motion.sweep) { drawn = 1 }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Trend line")
    }

    private func normalizedPoints(in rect: CGRect) -> [CGPoint] {
        guard !points.isEmpty else { return [] }
        let maxValue = max(points.map(\.value).max() ?? 1, 1)
        let step = points.count > 1 ? rect.width / CGFloat(points.count - 1) : 0
        return points.indices.map { index in
            let x = rect.minX + CGFloat(index) * step
            let y = rect.maxY - CGFloat(points[index].value / maxValue) * rect.height
            return CGPoint(x: x, y: y)
        }
    }

    private func grid(in rect: CGRect) -> some View {
        ZStack {
            ForEach(1..<4, id: \.self) { index in
                Rectangle()
                    .fill(Color.white.opacity(0.05))
                    .frame(width: rect.width, height: 0.5)
                    .position(x: rect.midX, y: rect.minY + rect.height * CGFloat(index) / 4)
            }
        }
    }

    private func linePath(_ pts: [CGPoint]) -> Path {
        var path = Path()
        guard let first = pts.first else { return path }
        path.move(to: first)
        for index in pts.indices.dropFirst() {
            let previous = pts[index - 1]
            let current = pts[index]
            let mid = CGPoint(x: (previous.x + current.x) / 2, y: (previous.y + current.y) / 2)
            path.addQuadCurve(to: current, control: mid)
        }
        return path
    }

    private func areaPath(_ pts: [CGPoint], in rect: CGRect) -> Path {
        var path = Path()
        guard let first = pts.first, let last = pts.last else { return path }
        path.move(to: CGPoint(x: first.x, y: rect.maxY))
        path.addLine(to: first)
        for index in pts.indices.dropFirst() {
            let previous = pts[index - 1]
            let current = pts[index]
            let mid = CGPoint(x: (previous.x + current.x) / 2, y: (previous.y + current.y) / 2)
            path.addQuadCurve(to: current, control: mid)
        }
        path.addLine(to: CGPoint(x: last.x, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

// MARK: - Consistency grid

struct ConsistencyGrid: View {
    var scores: [Int]
    var tint: Color = AppColor.accent

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 6), count: 7)

    var body: some View {
        LazyVGrid(columns: columns, spacing: 6) {
            ForEach(scores.indices, id: \.self) { index in
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(cellColor(scores[index]))
                    .overlay(
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .strokeBorder(Color.white.opacity(0.06), lineWidth: 1)
                    )
                    .frame(height: 28)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Consistency for the last \(scores.count) days")
    }

    private func cellColor(_ score: Int) -> Color {
        if score <= 0 { return Color.white.opacity(0.05) }
        let ratio = min(Double(score) / 100, 1)
        return tint.opacity(0.2 + ratio * 0.75)
    }
}

// MARK: - Macro bar

struct MacroBar: View {
    var label: String
    var value: Double
    var target: Double
    var tint: Color

    private var ratio: Double {
        guard target > 0 else { return 0 }
        return min(max(value / target, 0), 1)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(label)
                    .font(.display(TypeScale.micro, .medium))
                    .foregroundStyle(AppColor.textSecondary)
                Spacer()
                Text("\(Int(value)) / \(Int(target)) g")
                    .font(.number(10, .medium))
                    .foregroundStyle(AppColor.textTertiary)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule(style: .continuous).fill(Color.white.opacity(0.07))
                    Capsule(style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [tint.opacity(0.65), tint],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: max(geo.size.width * CGFloat(ratio), 4))
                        .shadow(color: tint.opacity(0.35), radius: 4, y: 1)
                        .animation(Motion.base, value: ratio)
                }
                .overlay(Capsule(style: .continuous).strokeBorder(Color.white.opacity(0.06), lineWidth: 0.5))
            }
            .frame(height: 6)
        }
    }
}

// MARK: - Ring legend row

struct LegendRow: View {
    var color: Color
    var title: String
    var value: String
    var progress: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack(spacing: 8) {
                Circle()
                    .fill(color)
                    .frame(width: 7, height: 7)
                    .shadow(color: color.opacity(0.6), radius: 3)
                Text(title)
                    .font(.display(TypeScale.micro, .medium))
                    .foregroundStyle(AppColor.textSecondary)
                Spacer(minLength: Layout.sp1)
                Text("\(Int(progress * 100))%")
                    .font(.number(10, .medium))
                    .foregroundStyle(AppColor.textTertiary)
            }

            HStack(spacing: 8) {
                Text(value)
                    .font(.number(13, .semibold))
                    .foregroundStyle(AppColor.textPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .frame(minWidth: 62, alignment: .leading)
                Spacer(minLength: 0)
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule().fill(Color.white.opacity(0.07))
                        Capsule()
                            .fill(color)
                            .frame(width: max(geo.size.width * CGFloat(min(max(progress, 0), 1)), 3))
                    }
                }
                .frame(height: 3)
                .frame(maxWidth: 78)
            }
        }
    }
}
