//
//  ChildProfile.swift
//  KidSpark Academy
//

import Foundation

// MARK: - Placement Level

/// Set during the onboarding diagnostic quiz. Used to surface appropriate
/// content difficulty and shown in the parent dashboard.
enum PlacementLevel: String, Codable {
    case beginning   // Below age expectation
    case developing  // At age expectation (default)
    case advanced    // Above age expectation

    var label: String {
        switch self {
        case .beginning:  return "Building Foundations"
        case .developing: return "On Track"
        case .advanced:   return "Advanced Learner"
        }
    }

    var icon: String {
        switch self {
        case .beginning:  return "seedling"
        case .developing: return "chart.line.uptrend.xyaxis"
        case .advanced:   return "star.fill"
        }
    }
}

// MARK: - ChildProfile

struct ChildProfile: Identifiable, Codable {
    let id: UUID
    var displayName: String
    var age: Int
    var avatarID: String
    var ageTier: AgeTier
    var xpProgress: XPProgress
    var badges: [Badge]
    var streakDays: Int
    var lastLoginDate: Date?
    var lastDailyChallengeDate: Date?

    // Daily counters (reset each new calendar day)
    var dailyLessonsCompletedToday: Int
    var dailyHintsUsedToday: Int
    var totalSecondsSpentToday: Int    // tracks screen-on-task time

    // All-time records
    var completedLessonIDs: Set<UUID>
    var lessonHistory: [LessonRecord]  // last 60 sessions, newest first
    var createdAt: Date

    // Parental settings
    var dailySessionLimitMinutes: Int? // nil = unlimited

    // Placement
    var placementLevel: PlacementLevel

    init(
        id: UUID = UUID(),
        displayName: String,
        age: Int,
        avatarID: String = "avatar_01"
    ) {
        self.id = id
        self.displayName = displayName
        self.age = age
        self.avatarID = avatarID
        self.ageTier = AgeTier.tierFor(age: age)
        self.xpProgress = XPProgress()
        self.badges = Badge.all
        self.streakDays = 0
        self.lastLoginDate = nil
        self.lastDailyChallengeDate = nil
        self.dailyLessonsCompletedToday = 0
        self.dailyHintsUsedToday = 0
        self.totalSecondsSpentToday = 0
        self.completedLessonIDs = []
        self.lessonHistory = []
        self.createdAt = Date()
        self.dailySessionLimitMinutes = nil
        self.placementLevel = .developing
    }

    // MARK: - Computed helpers

    var currentLevel: Int { xpProgress.currentLevel }
    var currentLevelTitle: String { xpProgress.currentLevelInfo.title }
    var unlockedBadges: [Badge] { badges.filter { $0.isUnlocked } }

    /// True when the daily session limit has been reached today.
    var isDailySessionLimitReached: Bool {
        guard let limit = dailySessionLimitMinutes else { return false }
        return totalSecondsSpentToday >= limit * 60
    }

    /// Minutes spent today, formatted for display.
    var minutesSpentTodayLabel: String {
        let mins = totalSecondsSpentToday / 60
        return mins == 1 ? "1 min" : "\(mins) min"
    }

    func canStartLesson(tier: SubscriptionTier) -> Bool {
        guard !isDailySessionLimitReached else { return false }
        return dailyLessonsCompletedToday < tier.dailyLessonLimit
    }

    func canUseHint(tier: SubscriptionTier) -> Bool {
        dailyHintsUsedToday < tier.dailyHintLimit
    }

    mutating func resetDailyCountsIfNeeded() {
        guard let last = lastLoginDate else {
            dailyLessonsCompletedToday = 0
            dailyHintsUsedToday = 0
            totalSecondsSpentToday = 0
            return
        }
        if !Calendar.current.isDateInToday(last) {
            dailyLessonsCompletedToday = 0
            dailyHintsUsedToday = 0
            totalSecondsSpentToday = 0
        }
    }

    mutating func updateStreak() {
        let today = Date()
        if let last = lastLoginDate {
            if Calendar.current.isDateInYesterday(last) {
                streakDays += 1
            } else if !Calendar.current.isDateInToday(last) {
                streakDays = 1
            }
        } else {
            streakDays = 1
        }
        lastLoginDate = today
    }

    /// Append a lesson record, keeping only the 60 most recent.
    mutating func addLessonRecord(_ record: LessonRecord) {
        lessonHistory.insert(record, at: 0)
        if lessonHistory.count > 60 {
            lessonHistory = Array(lessonHistory.prefix(60))
        }
    }
}

// MARK: - Backward-compatible Codable

extension ChildProfile {
    enum CodingKeys: String, CodingKey {
        case id, displayName, age, avatarID, ageTier, xpProgress, badges
        case streakDays, lastLoginDate, lastDailyChallengeDate
        case dailyLessonsCompletedToday, dailyHintsUsedToday, totalSecondsSpentToday
        case completedLessonIDs, lessonHistory, createdAt
        case dailySessionLimitMinutes, placementLevel
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id           = try c.decode(UUID.self,         forKey: .id)
        displayName  = try c.decode(String.self,       forKey: .displayName)
        age          = try c.decode(Int.self,          forKey: .age)
        avatarID     = try c.decode(String.self,       forKey: .avatarID)
        ageTier      = try c.decode(AgeTier.self,      forKey: .ageTier)
        xpProgress   = try c.decode(XPProgress.self,   forKey: .xpProgress)
        badges       = try c.decode([Badge].self,      forKey: .badges)
        streakDays   = try c.decode(Int.self,          forKey: .streakDays)
        lastLoginDate          = try? c.decode(Date.self, forKey: .lastLoginDate)
        lastDailyChallengeDate = try? c.decode(Date.self, forKey: .lastDailyChallengeDate)
        dailyLessonsCompletedToday = try c.decode(Int.self, forKey: .dailyLessonsCompletedToday)
        dailyHintsUsedToday        = try c.decode(Int.self, forKey: .dailyHintsUsedToday)
        completedLessonIDs = try c.decode(Set<UUID>.self, forKey: .completedLessonIDs)
        createdAt = try c.decode(Date.self, forKey: .createdAt)
        // New fields — default gracefully for existing saved profiles
        totalSecondsSpentToday   = (try? c.decode(Int.self,            forKey: .totalSecondsSpentToday))   ?? 0
        lessonHistory            = (try? c.decode([LessonRecord].self,  forKey: .lessonHistory))            ?? []
        dailySessionLimitMinutes = try? c.decode(Int.self,              forKey: .dailySessionLimitMinutes)
        placementLevel           = (try? c.decode(PlacementLevel.self,  forKey: .placementLevel))           ?? .developing
    }
}
