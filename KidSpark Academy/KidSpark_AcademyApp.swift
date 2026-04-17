//
//  KidSpark_AcademyApp.swift
//  KidSpark Academy
//

import SwiftUI
import UIKit

@main
struct KidSpark_AcademyApp: App {

    @State private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(appState)
                .task {
                    // Request notification permission after first onboarding
                    if appState.isOnboarded {
                        await NotificationService.requestPermission()
                        NotificationService.clearBadgeCount()
                    }
                }
                .onReceive(NotificationCenter.default.publisher(
                    for: UIApplication.didBecomeActiveNotification)
                ) { _ in
                    NotificationService.clearBadgeCount()
                    NotificationService.cancelStreakReminder()
                }
        }
    }
}
