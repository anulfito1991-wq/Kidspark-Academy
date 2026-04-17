//
//  MathModuleView.swift
//  KidSpark Academy
//

import SwiftUI

struct MathModuleView: View {
    @Environment(AppState.self) private var appState
    @State private var selectedLesson: Lesson? = nil

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    Text("Choose a lesson to begin")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal)

                    ForEach(mathTopics) { topic in
                        TopicRow(
                            topic: topic,
                            color: .brandMath,
                            onFullLesson: {
                                guard appState.canStartLesson() else {
                                    // Kids Category: parental gate before paywall.
                                    appState.requestParentalGate {
                                        appState.showPaywall = true
                                    }
                                    return
                                }
                                let tier = appState.activeChildProfile?.ageTier ?? .juniorLearners
                                selectedLesson = LessonService.shared.lesson(for: topic, tier: tier, subject: .math)
                            },
                            onMicroLesson: {
                                guard appState.canStartLesson() else {
                                    // Kids Category: parental gate before paywall.
                                    appState.requestParentalGate {
                                        appState.showPaywall = true
                                    }
                                    return
                                }
                                let tier = appState.activeChildProfile?.ageTier ?? .juniorLearners
                                selectedLesson = LessonService.shared.microLesson(for: topic, tier: tier, subject: .math)
                            }
                        )
                        .padding(.horizontal)
                    }
                }
                .padding(.top)
            }
            .navigationTitle("Math")
            .background(Color.brandBackground.ignoresSafeArea())
            .fullScreenCover(item: $selectedLesson) { lesson in
                LessonSessionView(lesson: lesson, tier: appState.subscriptionTier)
                    .environment(appState)
            }
        }
    }

    private var mathTopics: [LessonTopic] {
        let tier = appState.activeChildProfile?.ageTier ?? .juniorLearners
        return LessonTopic.mathTopics(for: tier)
    }
}

// MARK: - Topic Row (full lesson + micro-lesson Quick button)

private struct TopicRow: View {
    let topic: LessonTopic
    let color: Color
    let onFullLesson: () -> Void
    let onMicroLesson: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Button(action: onFullLesson) {
                TopicCardView(topic: topic, color: color)
            }
            .buttonStyle(.plain)

            Button(action: onMicroLesson) {
                VStack(spacing: 4) {
                    Image(systemName: "bolt.fill")
                        .font(.headline)
                    Text("Quick")
                        .font(.caption2.bold())
                }
                .foregroundStyle(.white)
                .frame(width: 56, height: 56)
                .background(color.opacity(0.75))
                .clipShape(RoundedRectangle(cornerRadius: 14))
            }
            .accessibilityLabel("Quick 3-question \(topic.title) lesson")
            .accessibilityHint("Starts a short micro-lesson with 3 questions")
        }
    }
}
