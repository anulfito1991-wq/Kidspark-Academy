//
//  ContentView.swift (RootView)
//  KidSpark Academy
//

import SwiftUI

struct RootView: View {
    @Environment(AppState.self) private var appState

    /// Queue of badge IDs waiting to be celebrated one at a time
    @State private var pendingBadges: [Badge] = []
    @State private var currentBadge: Badge? = nil

    var body: some View {
        Group {
            if !appState.isOnboarded {
                OnboardingView()
            } else {
                MainTabView()
            }
        }
        // Parental gate
        .sheet(isPresented: Bindable(appState).showParentalGate) {
            ParentalGateView()
                .environment(appState)
        }
        // Paywall
        .sheet(isPresented: Bindable(appState).showPaywall) {
            PaywallView()
                .environment(appState)
        }
        // Level-up overlay
        .overlay {
            if appState.showLevelUp, let level = appState.levelUpInfo {
                LevelUpView(
                    level: level,
                    ageTier: appState.activeChildProfile?.ageTier ?? .juniorLearners
                ) {
                    appState.showLevelUp = false
                    appState.levelUpInfo = nil
                }
                .transition(.opacity)
                .zIndex(100)
            }
        }
        // Badge unlock overlay — shows one at a time from queue
        .overlay {
            if let badge = currentBadge {
                BadgeUnlockView(
                    badge: badge,
                    ageTier: appState.activeChildProfile?.ageTier ?? .juniorLearners
                ) {
                    currentBadge = nil
                    showNextBadge()
                }
                .transition(.opacity)
                .zIndex(99)
            }
        }
        // Watch for newly unlocked badges from AppState
        .onChange(of: appState.newlyUnlockedBadges.count) { _, _ in
            if !appState.newlyUnlockedBadges.isEmpty {
                pendingBadges.append(contentsOf: appState.newlyUnlockedBadges)
                appState.newlyUnlockedBadges.removeAll()
                if currentBadge == nil { showNextBadge() }
            }
        }
    }

    private func showNextBadge() {
        guard !pendingBadges.isEmpty else { return }
        withAnimation(.spring(duration: 0.4)) {
            currentBadge = pendingBadges.removeFirst()
        }
    }
}
