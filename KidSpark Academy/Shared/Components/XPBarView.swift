//
//  XPBarView.swift
//  KidSpark Academy
//
//  Exciting XP progress bar with a star level badge, milestone tick marks,
//  gradient fill with glow, and a friendly "X XP to <Title>" label.
//

import SwiftUI

struct XPBarView: View {
    let xpProgress: XPProgress

    private var level: Int       { xpProgress.currentLevel }
    private var progress: Double { xpProgress.progressToNextLevel }

    var body: some View {
        HStack(alignment: .center, spacing: 14) {

            // ── Star level badge ──────────────────────────────────────────
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [.brandPrimary, .brandAccent],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 46, height: 46)
                    .shadow(color: .brandPrimary.opacity(0.40), radius: 6, y: 3)

                VStack(spacing: -3) {
                    Image(systemName: "star.fill")
                        .font(.system(size: 8, weight: .bold))
                        .foregroundStyle(.white.opacity(0.85))
                    Text("\(level)")
                        .font(.system(size: 18, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                }
            }

            // ── Bar + labels ──────────────────────────────────────────────
            VStack(alignment: .leading, spacing: 5) {

                // Level title + XP total
                HStack {
                    Text(xpProgress.currentLevelInfo.title)
                        .font(.subheadline.bold())
                        .foregroundStyle(.brandPrimary)
                    Spacer()
                    Text("\(xpProgress.totalXP) XP")
                        .font(.caption.bold())
                        .foregroundStyle(.brandPrimary.opacity(0.75))
                }

                // Progress bar
                GeometryReader { geo in
                    let barWidth = geo.size.width
                    ZStack(alignment: .leading) {

                        // Track
                        Capsule()
                            .fill(Color.brandPrimary.opacity(0.10))
                            .frame(height: 14)

                        // Gradient fill with glow
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [.brandPrimary, .brandAccent],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: max(14, barWidth * progress), height: 14)
                            .shadow(color: .brandPrimary.opacity(0.45), radius: 5)
                            .animation(.spring(duration: 0.6), value: progress)

                        // Milestone tick marks at 25 %, 50 %, 75 %
                        ForEach([0.25, 0.50, 0.75], id: \.self) { fraction in
                            Rectangle()
                                .fill(.white.opacity(0.55))
                                .frame(width: 2, height: 10)
                                .offset(x: barWidth * fraction - 1)
                        }
                    }
                    .frame(height: 14)
                }
                .frame(height: 14)

                // Next-level hint
                if let next = xpProgress.nextLevelInfo {
                    Text("\(xpProgress.xpToNextLevel) XP to \(next.title)")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.06), radius: 6, y: 2)
    }
}

#Preview {
    var xp = XPProgress()
    xp.totalXP = 175
    return XPBarView(xpProgress: xp)
        .padding()
        .background(Color.brandBackground)
}
