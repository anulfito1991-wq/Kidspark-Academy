//
//  MainTabView.swift
//  KidSpark Academy
//

import SwiftUI

struct MainTabView: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        @Bindable var state = appState

        TabView(selection: $state.selectedTab) {
            HomeView()
                .tabItem { Label(AppTab.home.rawValue,     systemImage: AppTab.home.iconName) }
                .tag(AppTab.home)

            EnglishModuleView()
                .tabItem { Label(AppTab.english.rawValue,  systemImage: AppTab.english.iconName) }
                .tag(AppTab.english)

            MathModuleView()
                .tabItem { Label(AppTab.math.rawValue,     systemImage: AppTab.math.iconName) }
                .tag(AppTab.math)

            RewardsView()
                .tabItem { Label(AppTab.rewards.rawValue,  systemImage: AppTab.rewards.iconName) }
                .tag(AppTab.rewards)

            ProgressView()
                .tabItem { Label(AppTab.progress.rawValue, systemImage: AppTab.progress.iconName) }
                .tag(AppTab.progress)
        }
        .tint(.brandPrimary)
    }
}
