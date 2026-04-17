//
//  RewardsView.swift
//  KidSpark Academy
//

import SwiftUI

struct RewardsView: View {
    @Environment(AppState.self) private var appState
    @State private var selectedCategory: BadgeCategory? = nil

    private var profile: ChildProfile? { appState.activeChildProfile }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {

                    // Sparks balance
                    if let profile {
                        SparkBalanceView(sparks: profile.xpProgress.sparks)
                            .padding(.horizontal)
                    }

                    // Level card
                    if let profile {
                        LevelCardView(xpProgress: profile.xpProgress)
                            .padding(.horizontal)
                    }

                    // Badge shelf
                    BadgeShelfView(
                        badges: filteredBadges,
                        isPremium: appState.subscriptionTier.isPremium
                    )
                    .padding(.horizontal)
                }
                .padding(.top)
            }
            .navigationTitle("Rewards")
            .background(Color.brandBackground.ignoresSafeArea())
        }
    }

    private var filteredBadges: [Badge] {
        profile?.badges ?? Badge.all
    }
}

// MARK: - Spark Balance

private struct SparkBalanceView: View {
    let sparks: Int

    var body: some View {
        HStack {
            Image(systemName: "bolt.circle.fill")
                .font(.title)
                .foregroundStyle(.brandSecondary)
            VStack(alignment: .leading) {
                Text("Sparks")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text("\(sparks) ⚡")
                    .font(.title2.bold())
            }
            Spacer()
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.05), radius: 6)
    }
}

// MARK: - Level Card

private struct LevelCardView: View {
    let xpProgress: XPProgress

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                VStack(alignment: .leading) {
                    Text("Level \(xpProgress.currentLevel)")
                        .font(.title2.bold())
                    Text(xpProgress.currentLevelInfo.title)
                        .font(.subheadline)
                        .foregroundStyle(.brandPrimary)
                }
                Spacer()
                Text("\(xpProgress.totalXP) XP")
                    .font(.headline)
                    .foregroundStyle(.secondary)
            }

            SwiftUI.ProgressView(value: xpProgress.progressToNextLevel)
                .tint(.brandPrimary)

            if let next = xpProgress.nextLevelInfo {
                Text("\(xpProgress.xpToNextLevel) XP to \(next.title)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.05), radius: 6)
    }
}

// MARK: - Badge Shelf

struct BadgeShelfView: View {
    let badges: [Badge]
    let isPremium: Bool

    private let columns = [GridItem(.adaptive(minimum: 80), spacing: 16)]

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Badges")
                .font(.headline)

            LazyVGrid(columns: columns, spacing: 16) {
                ForEach(badges) { badge in
                    BadgeTileView(badge: badge, isPremium: isPremium)
                }
            }
        }
    }
}

private struct BadgeTileView: View {
    let badge: Badge
    let isPremium: Bool

    private var isLocked: Bool {
        badge.isPremiumOnly && !isPremium
    }

    var body: some View {
        VStack(spacing: 6) {
            ZStack {
                Circle()
                    .fill(badge.isUnlocked ? Color.brandPrimary : Color(.systemGray5))
                    .frame(width: 60, height: 60)

                Image(systemName: badge.iconName)
                    .font(.title2)
                    .foregroundStyle(badge.isUnlocked ? .white : .gray)

                if isLocked {
                    Image(systemName: "lock.fill")
                        .font(.caption)
                        .foregroundStyle(.white)
                        .frame(width: 20, height: 20)
                        .background(Color.gray)
                        .clipShape(Circle())
                        .offset(x: 20, y: 20)
                }
            }

            Text(badge.name)
                .font(.caption2)
                .multilineTextAlignment(.center)
                .foregroundStyle(badge.isUnlocked ? .primary : .secondary)
                .lineLimit(2)
        }
        .frame(width: 80)
        .opacity(isLocked ? 0.6 : 1.0)
    }
}
