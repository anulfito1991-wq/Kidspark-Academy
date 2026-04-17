//
//  XPProgress.swift
//  KidSpark Academy
//

import Foundation

struct XPLevel {
    let level: Int
    let title: String
    let xpRequired: Int
    let rewardDescription: String
}

struct XPProgress: Codable {
    var totalXP: Int = 0
    var sparks: Int = 0         // Spendable currency

    var currentLevel: Int {
        XPProgress.levelFor(xp: totalXP)
    }

    var currentLevelInfo: XPLevel {
        XPProgress.levels[currentLevel - 1]
    }

    var nextLevelInfo: XPLevel? {
        guard currentLevel < XPProgress.levels.count else { return nil }
        return XPProgress.levels[currentLevel]
    }

    var progressToNextLevel: Double {
        guard let next = nextLevelInfo else { return 1.0 }
        let current = currentLevelInfo
        let earned = totalXP - current.xpRequired
        let needed = next.xpRequired - current.xpRequired
        return Double(earned) / Double(needed)
    }

    var xpToNextLevel: Int {
        guard let next = nextLevelInfo else { return 0 }
        return next.xpRequired - totalXP
    }

    // MARK: - XP Rewards

    enum Action {
        case completeLesson
        case perfectScore
        case dailyLogin
        case weeklyStreakBonus
        case firstAttemptCorrect
        case completeModule
        case hintNotUsed
        case speedBonus
    }

    static func xpFor(_ action: Action) -> Int {
        switch action {
        case .completeLesson:       return 10
        case .perfectScore:         return 25
        case .dailyLogin:           return 5
        case .weeklyStreakBonus:    return 50
        case .firstAttemptCorrect:  return 3
        case .completeModule:       return 100
        case .hintNotUsed:          return 5
        case .speedBonus:           return 10
        }
    }

    static func sparksFor(_ action: Action, multiplier: Double = 1.0) -> Int {
        let base: Int
        switch action {
        case .completeLesson:       base = 5
        case .perfectScore:         base = 15
        case .dailyLogin:           base = 10
        case .weeklyStreakBonus:    base = 50
        case .completeModule:       base = 30
        default:                    base = 0
        }
        return Int(Double(base) * multiplier)
    }

    // MARK: - Levels Table

    static let levels: [XPLevel] = [
        XPLevel(level: 1,  title: "Spark Seed",         xpRequired: 0,      rewardDescription: "Starter avatar"),
        XPLevel(level: 2,  title: "Flame Finder",        xpRequired: 100,    rewardDescription: "New color theme"),
        XPLevel(level: 3,  title: "Word Wizard",         xpRequired: 250,    rewardDescription: "Exclusive avatar frame"),
        XPLevel(level: 4,  title: "Math Maverick",       xpRequired: 500,    rewardDescription: "Mini-game unlocked"),
        XPLevel(level: 5,  title: "Super Scholar",       xpRequired: 1_000,  rewardDescription: "Badge frame"),
        XPLevel(level: 6,  title: "Bright Star",         xpRequired: 2_000,  rewardDescription: "Animated background"),
        XPLevel(level: 7,  title: "Knowledge Knight",    xpRequired: 3_500,  rewardDescription: "Exclusive badge"),
        XPLevel(level: 8,  title: "Academy Champion",    xpRequired: 5_000,  rewardDescription: "Trophy shelf item"),
        XPLevel(level: 9,  title: "Grand Explorer",      xpRequired: 7_500,  rewardDescription: "Premium avatar preview"),
        XPLevel(level: 10, title: "KidSpark Legend",     xpRequired: 10_000, rewardDescription: "KidSpark Legend badge"),
    ]

    static func levelFor(xp: Int) -> Int {
        var level = 1
        for l in levels {
            if xp >= l.xpRequired { level = l.level }
        }
        return level
    }
}
