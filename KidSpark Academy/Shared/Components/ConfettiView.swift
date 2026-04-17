//
//  ConfettiView.swift
//  KidSpark Academy
//
//  Pure SwiftUI particle confetti — no third-party libraries.
//

import SwiftUI

// MARK: - Public Modifier

extension View {
    /// Overlays animated confetti when `isActive` becomes true.
    func confetti(isActive: Binding<Bool>) -> some View {
        self.overlay(
            ConfettiOverlay(isActive: isActive)
        )
    }
}

// MARK: - Overlay Container

struct ConfettiOverlay: View {
    @Binding var isActive: Bool
    @State private var particles: [ConfettiParticle] = []
    @State private var task: Task<Void, Never>? = nil

    var body: some View {
        ZStack {
            ForEach(particles) { p in
                ConfettiPieceView(particle: p)
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .onChange(of: isActive) { _, active in
            if active { launch() }
        }
    }

    private func launch() {
        particles = (0..<80).map { _ in ConfettiParticle() }
        task?.cancel()
        task = Task {
            try? await Task.sleep(for: .seconds(3.0))
            await MainActor.run {
                withAnimation(.easeOut(duration: 0.5)) {
                    particles = []
                }
                isActive = false
            }
        }
    }
}

// MARK: - Single Piece

private struct ConfettiPieceView: View {
    let particle: ConfettiParticle
    @State private var y: CGFloat = -20
    @State private var x: CGFloat = 0
    @State private var rotation: Double = 0
    @State private var opacity: Double = 1

    var body: some View {
        particle.shape
            .fill(particle.color)
            .frame(width: particle.size, height: particle.size)
            .rotationEffect(.degrees(rotation))
            .position(x: particle.startX + x, y: y)
            .opacity(opacity)
            .onAppear {
                withAnimation(
                    .timingCurve(0.2, 0.8, 0.8, 0.9, duration: particle.duration)
                    .delay(particle.delay)
                ) {
                    y = UIScreen.main.bounds.height + 40
                    x = particle.drift
                    rotation = particle.endRotation
                }
                withAnimation(
                    .easeIn(duration: 0.4)
                    .delay(particle.duration + particle.delay - 0.4)
                ) {
                    opacity = 0
                }
            }
    }
}

// MARK: - Particle Model

struct ConfettiParticle: Identifiable {
    let id = UUID()
    let startX: CGFloat
    let size: CGFloat
    let color: Color
    let duration: Double
    let delay: Double
    let drift: CGFloat
    let endRotation: Double
    let shape: AnyShape

    init() {
        let screenWidth = UIScreen.main.bounds.width
        startX      = CGFloat.random(in: 0...screenWidth)
        size        = CGFloat.random(in: 6...14)
        duration    = Double.random(in: 1.8...3.2)
        delay       = Double.random(in: 0...0.6)
        drift       = CGFloat.random(in: -80...80)
        endRotation = Double.random(in: 180...720)

        let colors: [Color] = [.brandPrimary, .brandSecondary, .brandAccent,
                                .brandSuccess, .brandMath, .brandEnglish,
                                .pink, .mint]
        color = colors.randomElement()!

        let shapeIndex = Int.random(in: 0...2)
        switch shapeIndex {
        case 0:  shape = AnyShape(Circle())
        case 1:  shape = AnyShape(Rectangle())
        default: shape = AnyShape(Star())
        }
    }
}

// MARK: - Star Shape

struct Star: Shape {
    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let r = min(rect.width, rect.height) / 2
        let innerR = r * 0.45
        var path = Path()
        for i in 0..<10 {
            let angle = (Double(i) * .pi / 5) - .pi / 2
            let radius = i % 2 == 0 ? r : innerR
            let pt = CGPoint(
                x: center.x + CGFloat(cos(angle)) * radius,
                y: center.y + CGFloat(sin(angle)) * radius
            )
            i == 0 ? path.move(to: pt) : path.addLine(to: pt)
        }
        path.closeSubpath()
        return path
    }
}
