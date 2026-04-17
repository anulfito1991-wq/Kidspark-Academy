//
//  AppState.swift
//  KidSpark Academy
//

import SwiftUI

@MainActor
@Observable
final class AppState {

    // MARK: - Auth / Session
    var isOnboarded: Bool = false
    var activeChildProfile: ChildProfile?
    var allProfiles: [ChildProfile] = []
    var subscriptionTier: SubscriptionTier = .free
    var isParentUnlocked: Bool = false      // True after parental gate passes

    // MARK: - Navigation
    var selectedTab: AppTab = .home
    var showPaywall: Bool = false
    var showParentalGate: Bool = false
    var parentalGateCompletion: (() -> Void)?

    // MARK: - Celebration Events
    var newlyUnlockedBadges: [Badge] = []
    var levelUpInfo: XPLevel? = nil
    var showLevelUp: Bool = false

    // MARK: - Daily Challenge
    /// True when the active profile has completed today's challenge.
    var dailyChallengeCompletedToday: Bool {
        guard let profile = activeChildProfile else { return false }
        guard let lastCompleted = profile.lastDailyChallengeDate else { return false }
        return Calendar.current.isDateInToday(lastCompleted)
    }

    func markDailyChallengeCompleted() {
        guard var profile = activeChildProfile else { return }
        profile.lastDailyChallengeDate = Date()
        updateActiveProfile(profile)
        saveToStorage()
    }

    // MARK: - Persistence keys
    private let profilesKey     = "ksa_profiles"
    private let onboardedKey    = "ksa_onboarded"
    private let tierKey         = "ksa_subscription_tier"

    init() {
        loadFromStorage()
    }

    // MARK: - Profile Management

    func addProfile(_ profile: ChildProfile) {
        guard allProfiles.count < subscriptionTier.maxChildProfiles else {
            // Apple Kids Category: IAP must be gated behind parental challenge.
            requestParentalGate { [weak self] in
                self?.showPaywall = true
            }
            return
        }
        allProfiles.append(profile)
        if activeChildProfile == nil { activeChildProfile = profile }
        saveToStorage()
    }

    func switchProfile(to profile: ChildProfile) {
        activeChildProfile = profile
    }

    func deleteProfile(_ profile: ChildProfile) {
        allProfiles.removeAll { $0.id == profile.id }
        if activeChildProfile?.id == profile.id {
            activeChildProfile = allProfiles.first
        }
        saveToStorage()
    }

    // MARK: - XP + Sparks

    func award(action: XPProgress.Action) {
        guard var profile = activeChildProfile else { return }
        let xp = XPProgress.xpFor(action)
        let sparks = XPProgress.sparksFor(action, multiplier: subscriptionTier.sparkEarnMultiplier)
        let previousLevel = profile.xpProgress.currentLevel
        profile.xpProgress.totalXP += xp
        profile.xpProgress.sparks += sparks
        if profile.xpProgress.currentLevel > previousLevel {
            levelUpInfo = profile.xpProgress.currentLevelInfo
            showLevelUp = true
        }
        updateActiveProfile(profile)
    }

    func applyLessonResult(_ result: LessonResult) {
        guard var profile = activeChildProfile else { return }
        let prevLevel = profile.xpProgress.currentLevel

        profile.xpProgress.totalXP  += result.xpEarned
        profile.xpProgress.sparks   += result.sparksEarned
        profile.completedLessonIDs.insert(result.lesson.id)
        profile.dailyLessonsCompletedToday += 1
        profile.dailyHintsUsedToday += result.hintsUsed
        profile.totalSecondsSpentToday += result.durationSeconds
        profile.updateStreak()

        // Mark daily challenge if this was one
        let isDaily = result.lesson.title.contains("Daily Challenge")
        if isDaily {
            profile.lastDailyChallengeDate = Date()
        }

        // Append lesson record to history
        let record = LessonRecord(
            date: Date(),
            subject: result.lesson.subject,
            topicTitle: result.lesson.title,
            score: result.score,
            durationSeconds: result.durationSeconds,
            hintsUsed: result.hintsUsed,
            wasDaily: isDaily
        )
        profile.addLessonRecord(record)

        // Badge evaluation
        let newBadges = BadgeService.evaluate(profile: &profile, result: result)
        if !newBadges.isEmpty {
            newlyUnlockedBadges.append(contentsOf: newBadges)
        }

        // Level-up detection
        if profile.xpProgress.currentLevel > prevLevel {
            levelUpInfo = profile.xpProgress.currentLevelInfo
            showLevelUp = true
        }

        updateActiveProfile(profile)
        NotificationService.scheduleStreakReminder(streakDays: profile.streakDays)
    }

    // MARK: - Session Limit

    var isSessionLimitReached: Bool {
        activeChildProfile?.isDailySessionLimitReached ?? false
    }

    func updateSessionLimit(_ minutes: Int?) {
        guard var profile = activeChildProfile else { return }
        profile.dailySessionLimitMinutes = minutes
        updateActiveProfile(profile)
    }

    func updatePlacementLevel(_ level: PlacementLevel) {
        guard var profile = activeChildProfile else { return }
        profile.placementLevel = level
        updateActiveProfile(profile)
    }

    // MARK: - Parental Gate

    func requestParentalGate(completion: @escaping () -> Void) {
        parentalGateCompletion = completion
        showParentalGate = true
    }

    func parentalGatePassed() {
        isParentUnlocked = true
        showParentalGate = false
        parentalGateCompletion?()
        parentalGateCompletion = nil
    }

    // MARK: - Lesson Limits

    func canStartLesson() -> Bool {
        activeChildProfile?.canStartLesson(tier: subscriptionTier) ?? false
    }

    // recordLessonCompleted() replaced by applyLessonResult(_:) — see below

    // MARK: - Private Helpers

    private func updateActiveProfile(_ profile: ChildProfile) {
        activeChildProfile = profile
        if let index = allProfiles.firstIndex(where: { $0.id == profile.id }) {
            allProfiles[index] = profile
        }
        saveToStorage()
    }

    private func saveToStorage() {
        if let data = try? JSONEncoder().encode(allProfiles) {
            UserDefaults.standard.set(data, forKey: profilesKey)
        }
        UserDefaults.standard.set(isOnboarded, forKey: onboardedKey)
        UserDefaults.standard.set(subscriptionTier.rawValue, forKey: tierKey)
    }

    private func loadFromStorage() {
        isOnboarded = UserDefaults.standard.bool(forKey: onboardedKey)
        if let data = UserDefaults.standard.data(forKey: profilesKey),
           let profiles = try? JSONDecoder().decode([ChildProfile].self, from: data) {
            allProfiles = profiles
            activeChildProfile = profiles.first
        }
        if let tierRaw = UserDefaults.standard.string(forKey: tierKey),
           let tier = SubscriptionTier(rawValue: tierRaw) {
            subscriptionTier = tier
        }
    }
}

// MARK: - Tab Definition
enum AppTab: String, CaseIterable {
    case home       = "Home"
    case english    = "English"
    case math       = "Math"
    case rewards    = "Rewards"
    case progress   = "Progress"

    var iconName: String {
        switch self {
        case .home:     return "house.fill"
        case .english:  return "book.fill"
        case .math:     return "plus.forwardslash.minus"
        case .rewards:  return "star.fill"
        case .progress: return "chart.bar.fill"
        }
    }
}
