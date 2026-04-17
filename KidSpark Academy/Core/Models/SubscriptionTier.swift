//
//  SubscriptionTier.swift
//  KidSpark Academy
//

import Foundation

enum SubscriptionTier: String, Codable {
    case free       = "free"
    case personal   = "personal"
    case family     = "family"
    case school     = "school"

    var displayName: String {
        switch self {
        case .free:     return "Spark Starter"
        case .personal: return "KidSpark Personal"
        case .family:   return "KidSpark Family"
        case .school:   return "KidSpark School"
        }
    }

    var maxChildProfiles: Int {
        switch self {
        case .free:     return 1
        case .personal: return 1
        case .family:   return 4
        case .school:   return 999
        }
    }

    var dailyLessonLimit: Int {
        switch self {
        case .free:     return 3
        case .personal, .family, .school: return Int.max
        }
    }

    var dailyHintLimit: Int {
        switch self {
        case .free:     return 3
        case .personal, .family, .school: return Int.max
        }
    }

    var sparkEarnMultiplier: Double {
        switch self {
        case .free:     return 1.0
        case .personal, .family, .school: return 2.0
        }
    }

    var isPremium: Bool {
        return self != .free
    }
}
