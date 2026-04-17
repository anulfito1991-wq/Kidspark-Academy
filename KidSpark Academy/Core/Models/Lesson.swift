//
//  Lesson.swift
//  KidSpark Academy
//

import Foundation

enum Subject: String, Codable, CaseIterable {
    case english = "English"
    case math    = "Math"

    var iconName: String {
        switch self {
        case .english: return "book.fill"
        case .math:    return "plus.forwardslash.minus"
        }
    }
}

enum AgeTier: String, Codable, CaseIterable {
    case sparkStarters  = "Spark Starters"    // 4–6
    case juniorLearners = "Junior Learners"   // 7–9
    case academyScholars = "Academy Scholars" // 10–13

    var ageRange: String {
        switch self {
        case .sparkStarters:   return "Ages 4–6"
        case .juniorLearners:  return "Ages 7–9"
        case .academyScholars: return "Ages 10–13"
        }
    }

    static func tierFor(age: Int) -> AgeTier {
        switch age {
        case 4...6:  return .sparkStarters
        case 7...9:  return .juniorLearners
        default:     return .academyScholars
        }
    }
}

enum QuestionType: String, Codable {
    case multipleChoice
    case trueFalse
    case fillInTheBlank
    case voiceAnswer
    case dragAndDrop
    case tapToMatch      // Two-column pair-matching; options encode "left::right" pairs
}

struct Question: Identifiable, Codable {
    let id: UUID
    let prompt: String
    let questionType: QuestionType
    let options: [String]?          // For multiple choice
    let correctAnswer: String
    let hint: String?
    let xpBonus: Int

    init(
        id: UUID = UUID(),
        prompt: String,
        questionType: QuestionType,
        options: [String]? = nil,
        correctAnswer: String,
        hint: String? = nil,
        xpBonus: Int = 0
    ) {
        self.id = id
        self.prompt = prompt
        self.questionType = questionType
        self.options = options
        self.correctAnswer = correctAnswer
        self.hint = hint
        self.xpBonus = xpBonus
    }
}

struct Lesson: Identifiable, Codable {
    let id: UUID
    let title: String
    let subject: Subject
    let ageTier: AgeTier
    let questions: [Question]
    let estimatedMinutes: Int
    var isCompleted: Bool
    var lastScore: Double?          // 0.0 – 1.0
    var completedDate: Date?

    init(
        id: UUID = UUID(),
        title: String,
        subject: Subject,
        ageTier: AgeTier,
        questions: [Question],
        estimatedMinutes: Int = 5,
        isCompleted: Bool = false,
        lastScore: Double? = nil,
        completedDate: Date? = nil
    ) {
        self.id = id
        self.title = title
        self.subject = subject
        self.ageTier = ageTier
        self.questions = questions
        self.estimatedMinutes = estimatedMinutes
        self.isCompleted = isCompleted
        self.lastScore = lastScore
        self.completedDate = completedDate
    }
}

struct LessonResult {
    let lesson: Lesson
    let score: Double               // 0.0 – 1.0
    let xpEarned: Int
    let sparksEarned: Int
    let hintsUsed: Int
    let completedInTime: Bool
    let durationSeconds: Int        // actual wall-clock time of the session
    var isPerfect: Bool { score == 1.0 }
}
