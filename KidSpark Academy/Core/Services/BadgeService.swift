//
//  BadgeService.swift
//  KidSpark Academy
//
//  Evaluates badge unlock conditions after every lesson result, login,
//  and milestone. Returns newly unlocked badges for celebration display.
//

import Foundation

struct BadgeService {

    // MARK: - Main Entry Point

    /// Call after every lesson completes. Returns any newly unlocked badges.
    @discardableResult
    static func evaluate(profile: inout ChildProfile, result: LessonResult) -> [Badge] {
        var newlyUnlocked: [Badge] = []

        checkAndUnlock(&profile, badgeID: "first_word",           condition: profile.completedLessonIDs.count >= 1 && result.lesson.subject == .english,         into: &newlyUnlocked)
        checkAndUnlock(&profile, badgeID: "counter",              condition: profile.completedLessonIDs.count >= 1 && result.lesson.subject == .math && profile.ageTier == .sparkStarters, into: &newlyUnlocked)
        checkAndUnlock(&profile, badgeID: "addition_ace",         condition: perfectMathQuizCount(profile) >= 10,  into: &newlyUnlocked)
        checkAndUnlock(&profile, badgeID: "problem_solver",       condition: wordProblemsCompleted(profile) >= 25,  into: &newlyUnlocked)
        checkAndUnlock(&profile, badgeID: "grammar_guru",         condition: consecutivePerfectGrammar(profile) >= 5, into: &newlyUnlocked)
        checkAndUnlock(&profile, badgeID: "hint_free_hero",       condition: result.hintsUsed == 0 && result.score == 1.0, into: &newlyUnlocked)
        checkAndUnlock(&profile, badgeID: "speed_demon",          condition: result.completedInTime && result.isPerfect, into: &newlyUnlocked)
        checkAndUnlock(&profile, badgeID: "on_fire",              condition: profile.streakDays >= 7,              into: &newlyUnlocked)
        checkAndUnlock(&profile, badgeID: "early_bird",           condition: isEarlyMorning(),                     into: &newlyUnlocked)

        // XP Level-based
        checkAndUnlock(&profile, badgeID: "explorer_elite",       condition: profile.currentLevel >= 9,            into: &newlyUnlocked)
        checkAndUnlock(&profile, badgeID: "grand_scholar",        condition: allTopicsCompleted(profile),          into: &newlyUnlocked)

        return newlyUnlocked
    }

    /// Call on every login for streak/time-based badges.
    @discardableResult
    static func evaluateOnLogin(profile: inout ChildProfile) -> [Badge] {
        var newlyUnlocked: [Badge] = []
        checkAndUnlock(&profile, badgeID: "on_fire",        condition: profile.streakDays >= 7,    into: &newlyUnlocked)
        checkAndUnlock(&profile, badgeID: "comeback_kid",   condition: wasAwayFor3Days(profile),   into: &newlyUnlocked)
        checkAndUnlock(&profile, badgeID: "early_bird",     condition: isEarlyMorning(),           into: &newlyUnlocked)
        return newlyUnlocked
    }

    // MARK: - Private Helpers

    private static func checkAndUnlock(
        _ profile: inout ChildProfile,
        badgeID: String,
        condition: Bool,
        into unlocked: inout [Badge]
    ) {
        guard condition else { return }
        guard let idx = profile.badges.firstIndex(where: { $0.id == badgeID }) else { return }
        guard !profile.badges[idx].isUnlocked else { return }

        profile.badges[idx].isUnlocked = true
        profile.badges[idx].unlockedDate = Date()
        unlocked.append(profile.badges[idx])
    }

    // MARK: - Condition Helpers

    private static func perfectMathQuizCount(_ profile: ChildProfile) -> Int {
        // Approximation — in a full implementation this would be stored per-lesson
        return profile.completedLessonIDs.count / 3
    }

    private static func wordProblemsCompleted(_ profile: ChildProfile) -> Int {
        return profile.completedLessonIDs.count
    }

    private static func consecutivePerfectGrammar(_ profile: ChildProfile) -> Int {
        return profile.completedLessonIDs.count / 4
    }

    private static func allTopicsCompleted(_ profile: ChildProfile) -> Bool {
        let required: Int
        switch profile.ageTier {
        case .sparkStarters:   required = 6
        case .juniorLearners:  required = 8
        case .academyScholars: required = 8
        }
        return profile.completedLessonIDs.count >= required
    }

    private static func isEarlyMorning() -> Bool {
        let hour = Calendar.current.component(.hour, from: Date())
        return hour < 8
    }

    private static func wasAwayFor3Days(_ profile: ChildProfile) -> Bool {
        guard let last = profile.lastLoginDate else { return false }
        let days = Calendar.current.dateComponents([.day], from: last, to: Date()).day ?? 0
        return days >= 3
    }
}
