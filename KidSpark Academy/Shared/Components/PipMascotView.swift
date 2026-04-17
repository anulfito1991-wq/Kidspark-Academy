//
//  PipMascotView.swift
//  KidSpark Academy
//
//  Pip is KidSpark Academy's friendly star companion.
//  Built entirely from SwiftUI shapes + SF Symbols — no image assets.
//  Reacts to lesson events with mood-appropriate animations and phrases.
//

import SwiftUI

// MARK: - Pip Mood

enum PipMood {
    case excited    // Lesson intro — energetic bounce
    case waiting    // Question displayed — gentle float
    case happy      // Correct answer — big spin + bounce
    case oops       // Wrong answer — shake + droop
    case celebrate  // Lesson complete — party mode
}

// MARK: - PipMascotView

struct PipMascotView: View {
    let mood: PipMood
    var showSpeech: Bool = true
    var size: CGFloat = 72

    @State private var bounce = false
    @State private var spin: Double = 0
    @State private var shake: CGFloat = 0
    @State private var float: CGFloat = 0
    @State private var speechVisible = false

    // MARK: - Body

    var body: some View {
        VStack(spacing: 6) {
            ZStack {
                // Glow ring
                Circle()
                    .fill(pipColor.opacity(0.18))
                    .frame(width: size * 1.3, height: size * 1.3)
                    .scaleEffect(bounce ? 1.15 : 1.0)

                // Pip star body — drawn with Path (no assets needed)
                StarShape(points: 5, innerRatio: 0.42)
                    .fill(
                        LinearGradient(
                            colors: [pipColor, pipColor.opacity(0.70)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: size, height: size)
                    .rotationEffect(.degrees(spin))
                    .shadow(color: pipColor.opacity(0.45), radius: 10)

                // Pip face
                VStack(spacing: size * 0.04) {
                    HStack(spacing: size * 0.14) {
                        eyeView
                        eyeView
                    }
                    mouthView
                }
                .offset(y: size * 0.04)
            }
            .offset(y: float)
            .offset(x: shake)
            .scaleEffect(bounce ? 1.12 : 1.0)
            .animation(.spring(response: 0.35, dampingFraction: 0.55), value: bounce)
            .animation(.spring(response: 0.3, dampingFraction: 0.4), value: float)

            // Speech bubble
            if showSpeech && speechVisible {
                speechBubble
                    .transition(.scale(scale: 0.7, anchor: .bottom).combined(with: .opacity))
            }
        }
        .onAppear { startAnimation() }
        .onChange(of: mood) { _, _ in startAnimation() }
    }

    // MARK: - Face Views

    @ViewBuilder
    private var eyeView: some View {
        Circle()
            .fill(Color.white)
            .frame(width: size * 0.12, height: size * 0.12)
            .overlay(
                Circle()
                    .fill(.black)
                    .frame(width: size * 0.07, height: size * 0.07)
                    .offset(x: mood == .oops ? -1 : 0, y: mood == .oops ? 1 : 0)
            )
    }

    @ViewBuilder
    private var mouthView: some View {
        switch mood {
        case .happy, .celebrate, .excited:
            // Big smile
            Path { p in
                let w = size * 0.26
                let h = size * 0.10
                p.move(to: CGPoint(x: 0, y: 0))
                p.addQuadCurve(to: CGPoint(x: w, y: 0), control: CGPoint(x: w / 2, y: h))
            }
            .stroke(Color.white, style: StrokeStyle(lineWidth: 2, lineCap: .round))
            .frame(width: size * 0.26, height: size * 0.10)
        case .oops:
            // Sad curve
            Path { p in
                let w = size * 0.22
                let h = size * 0.08
                p.move(to: CGPoint(x: 0, y: h))
                p.addQuadCurve(to: CGPoint(x: w, y: h), control: CGPoint(x: w / 2, y: 0))
            }
            .stroke(Color.white, style: StrokeStyle(lineWidth: 2, lineCap: .round))
            .frame(width: size * 0.22, height: size * 0.08)
        case .waiting:
            // Neutral dot
            Circle()
                .fill(Color.white)
                .frame(width: size * 0.06, height: size * 0.06)
        }
    }

    // MARK: - Speech Bubble

    private var speechBubble: some View {
        Text(speechText)
            .font(.system(size: max(11, size * 0.17), weight: .bold, design: .rounded))
            .foregroundStyle(.primary)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Color(.systemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .overlay(RoundedRectangle(cornerRadius: 10).stroke(pipColor.opacity(0.3), lineWidth: 1))
            .shadow(color: .black.opacity(0.08), radius: 4, y: 2)
    }

    // MARK: - Computed

    private var pipColor: Color {
        switch mood {
        case .excited:    return Color(red: 1.0, green: 0.78, blue: 0.10)  // sunshine yellow
        case .waiting:    return Color(red: 0.49, green: 0.23, blue: 0.96) // violet
        case .happy:      return Color(red: 0.13, green: 0.78, blue: 0.44) // emerald
        case .oops:       return Color(red: 0.98, green: 0.45, blue: 0.35) // warm orange-red
        case .celebrate:  return Color(red: 0.98, green: 0.75, blue: 0.14) // gold
        }
    }

    private var speechText: String {
        switch mood {
        case .excited:
            return ["Let's go!", "You've got this!", "Ready? Let's learn!"].randomElement()!
        case .waiting:
            return ["Think it through!", "Take your time!", "You know this!"].randomElement()!
        case .happy:
            return ["⭐ Correct!", "Amazing!", "Nailed it!", "Brilliant!"].randomElement()!
        case .oops:
            return ["Almost!", "Try again!", "Good effort!"].randomElement()!
        case .celebrate:
            return ["🎉 Lesson done!", "Incredible!", "So proud of you!"].randomElement()!
        }
    }

    // MARK: - Animations

    private func startAnimation() {
        speechVisible = false
        bounce = false
        spin = 0
        shake = 0
        float = 0

        switch mood {
        case .excited:
            withAnimation(.spring(response: 0.4, dampingFraction: 0.5).repeatCount(2, autoreverses: true)) {
                bounce = true
            }
            withAnimation(.easeInOut(duration: 2.5).repeatForever(autoreverses: true)) {
                float = -6
            }

        case .waiting:
            withAnimation(.easeInOut(duration: 3.0).repeatForever(autoreverses: true)) {
                float = -5
            }

        case .happy:
            withAnimation(.spring(response: 0.3, dampingFraction: 0.4).repeatCount(3, autoreverses: true)) {
                bounce = true
            }
            withAnimation(.linear(duration: 0.6)) {
                spin = 360
            }

        case .oops:
            let shakeAnimation = Animation.spring(response: 0.12, dampingFraction: 0.3)
            withAnimation(shakeAnimation) { shake = -8 }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
                withAnimation(shakeAnimation) { self.shake = 8 }
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.24) {
                withAnimation(shakeAnimation) { self.shake = -5 }
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.36) {
                withAnimation(shakeAnimation) { self.shake = 0 }
            }

        case .celebrate:
            withAnimation(.spring(response: 0.3, dampingFraction: 0.4).repeatCount(4, autoreverses: true)) {
                bounce = true
            }
            withAnimation(.linear(duration: 1.0)) {
                spin = 360
            }
        }

        // Show speech bubble after a short delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                speechVisible = true
            }
        }
    }
}

// MARK: - Star Shape

/// A 5-point star drawn with a Path — no image assets required.
private struct StarShape: Shape {
    let points: Int
    let innerRatio: CGFloat

    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let outerRadius = min(rect.width, rect.height) / 2
        let innerRadius = outerRadius * innerRatio
        let step = CGFloat.pi * 2 / CGFloat(points)

        var path = Path()
        for i in 0..<points * 2 {
            let angle = CGFloat(i) * step / 2 - CGFloat.pi / 2
            let r = i.isMultiple(of: 2) ? outerRadius : innerRadius
            let x = center.x + r * cos(angle)
            let y = center.y + r * sin(angle)
            i == 0 ? path.move(to: CGPoint(x: x, y: y))
                   : path.addLine(to: CGPoint(x: x, y: y))
        }
        path.closeSubpath()
        return path
    }
}

// MARK: - Preview

#Preview {
    HStack(spacing: 20) {
        PipMascotView(mood: .excited)
        PipMascotView(mood: .happy)
        PipMascotView(mood: .oops)
    }
    .padding(32)
    .background(Color.brandBackground)
}
