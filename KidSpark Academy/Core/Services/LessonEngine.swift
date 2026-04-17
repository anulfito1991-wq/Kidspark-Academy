//
//  LessonEngine.swift
//  KidSpark Academy
//
//  Manages the full lifecycle of an active lesson session.
//

import SwiftUI

@Observable
final class LessonEngine {

    // MARK: - Phase

    enum Phase: Equatable {
        case intro
        case question
        case feedback(isCorrect: Bool)
        case complete
    }

    // MARK: - State

    private(set) var lesson: Lesson
    private(set) var phase: Phase = .intro
    private(set) var currentIndex: Int = 0
    private(set) var correctCount: Int = 0
    private(set) var hintsUsed: Int = 0
    private(set) var selectedAnswer: String? = nil
    private(set) var xpEarned: Int = 0
    private(set) var sparksEarned: Int = 0
    private(set) var startTime: Date = Date()
    private(set) var usedHintOnCurrentQuestion: Bool = false

    var subscriptionTier: SubscriptionTier

    // MARK: - Computed

    var currentQuestion: Question? {
        guard currentIndex < lesson.questions.count else { return nil }
        return lesson.questions[currentIndex]
    }

    var progress: Double {
        guard !lesson.questions.isEmpty else { return 0 }
        return Double(currentIndex) / Double(lesson.questions.count)
    }

    var score: Double {
        guard !lesson.questions.isEmpty else { return 0 }
        return Double(correctCount) / Double(lesson.questions.count)
    }

    var isPerfect: Bool { score == 1.0 }

    var canUseHint: Bool {
        currentQuestion?.hint != nil &&
        !usedHintOnCurrentQuestion &&
        hintsUsed < subscriptionTier.dailyHintLimit
    }

    var result: LessonResult {
        LessonResult(
            lesson: lesson,
            score: score,
            xpEarned: xpEarned,
            sparksEarned: sparksEarned,
            hintsUsed: hintsUsed,
            completedInTime: elapsedSeconds < Double(lesson.questions.count) * 30,
            durationSeconds: Int(elapsedSeconds)
        )
    }

    private var elapsedSeconds: Double {
        Date().timeIntervalSince(startTime)
    }

    // MARK: - Init

    init(lesson: Lesson, tier: SubscriptionTier) {
        self.lesson = lesson
        self.subscriptionTier = tier
    }

    // MARK: - Actions

    func startLesson() {
        startTime = Date()
        phase = .question
    }

    func submitAnswer(_ answer: String) {
        guard phase == .question, let question = currentQuestion else { return }
        selectedAnswer = answer

        let isCorrect = answer.trimmingCharacters(in: .whitespaces)
            .lowercased() == question.correctAnswer.lowercased()

        if isCorrect {
            correctCount += 1
            let xp = XPProgress.xpFor(.firstAttemptCorrect) + question.xpBonus
            xpEarned += xp
            if !usedHintOnCurrentQuestion {
                xpEarned += XPProgress.xpFor(.hintNotUsed)
            }
        }

        phase = .feedback(isCorrect: isCorrect)
    }

    func advance() {
        let nextIndex = currentIndex + 1
        usedHintOnCurrentQuestion = false
        selectedAnswer = nil

        if nextIndex < lesson.questions.count {
            currentIndex = nextIndex
            phase = .question
        } else {
            finishLesson()
        }
    }

    func useHint() {
        guard canUseHint else { return }
        hintsUsed += 1
        usedHintOnCurrentQuestion = true
    }

    // MARK: - Private

    private func finishLesson() {
        xpEarned += XPProgress.xpFor(.completeLesson)
        if isPerfect { xpEarned += XPProgress.xpFor(.perfectScore) }

        let sparkMultiplier = subscriptionTier.sparkEarnMultiplier
        sparksEarned = XPProgress.sparksFor(.completeLesson, multiplier: sparkMultiplier)
        if isPerfect {
            sparksEarned += XPProgress.sparksFor(.perfectScore, multiplier: sparkMultiplier)
        }

        phase = .complete
    }
}
