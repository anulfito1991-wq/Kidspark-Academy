//
//  LessonSessionView.swift
//  KidSpark Academy
//

import SwiftUI
import AVFoundation

struct LessonSessionView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.dismiss) private var dismiss

    @State private var engine: LessonEngine
    @State private var voice  = VoiceService()
    @State private var fillInText: String = ""
    @State private var showHint: Bool = false

    init(lesson: Lesson, tier: SubscriptionTier) {
        _engine = State(initialValue: LessonEngine(lesson: lesson, tier: tier))
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.brandBackground.ignoresSafeArea()

                switch engine.phase {
                case .intro:
                    IntroView(lesson: engine.lesson) {
                        engine.startLesson()
                    }

                case .question:
                    questionView

                case .feedback(let isCorrect):
                    ZStack {
                        questionView
                        FeedbackOverlay(
                            isCorrect: isCorrect,
                            correctAnswer: engine.currentQuestion?.correctAnswer ?? "",
                            ageTier: engine.lesson.ageTier
                        ) {
                            withAnimation { engine.advance() }
                        }
                    }
                    .onAppear {
                        voice.speakFeedback(isCorrect: isCorrect, tier: engine.lesson.ageTier)
                    }

                case .complete:
                    LessonResultView(result: engine.result) {
                        applyResult()
                        dismiss()
                    }
                    .onAppear { voice.stopSpeaking() }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if engine.phase == .question {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Quit") { dismiss() }
                            .foregroundStyle(.secondary)
                    }
                    ToolbarItem(placement: .principal) {
                        SwiftUI.ProgressView(value: engine.progress)
                            .tint(.brandPrimary)
                            .frame(width: 160)
                    }
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Text("\(engine.xpEarned) XP")
                            .font(.caption.bold())
                            .foregroundStyle(.brandPrimary)
                    }
                }
            }
        }
    }

    // MARK: - Question View

    @ViewBuilder
    private var questionView: some View {
        if let question = engine.currentQuestion {
            ScrollView {
                VStack(spacing: 24) {
                    // Question counter
                    Text("Question \(engine.currentIndex + 1) of \(engine.lesson.questions.count)")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    // Prompt card
                    HStack(alignment: .top, spacing: 10) {
                        Text(question.prompt)
                            .font(.title3.bold())
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: .infinity)

                        // Read-aloud button (visible for all tiers, prominent for youngest)
                        Button {
                            voice.speak(question.prompt, tier: engine.lesson.ageTier)
                        } label: {
                            Image(systemName: voice.isSpeaking ? "speaker.wave.3.fill" : "speaker.wave.2.fill")
                                .font(.title3)
                                .foregroundStyle(voice.isSpeaking ? .brandPrimary : .secondary)
                                .symbolEffect(.variableColor, isActive: voice.isSpeaking)
                        }
                        .accessibilityLabel("Read question aloud")
                    }
                    .padding(20)
                    .background(Color(.systemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                    .shadow(color: .black.opacity(0.05), radius: 8)
                    .padding(.horizontal)
                    .autoRead(question.prompt, tier: engine.lesson.ageTier, voice: voice)

                    // Hint bubble
                    if showHint, let hint = question.hint {
                        HintBubble(text: hint)
                            .padding(.horizontal)
                            .transition(.scale.combined(with: .opacity))
                    }

                    // Answer area
                    answerArea(for: question)
                        .padding(.horizontal)

                    // Action bar
                    HStack(spacing: 16) {
                        // Hint button
                        if engine.canUseHint && !showHint {
                            Button {
                                engine.useHint()
                                withAnimation(.spring()) { showHint = true }
                            } label: {
                                Label("Hint", systemImage: "lightbulb.fill")
                                    .font(.subheadline.bold())
                                    .foregroundStyle(.brandSecondary)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 10)
                                    .background(Color.brandSecondary.opacity(0.15))
                                    .clipShape(Capsule())
                            }
                        }
                    }
                    .padding(.bottom, 32)
                }
                .padding(.top, 12)
            }
            .onChange(of: engine.currentIndex) { _, _ in
                showHint = false
                fillInText = ""
            }
        }
    }

    @ViewBuilder
    private func answerArea(for question: Question) -> some View {
        let isSubmitted = engine.selectedAnswer != nil
        let correct: String? = isSubmitted ? question.correctAnswer : nil

        switch question.questionType {
        case .multipleChoice:
            MultipleChoiceView(
                options: question.options ?? [],
                selectedAnswer: engine.selectedAnswer,
                correctAnswer: correct
            ) { answer in
                guard engine.selectedAnswer == nil else { return }
                engine.submitAnswer(answer)
            }

        case .trueFalse:
            TrueFalseView(
                selectedAnswer: engine.selectedAnswer,
                correctAnswer: correct
            ) { answer in
                guard engine.selectedAnswer == nil else { return }
                engine.submitAnswer(answer)
            }

        case .fillInTheBlank:
            FillInBlankView(
                text: $fillInText,
                isSubmitted: isSubmitted,
                isCorrect: isSubmitted ? (engine.selectedAnswer?.lowercased() == question.correctAnswer.lowercased()) : nil
            ) {
                engine.submitAnswer(fillInText)
            }

        case .dragAndDrop:
            DragDropSortView(
                options: question.options ?? [],
                isSubmitted: isSubmitted,
                correctAnswer: correct
            ) { answer in
                guard engine.selectedAnswer == nil else { return }
                engine.submitAnswer(answer)
            }

        case .tapToMatch:
            TapMatchView(
                options: question.options ?? [],
                isSubmitted: isSubmitted
            ) { answer in
                guard engine.selectedAnswer == nil else { return }
                engine.submitAnswer(answer)
            }

        default:
            MultipleChoiceView(
                options: question.options ?? [],
                selectedAnswer: engine.selectedAnswer,
                correctAnswer: correct
            ) { answer in
                guard engine.selectedAnswer == nil else { return }
                engine.submitAnswer(answer)
            }
        }
    }

    // MARK: - Apply Result to AppState

    private func applyResult() {
        appState.applyLessonResult(engine.result)
    }
}

// MARK: - Intro View

private struct IntroView: View {
    let lesson: Lesson
    let onStart: () -> Void

    @State private var voice = VoiceService()

    var color: Color { lesson.subject == .english ? .brandEnglish : .brandMath }

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            // Pip greeting
            PipMascotView(mood: .excited, size: 80)

            Image(systemName: lesson.subject.iconName)
                .font(.system(size: 60))
                .foregroundStyle(color)

            VStack(spacing: 8) {
                Text(lesson.title)
                    .font(.largeTitle.bold())
                    .multilineTextAlignment(.center)
                Text(lesson.ageTier.rawValue + " · " + lesson.ageTier.ageRange)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text("\(lesson.questions.count) questions · ~\(lesson.estimatedMinutes) min")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            KidButton(title: "Start Lesson!", color: color, icon: "play.fill", action: onStart)
                .padding(.horizontal, 40)
                .padding(.bottom, 40)
        }
        .background(Color.brandBackground.ignoresSafeArea())
        .onAppear {
            // Announce the lesson for Spark Starters (youngest tier)
            if lesson.ageTier == .sparkStarters {
                voice.speak("Let's learn about \(lesson.title)! Get ready!", tier: lesson.ageTier)
            }
        }
    }
}

// MARK: - Feedback Overlay

private struct FeedbackOverlay: View {
    let isCorrect: Bool
    let correctAnswer: String
    let ageTier: AgeTier
    let onContinue: () -> Void

    var body: some View {
        VStack {
            Spacer()
            VStack(spacing: 14) {
                // Pip reaction
                PipMascotView(
                    mood: isCorrect ? .happy : .oops,
                    showSpeech: ageTier == .sparkStarters,
                    size: 60
                )

                HStack(spacing: 10) {
                    Image(systemName: isCorrect ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .font(.title)
                        .foregroundStyle(isCorrect ? .brandSuccess : .red)
                    Text(isCorrect ? "Correct! 🎉" : "Not quite!")
                        .font(.title2.bold())
                }

                if !isCorrect {
                    Text("Answer: \(correctAnswer)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                KidButton(
                    title: "Continue",
                    color: isCorrect ? .brandSuccess : .brandPrimary,
                    icon: "arrow.right",
                    action: onContinue
                )
                .padding(.horizontal, 24)
            }
            .padding(28)
            .background(Color(.systemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 24))
            .shadow(color: .black.opacity(0.12), radius: 20)
            .padding(20)
        }
        .background(Color.black.opacity(0.2).ignoresSafeArea())
        .transition(.move(edge: .bottom).combined(with: .opacity))
    }
}

// MARK: - Hint Bubble

private struct HintBubble: View {
    let text: String
    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "lightbulb.fill")
                .foregroundStyle(.brandSecondary)
            Text(text)
                .font(.subheadline)
                .foregroundStyle(.primary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.brandSecondary.opacity(0.12))
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay {
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.brandSecondary.opacity(0.4), lineWidth: 1)
        }
    }
}
