//
//  LevelUpView.swift
//  KidSpark Academy
//
//  Full-screen celebration overlays for level-ups and badge unlocks.
//  Uses EncouragementService to show habit-building messages.
//

import SwiftUI

// MARK: - Level Up View

struct LevelUpView: View {
    let level: XPLevel
    let ageTier: AgeTier
    let onDismiss: () -> Void

    @State private var scale: CGFloat = 0.2
    @State private var opacity: Double = 0
    @State private var starRotation: Double = 0
    @State private var showConfetti = false
    @State private var floatOffset: CGFloat = 0
    @State private var glowPulse = false

    private var theme: KidTheme { ageTier.theme }
    private var message: EncouragementMessage {
        EncouragementService.shared.message(for: .levelUp(level), tier: ageTier)
    }

    var body: some View {
        ZStack {
            // Blurred gradient backdrop
            LinearGradient(
                colors: [theme.primary.opacity(0.92), theme.gradient.last?.opacity(0.88) ?? theme.accent.opacity(0.88)],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            .onTapGesture { dismiss() }

            // Floating background circles (decorative)
            ForEach(0..<6, id: \.self) { i in
                Circle()
                    .fill(theme.stars[i % theme.stars.count].opacity(0.15))
                    .frame(width: CGFloat([80,120,60,100,70,90][i]))
                    .offset(
                        x: CGFloat([-160,-80,130,170,-140,100][i]),
                        y: CGFloat([-280,-100,200,-200,260,-50][i]) + (i % 2 == 0 ? floatOffset : -floatOffset)
                    )
            }

            VStack(spacing: 28) {

                // ── Trophy badge ─────────────────────────────────────────
                ZStack {
                    // Outer glow ring
                    Circle()
                        .fill(theme.secondary.opacity(0.25))
                        .frame(width: 160, height: 160)
                        .scaleEffect(glowPulse ? 1.12 : 1.0)
                        .animation(.easeInOut(duration: 1.4).repeatForever(), value: glowPulse)

                    // Spinning ray burst
                    ForEach(0..<12) { i in
                        Capsule()
                            .fill(
                                LinearGradient(colors: [theme.secondary, theme.secondary.opacity(0.0)],
                                               startPoint: .top, endPoint: .bottom)
                            )
                            .frame(width: 4, height: 28)
                            .offset(y: -70)
                            .rotationEffect(.degrees(Double(i) * 30 + starRotation))
                    }

                    // Badge circle
                    Circle()
                        .fill(
                            LinearGradient(colors: theme.gradient,
                                           startPoint: .topLeading, endPoint: .bottomTrailing)
                        )
                        .frame(width: 120, height: 120)
                        .shadow(color: theme.primary.opacity(0.6), radius: 24)

                    VStack(spacing: 2) {
                        Text(message.emoji)
                            .font(.system(size: 38))
                        Text("\(level.level)")
                            .font(.system(size: 30, weight: .black, design: .rounded))
                            .foregroundStyle(.white)
                    }
                    .offset(y: floatOffset * 0.3)
                }
                .frame(height: 170)

                // ── Text content ─────────────────────────────────────────
                VStack(spacing: 12) {
                    Text("LEVEL UP!")
                        .font(.system(size: 36, weight: .black, design: .rounded))
                        .foregroundStyle(theme.secondary)
                        .shadow(color: theme.secondary.opacity(0.5), radius: 10)

                    Text(level.title)
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)

                    // Encouragement headline
                    Text(message.headline)
                        .font(.system(size: 18, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white.opacity(0.9))
                        .multilineTextAlignment(.center)

                    // Encouragement body
                    Text(message.body)
                        .font(.system(size: 15, weight: .regular, design: .rounded))
                        .foregroundStyle(.white.opacity(0.75))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 8)

                    // Reward chip
                    HStack(spacing: 6) {
                        Image(systemName: "gift.fill")
                            .font(.caption.bold())
                        Text(level.rewardDescription)
                            .font(.subheadline.bold())
                    }
                    .foregroundStyle(theme.secondary)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 10)
                    .background(theme.secondary.opacity(0.18))
                    .clipShape(Capsule())
                    .overlay(Capsule().stroke(theme.secondary.opacity(0.35), lineWidth: 1))
                }

                // ── CTA button ───────────────────────────────────────────
                Button(action: dismiss) {
                    HStack(spacing: 8) {
                        Text("Awesome! 🎉")
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                        Image(systemName: "arrow.right")
                            .font(.subheadline.bold())
                    }
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(
                        LinearGradient(colors: theme.buttonGradient,
                                       startPoint: .leading, endPoint: .trailing)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 22))
                    .shadow(color: theme.primary.opacity(0.5), radius: 12, y: 6)
                }
                .padding(.top, 4)
            }
            .padding(.horizontal, 28)
            .padding(.vertical, 36)
            .scaleEffect(scale)
            .opacity(opacity)
        }
        .confetti(isActive: $showConfetti)
        .onAppear { animateIn() }
    }

    private func animateIn() {
        withAnimation(.spring(response: 0.5, dampingFraction: 0.62)) {
            scale = 1.0; opacity = 1.0
        }
        withAnimation(.linear(duration: 10).repeatForever(autoreverses: false)) {
            starRotation = 360
        }
        withAnimation(.easeInOut(duration: 2.5).repeatForever(autoreverses: true)) {
            floatOffset = 10
        }
        glowPulse = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { showConfetti = true }
    }

    private func dismiss() {
        withAnimation(.easeIn(duration: 0.22)) { scale = 0.8; opacity = 0 }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.22) { onDismiss() }
    }
}

// MARK: - Badge Unlock View

struct BadgeUnlockView: View {
    let badge: Badge
    let ageTier: AgeTier
    let onDismiss: () -> Void

    @State private var scale: CGFloat = 0.2
    @State private var opacity: Double = 0
    @State private var showConfetti = false
    @State private var pulse = false
    @State private var shimmer: CGFloat = -1.0
    @State private var floatOffset: CGFloat = 0

    private var theme: KidTheme { ageTier.theme }
    private var badgeColor: Color {
        switch badge.category {
        case .english: return .brandEnglish
        case .math:    return .brandMath
        case .general: return theme.primary
        case .premium: return Color(red: 0.98, green: 0.75, blue: 0.14)
        }
    }

    var body: some View {
        ZStack {
            // Deep translucent backdrop with stars
            Color.black.opacity(0.70).ignoresSafeArea()

            // Subtle sparkle dots in background
            ForEach(0..<8, id: \.self) { i in
                Image(systemName: "sparkle")
                    .font(.system(size: CGFloat([14,10,18,12,16,8,20,11][i])))
                    .foregroundStyle(theme.stars[i % theme.stars.count].opacity(0.5))
                    .offset(
                        x: CGFloat([-140,120,-100,150,-160,80,110,-70][i]),
                        y: CGFloat([-200,-150,180,-80,120,200,-240,160][i])
                    )
            }

            VStack(spacing: 22) {

                // "NEW BADGE" label
                Text("✨ New Badge Unlocked! ✨")
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.8))
                    .tracking(1.5)

                // Badge icon
                ZStack {
                    // Outer pulse ring
                    Circle()
                        .fill(badgeColor.opacity(0.2))
                        .frame(width: 150, height: 150)
                        .scaleEffect(pulse ? 1.18 : 1.0)
                        .animation(.easeInOut(duration: 1.3).repeatForever(), value: pulse)

                    // Mid ring
                    Circle()
                        .fill(badgeColor.opacity(0.12))
                        .frame(width: 125, height: 125)

                    // Badge circle with gradient
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [badgeColor.opacity(0.9), badgeColor],
                                startPoint: .topLeading, endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 100, height: 100)
                        .shadow(color: badgeColor.opacity(0.65), radius: 20)

                    // Shimmer overlay
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [.clear, .white.opacity(0.35), .clear],
                                startPoint: UnitPoint(x: shimmer, y: 0.2),
                                endPoint:   UnitPoint(x: shimmer + 0.6, y: 0.8)
                            )
                        )
                        .frame(width: 100, height: 100)
                        .clipShape(Circle())

                    Image(systemName: badge.iconName)
                        .font(.system(size: 44, weight: .semibold))
                        .foregroundStyle(.white)
                        .offset(y: floatOffset * 0.4)
                }

                // Badge name + description
                VStack(spacing: 8) {
                    Text(badge.name)
                        .font(.system(size: 26, weight: .black, design: .rounded))
                        .foregroundStyle(.white)

                    Text(badge.description)
                        .font(.system(size: 15, weight: .regular, design: .rounded))
                        .foregroundStyle(.white.opacity(0.78))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 12)

                    // Category pill
                    Text(badgeCategoryLabel)
                        .font(.caption.bold())
                        .foregroundStyle(badgeColor)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 6)
                        .background(badgeColor.opacity(0.18))
                        .clipShape(Capsule())
                }

                // Encouragement for badge category
                Text(badgeEncouragement)
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.65))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 16)

                // CTA
                Button(action: onDismiss) {
                    HStack(spacing: 6) {
                        Image(systemName: "checkmark.seal.fill")
                        Text("Collect Badge!")
                            .font(.system(size: 17, weight: .bold, design: .rounded))
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, 36)
                    .padding(.vertical, 16)
                    .background(
                        LinearGradient(colors: [badgeColor, badgeColor.opacity(0.75)],
                                       startPoint: .leading, endPoint: .trailing)
                    )
                    .clipShape(Capsule())
                    .shadow(color: badgeColor.opacity(0.5), radius: 12, y: 6)
                }
            }
            .padding(.horizontal, 28)
            .padding(.vertical, 36)
            .scaleEffect(scale)
            .opacity(opacity)
        }
        .confetti(isActive: $showConfetti)
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.68)) {
                scale = 1; opacity = 1
            }
            pulse = true
            withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
                floatOffset = 8
            }
            withAnimation(.linear(duration: 1.8).repeatForever(autoreverses: false)) {
                shimmer = 1.5
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { showConfetti = true }
        }
    }

    private var badgeCategoryLabel: String {
        switch badge.category {
        case .english: return "📚 English"
        case .math:    return "🧮 Math"
        case .general: return "⭐ General"
        case .premium: return "👑 Premium"
        }
    }

    private var badgeEncouragement: String {
        switch badge.category {
        case .english: return "Your reading and writing skills are really shining!"
        case .math:    return "Numbers and logic — you're mastering them both!"
        case .general: return "Your dedication to learning every day is inspiring!"
        case .premium: return "You've reached an elite level — truly outstanding!"
        }
    }
}
