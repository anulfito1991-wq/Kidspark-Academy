//
//  EncouragementService.swift
//  KidSpark Academy
//
//  Provides child-friendly encouragement messages tied to XP milestones,
//  streaks, badge unlocks, and learning behaviours.
//  All messages are designed to reinforce good habits and app retention.
//

import SwiftUI

// MARK: - Message Model

struct EncouragementMessage {
    let headline: String
    let body: String
    let emoji: String
    let accentColor: EncouragementColor

    enum EncouragementColor {
        case gold, purple, green, coral, blue, pink
        var color: Color {
            switch self {
            case .gold:   return Color(red: 0.98, green: 0.75, blue: 0.14)
            case .purple: return Color(red: 0.55, green: 0.27, blue: 0.96)
            case .green:  return Color(red: 0.13, green: 0.78, blue: 0.44)
            case .coral:  return Color(red: 0.98, green: 0.35, blue: 0.47)
            case .blue:   return Color(red: 0.18, green: 0.62, blue: 0.98)
            case .pink:   return Color(red: 0.96, green: 0.33, blue: 0.72)
            }
        }
    }
}

// MARK: - Triggers

enum EncouragementTrigger {
    case levelUp(XPLevel)
    case streakMilestone(Int)        // 3, 7, 14, 30+ days
    case perfectScore
    case dailyChallengeComplete
    case dailyGoalComplete(Int)      // lessons completed today
    case firstLessonOfDay
    case comeback                    // returning after 3+ days away
    case microLessonComplete
    case hintFreeLesson              // completed without hints
}

// MARK: - Service

final class EncouragementService {

    static let shared = EncouragementService()
    private init() {}

    func message(for trigger: EncouragementTrigger, tier: AgeTier) -> EncouragementMessage {
        switch trigger {

        // ── Level-Up ──────────────────────────────────────────────────────
        case .levelUp(let level):
            return levelUpMessage(level: level, tier: tier)

        // ── Streak Milestones ─────────────────────────────────────────────
        case .streakMilestone(let days):
            return streakMessage(days: days, tier: tier)

        // ── Perfect Score ─────────────────────────────────────────────────
        case .perfectScore:
            return perfectScoreMessage(tier: tier)

        // ── Daily Challenge ───────────────────────────────────────────────
        case .dailyChallengeComplete:
            return .init(
                headline: "Challenge Conquered! ⭐",
                body: dailyChallengeBody(tier: tier),
                emoji: "⭐",
                accentColor: .gold
            )

        // ── Daily Goal ────────────────────────────────────────────────────
        case .dailyGoalComplete(let count):
            let body = count >= 5
                ? "You did \(count) lessons today — you're AMAZING!"
                : "Daily goal smashed! Come back tomorrow to keep your streak!"
            return .init(
                headline: "Daily Goal Complete! 🎯",
                body: body,
                emoji: "🎯",
                accentColor: .green
            )

        // ── First Lesson of the Day ───────────────────────────────────────
        case .firstLessonOfDay:
            return .init(
                headline: firstLessonHeadline(tier: tier),
                body: "Every lesson makes you a little bit smarter. Keep it up!",
                emoji: "☀️",
                accentColor: .gold
            )

        // ── Comeback ──────────────────────────────────────────────────────
        case .comeback:
            return .init(
                headline: "You're Back! 🎉",
                body: comebackBody(tier: tier),
                emoji: "🎉",
                accentColor: .purple
            )

        // ── Micro Lesson ──────────────────────────────────────────────────
        case .microLessonComplete:
            return .init(
                headline: "Quick Win! ⚡",
                body: "3 questions done in a flash! Every bit of practice counts!",
                emoji: "⚡",
                accentColor: .blue
            )

        // ── Hint-Free Lesson ──────────────────────────────────────────────
        case .hintFreeLesson:
            return .init(
                headline: "No Hints Needed! 🧠",
                body: hintFreeBody(tier: tier),
                emoji: "🧠",
                accentColor: .purple
            )
        }
    }

    // MARK: - Level-Up Messages (level-specific, age-aware)

    private func levelUpMessage(level: XPLevel, tier: AgeTier) -> EncouragementMessage {
        let (headline, body) = levelUpContent(level.level, tier: tier)
        return .init(headline: headline, body: body, emoji: levelEmoji(level.level), accentColor: .gold)
    }

    private func levelUpContent(_ level: Int, tier: AgeTier) -> (String, String) {
        let isYoung = tier == .sparkStarters
        switch level {
        case 2:
            return ("You've Got the Spark! 🔥",
                    isYoung ? "You did it! You're growing and learning every day!" :
                              "Your brain is firing up — keep that momentum going!")
        case 3:
            return ("Word Wizard! 📚",
                    isYoung ? "You know so many words now! Your friends will be amazed!" :
                              "Your vocabulary and reading skills are taking off fast!")
        case 4:
            return ("Math Maverick! 🧮",
                    isYoung ? "Numbers love you! You're getting SO good at math!" :
                              "You're crushing numbers like a pro. Keep pushing!")
        case 5:
            return ("Super Scholar! 🌟",
                    "You're halfway to legendary! You should be SO proud of yourself.")
        case 6:
            return ("Bright Star! ⭐",
                    isYoung ? "You light up every lesson! Your hard work really shows!" :
                              "Your consistency is paying off. You're shining bright!")
        case 7:
            return ("Knowledge Knight! ⚔️",
                    "You've learned so much — you're ready to take on any challenge!")
        case 8:
            return ("Academy Champion! 🏆",
                    "Champion-level effort, champion-level results. Incredible work!")
        case 9:
            return ("Grand Explorer! 🚀",
                    "One more level to go... you're SO close to legendary status!")
        case 10:
            return ("🌟 KIDSPARK LEGEND! 🌟",
                    "You reached the highest level! You are officially a KidSpark Legend. Amazing!")
        default:
            return ("Level Up! 🎉", "You're growing stronger with every lesson!")
        }
    }

    private func levelEmoji(_ level: Int) -> String {
        let emojis = ["🌱","🔥","📚","🧮","🌟","⭐","⚔️","🏆","🚀","👑"]
        return emojis[min(level - 1, emojis.count - 1)]
    }

    // MARK: - Streak Messages

    private func streakMessage(days: Int, tier: AgeTier) -> EncouragementMessage {
        let isYoung = tier == .sparkStarters
        switch days {
        case 3:
            return .init(
                headline: "3-Day Streak! 🔥",
                body: isYoung ? "3 days learning in a row! You're building super brain power!"
                              : "3 days in a row — you're building a real learning habit!",
                emoji: "🔥", accentColor: .coral
            )
        case 7:
            return .init(
                headline: "One Full Week! 📅",
                body: "7 days straight! You've proven you're serious about learning. Incredible!",
                emoji: "📅", accentColor: .gold
            )
        case 14:
            return .init(
                headline: "Two Weeks Strong! 💪",
                body: isYoung ? "14 days! That's like reading 14 books! You are SO amazing!"
                              : "Two weeks of daily learning — your teachers would be so proud!",
                emoji: "💪", accentColor: .purple
            )
        case 30:
            return .init(
                headline: "30-Day Legend! 🏅",
                body: "A WHOLE MONTH of learning every single day. You are absolutely legendary!",
                emoji: "🏅", accentColor: .gold
            )
        default:
            let body = days > 30
                ? "\(days) days in a row! You never give up — that's your superpower!"
                : "\(days)-day streak! You're unstoppable!"
            return .init(headline: "\(days)-Day Streak! 🔥", body: body, emoji: "🔥", accentColor: .coral)
        }
    }

    // MARK: - Perfect Score Messages

    private func perfectScoreMessage(tier: AgeTier) -> EncouragementMessage {
        let messages: [(String, String)] = tier == .sparkStarters
        ? [
            ("Perfect! 💯", "You got every single one right! You're so smart!"),
            ("Amazing! 🌟", "Not one mistake! Your brain is working so hard!"),
            ("100%! 🎯",    "Wow! You knew ALL the answers! How did you do that?!"),
        ]
        : [
            ("Flawless! 💯", "Perfect score! Not a single wrong answer — incredible focus!"),
            ("100% 🎯",      "You nailed every question. That's real mastery!"),
            ("Perfect! 🧠",  "Full marks! When you put your mind to it, nothing can stop you!"),
        ]
        let pick = messages[Int.random(in: 0..<messages.count)]
        return .init(headline: pick.0, body: pick.1, emoji: "💯", accentColor: .gold)
    }

    // MARK: - Helper Bodies

    private func dailyChallengeBody(_ tier: AgeTier) -> String {
        tier == .sparkStarters
            ? "You took on today's challenge and WON! Come back tomorrow for another one! 🌟"
            : "Daily challenge done! You pushed yourself past your comfort zone — that's how growth happens!"
    }

    private func firstLessonHeadline(_ tier: AgeTier) -> String {
        tier == .sparkStarters ? "Great Start! ☀️" : "Learning Streak Started! ☀️"
    }

    private func comebackBody(_ tier: AgeTier) -> String {
        tier == .sparkStarters
            ? "We missed you so much! Let's jump back into the fun!"
            : "Life gets busy — but you came back! Your streak resets, but your knowledge never does."
    }

    private func hintFreeBody(_ tier: AgeTier) -> String {
        tier == .sparkStarters
            ? "You solved it all by yourself! No hints needed! You're SO clever!"
            : "You trusted yourself and got through it without any hints. That's real confidence!"
    }
}
