import SwiftUI

// MARK: - Single ring
// Glass track, bright lime sweep, soft depth glow. Animates trim only.

struct ProgressRing: View {
    var progress: Double
    var lineWidth: CGFloat = 12
    var tint: Color
    var track: Color = Color.white.opacity(0.08)
    var glow: Bool = true
    var animate: Bool = true

    @State private var shown: Double = 0

    var body: some View {
        ZStack {
            Circle()
                .stroke(track, lineWidth: lineWidth)
                .overlay(
                    Circle().strokeBorder(Color.white.opacity(0.05), lineWidth: 0.5)
                )

            Circle()
                .trim(from: 0, to: max(min(shown, 1), 0.0001))
                .stroke(
                    AngularGradient(
                        colors: [
                            tint.opacity(0.35),
                            tint.opacity(0.95),
                            tint,
                            Color.white.opacity(0.85),
                            tint.opacity(0.75)
                        ],
                        center: .center
                    ),
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .shadow(color: glow ? tint.opacity(0.45) : Color.clear, radius: lineWidth * 0.55)

            // Specular hairline on the track edge.
            Circle()
                .strokeBorder(Glass.rimSoft, lineWidth: 1)
        }
        .onAppear {
            if animate {
                shown = 0
                withAnimation(Motion.sweep) { shown = progress }
            } else {
                shown = progress
            }
        }
        .onChange(of: progress) { _, newValue in
            withAnimation(Motion.spring) { shown = newValue }
        }
    }
}

// MARK: - Three pillar rings

struct TripleRings: View {
    var bodyProgress: Double
    var sleepProgress: Double
    var dietProgress: Double
    var lineWidth: CGFloat = 14
    var gap: CGFloat = 4
    var animate: Bool = true

    var body: some View {
        GeometryReader { geo in
            let size = min(geo.size.width, geo.size.height)
            let step = (lineWidth + gap) * 2

            ZStack {
                ProgressRing(progress: bodyProgress, lineWidth: lineWidth, tint: AppColor.body, animate: animate)
                    .frame(width: size, height: size)
                ProgressRing(progress: sleepProgress, lineWidth: lineWidth, tint: AppColor.sleep, animate: animate)
                    .frame(width: size - step, height: size - step)
                ProgressRing(progress: dietProgress, lineWidth: lineWidth, tint: AppColor.diet, animate: animate)
                    .frame(width: size - step * 2, height: size - step * 2)
            }
            .frame(width: size, height: size)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Body \(Int(bodyProgress * 100)) percent, sleep \(Int(sleepProgress * 100)) percent, food \(Int(dietProgress * 100)) percent")
    }
}

struct MiniRings: View {
    var bodyProgress: Double
    var sleepProgress: Double
    var dietProgress: Double
    var size: CGFloat = 32

    var body: some View {
        TripleRings(
            bodyProgress: bodyProgress,
            sleepProgress: sleepProgress,
            dietProgress: dietProgress,
            lineWidth: 3,
            gap: 1.5,
            animate: false
        )
        .frame(width: size, height: size)
    }
}

// MARK: - Burst

struct CompletionBurst: View {
    var tint: Color
    var radius: CGFloat
    @State private var expanded = false

    private let count = 14

    var body: some View {
        ZStack {
            ForEach(0..<count, id: \.self) { index in
                Circle()
                    .fill(tint)
                    .frame(width: expanded ? 2 : 4, height: expanded ? 2 : 4)
                    .opacity(expanded ? 0 : 0.85)
                    .offset(y: expanded ? -(radius + 14) : -(radius + 2))
                    .rotationEffect(.degrees(Double(index) / Double(count) * 360))
            }
        }
        .onAppear {
            expanded = false
            withAnimation(.easeOut(duration: 1.1)) { expanded = true }
        }
    }
}
