//
//  Badge.swift
//  KidSpark Academy
//

import Foundation

enum BadgeCategory: String, Codable {
    case english = "English"
    case math    = "Math"
    case general = "General"
    case premium = "Premium"
}

struct Badge: Identifiable, Codable, Equatable {
    let id: String
    let name: String
    let description: String
    let iconName: String        // SF Symbol or custom asset name
    let category: BadgeCategory
    let isPremiumOnly: Bool
    var isUnlocked: Bool
    var unlockedDate: Date?

    static let all: [Badge] = [
        // English
        Badge(id: "first_word",         name: "First Word",         description: "Complete your first English lesson",             iconName: "book.fill",               category: .english, isPremiumOnly: false, isUnlocked: false),
        Badge(id: "bookworm",           name: "Bookworm",           description: "Read 10 passages",                               iconName: "books.vertical.fill",      category: .english, isPremiumOnly: false, isUnlocked: false),
        Badge(id: "vocabulary_vault",   name: "Vocabulary Vault",   description: "Learn 50 new words",                             iconName: "text.book.closed.fill",    category: .english, isPremiumOnly: false, isUnlocked: false),
        Badge(id: "grammar_guru",       name: "Grammar Guru",       description: "5 perfect grammar quizzes in a row",             iconName: "checkmark.seal.fill",      category: .english, isPremiumOnly: false, isUnlocked: false),
        Badge(id: "story_starter",      name: "Story Starter",      description: "Submit your first writing prompt",               iconName: "pencil.and.outline",       category: .english, isPremiumOnly: false, isUnlocked: false),

        // Math
        Badge(id: "counter",            name: "Counter",            description: "Count to 100",                                   iconName: "number.circle.fill",       category: .math,    isPremiumOnly: false, isUnlocked: false),
        Badge(id: "addition_ace",       name: "Addition Ace",       description: "10 perfect addition quizzes",                    iconName: "plus.circle.fill",         category: .math,    isPremiumOnly: false, isUnlocked: false),
        Badge(id: "multiplication_master", name: "Multiplication Master", description: "Complete all times tables",                iconName: "xmark.circle.fill",        category: .math,    isPremiumOnly: false, isUnlocked: false),
        Badge(id: "problem_solver",     name: "Problem Solver",     description: "Complete 25 word problems",                      iconName: "lightbulb.fill",           category: .math,    isPremiumOnly: false, isUnlocked: false),
        Badge(id: "speed_demon",        name: "Speed Demon",        description: "Beat the timer 10 times",                        iconName: "bolt.fill",                category: .math,    isPremiumOnly: false, isUnlocked: false),

        // General
        Badge(id: "on_fire",            name: "On Fire",            description: "Achieve a 7-day streak",                         iconName: "flame.fill",               category: .general, isPremiumOnly: false, isUnlocked: false),
        Badge(id: "comeback_kid",       name: "Comeback Kid",       description: "Return after 3+ days away",                      iconName: "arrow.counterclockwise",   category: .general, isPremiumOnly: false, isUnlocked: false),
        Badge(id: "hint_free_hero",     name: "Hint-Free Hero",     description: "Complete a full lesson without hints",           iconName: "brain.head.profile",       category: .general, isPremiumOnly: false, isUnlocked: false),
        Badge(id: "early_bird",         name: "Early Bird",         description: "Complete a lesson before 8am",                   iconName: "sunrise.fill",             category: .general, isPremiumOnly: false, isUnlocked: false),

        // Premium Exclusive
        Badge(id: "explorer_elite",     name: "Explorer Elite",     description: "Reach Level 9",                                  iconName: "star.circle.fill",         category: .premium, isPremiumOnly: true,  isUnlocked: false),
        Badge(id: "grand_scholar",      name: "Grand Scholar",      description: "Master all subjects in your age tier",           iconName: "graduationcap.fill",       category: .premium, isPremiumOnly: true,  isUnlocked: false),
    ]
}
