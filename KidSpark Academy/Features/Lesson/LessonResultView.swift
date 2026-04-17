//
//  LessonResultView.swift
//  KidSpark Academy
//

import SwiftUI

struct LessonResultView: View {
    let result: LessonResult
    let onDone: () -> Void

    @State private var showConfetti = false
    @State private var xpAnimated: Int = 0

    private var scorePercent: Int { Int(result.score * 100) }
    private var grade: (label: String, color: Color) {
        switch scorePercent {
        case 100:       return ("Perfect! 🌟", .brandSecondary)
        case 80...:     return ("Great Job! 🎉", .brandSuccess)
        case 60...:     return ("Good Work! 👍", .brandPrimary)
        default:        return ("Keep Trying! 💪", .orange)
        }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 28) {
                Spacer(minLength: 20)

                // Score circle
                ScoreCircleView(score: result.score, grade: grade)

                // XP + Sparks earned
                EarnedRow(xp: result.xpEarned, sparks: result.sparksEarned)

                // Stats breakdown
                StatsBreakdown(result: result)

                // CTA
                KidButton(title: "Back to Lessons", color: .brandPrimary, action: onDone)
                    .padding(.horizontal, 32)
                    .padding(.bottom, 40)
            }
            .padding(.top)
        }
        .background(Color.brandBackground.ignoresSafeArea())
        .onAppear {
            if result.isPerfect { showConfetti = true }
        }
    }
}

// MARK: - Score Circle

private struct ScoreCircleView: View {
    let score: Double
    let grade: (label: String, color: Color)

    @State private var animated: Bool = false

    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .stroke(Color(.systemGray5), lineWidth: 14)
                    .frame(width: 150, height: 150)

                Circle()
                    .trim(from: 0, to: animated ? score : 0)
                    .stroke(
                        LinearGradient(colors: [grade.color, grade.color.opacity(0.6)],
                                       startPoint: .topLeading, endPoint: .bottomTrailing),
                        style: StrokeStyle(lineWidth: 14, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .frame(width: 150, height: 150)
                    .animation(.spring(duration: 1.0), value: animated)

                VStack(spacing: 2) {
                    Text("\(Int(score * 100))%")
                        .font(.system(size: 34, weight: .bold, design: .rounded))
                    Text("Score")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Text(grade.label)
                .font(.title2.bold())
                .foregroundStyle(grade.color)
        }
        .onAppear { animated = true }
    }
}

// MARK: - Earned Row

private struct EarnedRow: View {
    let xp: Int
    let sparks: Int

    var body: some View {
        HStack(spacing: 20) {
            EarnedBadge(icon: "bolt.fill", value: "+\(xp)", label: "XP Earned", color: .brandPrimary)
            EarnedBadge(icon: "bolt.circle.fill", value: "+\(sparks)", label: "Sparks", color: .brandSecondary)
        }
        .padding(.horizontal, 32)
    }
}

private struct EarnedBadge: View {
    let icon: String
    let value: String
    let label: String
    let color: Color

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)
            Text(value)
                .font(.title3.bold())
                .foregroundStyle(color)
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(color.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

// MARK: - Stats Breakdown

private struct StatsBreakdown: View {
    let result: LessonResult

    private var totalQuestions: Int { result.lesson.questions.count }
    private var correct: Int { Int(result.score * Double(totalQuestions)) }
    private var durationLabel: String {
        result.durationSeconds >= 60
            ? "\(result.durationSeconds / 60) min \(result.durationSeconds % 60) sec"
            : "\(result.durationSeconds) sec"
    }

    var body: some View {
        VStack(spacing: 0) {
            StatRow(label: "Correct Answers",  value: "\(correct) / \(totalQuestions)")
            Divider().padding(.horizontal)
            StatRow(label: "Hints Used",       value: "\(result.hintsUsed)")
            Divider().padding(.horizontal)
            StatRow(label: "Time",             value: durationLabel)
            Divider().padding(.horizontal)
            StatRow(label: "Speed Bonus",      value: result.completedInTime ? "Yes ⚡" : "No")
        }
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.05), radius: 6)
        .padding(.horizontal, 32)
    }
}

private struct StatRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .font(.subheadline.bold())
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
    }
}
