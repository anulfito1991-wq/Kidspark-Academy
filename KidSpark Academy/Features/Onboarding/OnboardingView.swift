//
//  OnboardingView.swift
//  KidSpark Academy
//

import SwiftUI

struct OnboardingView: View {
    @Environment(AppState.self) private var appState

    @State private var step: OnboardingStep = .welcome
    @State private var childName: String = ""
    @State private var childAge: Int = 7
    @State private var placementResult: PlacementLevel = .developing

    enum OnboardingStep {
        case welcome
        case createProfile
        case placement        // Diagnostic quiz
        case parentalConsent
        case allSet
    }

    var body: some View {
        NavigationStack {
            switch step {
            case .welcome:
                WelcomeStepView { step = .createProfile }
            case .createProfile:
                CreateProfileStepView(name: $childName, age: $childAge) {
                    step = .placement
                }
            case .placement:
                PlacementStepView(age: childAge) { level in
                    placementResult = level
                    step = .parentalConsent
                }
            case .parentalConsent:
                ParentalConsentStepView {
                    step = .allSet
                }
            case .allSet:
                AllSetStepView(placementLevel: placementResult) {
                    var profile = ChildProfile(displayName: childName, age: childAge)
                    profile.placementLevel = placementResult
                    appState.addProfile(profile)
                    appState.isOnboarded = true
                }
            }
        }
    }
}

// MARK: - Welcome Step

private struct WelcomeStepView: View {
    let onContinue: () -> Void

    var body: some View {
        VStack(spacing: 32) {
            Spacer()

            PipMascotView(mood: .excited, size: 90)

            VStack(spacing: 12) {
                Text("KidSpark Academy")
                    .font(.largeTitle.bold())
                Text("Learn. Play. Grow.")
                    .font(.title3)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            KidButton(title: "Let's Go!", color: .brandPrimary, icon: "sparkles", action: onContinue)
                .padding(.horizontal, 32)
                .padding(.bottom, 40)
        }
        .background(Color.brandBackground.ignoresSafeArea())
    }
}

// MARK: - Create Profile Step

private struct CreateProfileStepView: View {
    @Binding var name: String
    @Binding var age: Int
    let onContinue: () -> Void

    var body: some View {
        VStack(spacing: 28) {
            Text("Who's Learning Today?")
                .font(.title.bold())
                .padding(.top, 40)

            TextField("Child's first name", text: $name)
                .textFieldStyle(.roundedBorder)
                .font(.title3)
                .padding(.horizontal, 32)

            VStack(spacing: 8) {
                Text("Age: \(age)")
                    .font(.headline)
                Stepper("", value: $age,
                        in: AppConstants.App.minAge...AppConstants.App.maxAge)
                    .labelsHidden()
            }

            Text(AgeTier.tierFor(age: age).rawValue + " — " + AgeTier.tierFor(age: age).ageRange)
                .font(.subheadline)
                .foregroundStyle(.brandPrimary)
                .padding(.vertical, 8)
                .padding(.horizontal, 20)
                .background(Color.brandPrimary.opacity(0.1))
                .clipShape(Capsule())

            Spacer()

            KidButton(title: "Next", color: .brandPrimary, icon: "arrow.right") {
                if !name.trimmingCharacters(in: .whitespaces).isEmpty {
                    onContinue()
                }
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 40)
        }
        .background(Color.brandBackground.ignoresSafeArea())
    }
}

// MARK: - Placement Step

/// A short 6-question quiz that gauges a child's current level.
/// Purely fun — framed as a warm-up game, not a test.
private struct PlacementStepView: View {
    let age: Int
    let onComplete: (PlacementLevel) -> Void

    @State private var currentIndex: Int = 0
    @State private var correctCount: Int = 0
    @State private var selectedAnswer: String? = nil
    @State private var showFeedback: Bool = false

    private var questions: [PlacementQuestion] { placementQuestions(age: age) }
    private var current: PlacementQuestion? {
        currentIndex < questions.count ? questions[currentIndex] : nil
    }

    var body: some View {
        VStack(spacing: 28) {
            VStack(spacing: 6) {
                PipMascotView(mood: showFeedback ? (selectedAnswer == current?.answer ? .happy : .oops) : .waiting,
                              showSpeech: false, size: 56)

                Text("Quick Warm-Up!")
                    .font(.title2.bold())
                Text("Let's see what \(age)-year-old things you know 🌟")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.top, 32)

            // Progress dots
            HStack(spacing: 8) {
                ForEach(0..<questions.count, id: \.self) { i in
                    Circle()
                        .fill(i < currentIndex ? Color.brandPrimary : (i == currentIndex ? Color.brandPrimary.opacity(0.4) : Color(.systemGray5)))
                        .frame(width: 10, height: 10)
                }
            }

            if let q = current {
                VStack(spacing: 20) {
                    // Question card
                    Text(q.prompt)
                        .font(.title3.bold())
                        .multilineTextAlignment(.center)
                        .padding(20)
                        .frame(maxWidth: .infinity)
                        .background(Color(.systemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 18))
                        .shadow(color: .black.opacity(0.06), radius: 6)
                        .padding(.horizontal)

                    // Answer options
                    VStack(spacing: 10) {
                        ForEach(q.options, id: \.self) { option in
                            Button {
                                guard selectedAnswer == nil else { return }
                                selectedAnswer = option
                                showFeedback = true
                                if option == q.answer { correctCount += 1 }

                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) {
                                    advance()
                                }
                            } label: {
                                HStack {
                                    if let sel = selectedAnswer {
                                        Image(systemName: sel == option
                                              ? (option == q.answer ? "checkmark.circle.fill" : "xmark.circle.fill")
                                              : (option == q.answer && showFeedback ? "checkmark.circle.fill" : "circle"))
                                            .foregroundStyle(
                                                sel == option
                                                    ? (option == q.answer ? Color.brandSuccess : .red)
                                                    : (option == q.answer ? Color.brandSuccess : Color(.systemGray4))
                                            )
                                    }
                                    Text(option)
                                        .font(.subheadline.bold())
                                    Spacer()
                                }
                                .padding()
                                .background(optionBackground(option: option, selected: selectedAnswer, correct: q.answer))
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                                .overlay(RoundedRectangle(cornerRadius: 14)
                                    .stroke(optionBorder(option: option, selected: selectedAnswer, correct: q.answer), lineWidth: 2))
                            }
                            .buttonStyle(.plain)
                            .disabled(selectedAnswer != nil)
                        }
                    }
                    .padding(.horizontal)
                }
            }

            Spacer()
        }
        .background(Color.brandBackground.ignoresSafeArea())
    }

    private func advance() {
        showFeedback = false
        selectedAnswer = nil
        if currentIndex + 1 >= questions.count {
            finishPlacement()
        } else {
            withAnimation { currentIndex += 1 }
        }
    }

    private func finishPlacement() {
        let level: PlacementLevel
        switch correctCount {
        case 5...6: level = .advanced
        case 3...4: level = .developing
        default:    level = .beginning
        }
        onComplete(level)
    }

    private func optionBackground(option: String, selected: String?, correct: String) -> Color {
        guard let sel = selected else { return Color(.systemBackground) }
        if option == sel && option == correct { return Color.brandSuccess.opacity(0.12) }
        if option == sel && option != correct { return Color.red.opacity(0.10) }
        if option == correct               { return Color.brandSuccess.opacity(0.08) }
        return Color(.systemBackground)
    }

    private func optionBorder(option: String, selected: String?, correct: String) -> Color {
        guard let sel = selected else { return Color(.systemGray5) }
        if option == sel && option == correct { return .brandSuccess }
        if option == sel && option != correct { return .red }
        if option == correct               { return .brandSuccess.opacity(0.5) }
        return Color(.systemGray5)
    }
}

// MARK: - Placement Questions

private struct PlacementQuestion {
    let prompt: String
    let options: [String]
    let answer: String
}

private func placementQuestions(age: Int) -> [PlacementQuestion] {
    // 6 questions: 3 English, 3 Math — calibrated for ages 4–13
    if age <= 6 {
        return [
            PlacementQuestion(prompt: "Which letter comes first? 🔤",
                              options: ["B", "A", "D", "C"], answer: "A"),
            PlacementQuestion(prompt: "What is 1 + 1? 🍎🍎",
                              options: ["1", "3", "2", "4"], answer: "2"),
            PlacementQuestion(prompt: "Which word rhymes with 'cat'? 🐱",
                              options: ["Dog", "Hat", "Cup", "Bed"], answer: "Hat"),
            PlacementQuestion(prompt: "How many fingers on one hand? ✋",
                              options: ["4", "6", "3", "5"], answer: "5"),
            PlacementQuestion(prompt: "Pick the BIGGEST number:",
                              options: ["2", "7", "4", "1"], answer: "7"),
            PlacementQuestion(prompt: "What sound does 'B' make? 🔊",
                              options: ["Sss", "Buh", "Mmm", "Fff"], answer: "Buh"),
        ]
    } else if age <= 9 {
        return [
            PlacementQuestion(prompt: "What is 6 × 4? 🧮",
                              options: ["20", "24", "18", "28"], answer: "24"),
            PlacementQuestion(prompt: "Which word is spelled correctly?",
                              options: ["Freind", "Recieve", "Friend", "Beleive"], answer: "Friend"),
            PlacementQuestion(prompt: "What is 50 ÷ 5? ➗",
                              options: ["9", "10", "8", "11"], answer: "10"),
            PlacementQuestion(prompt: "'Fast' means the opposite of…",
                              options: ["Quick", "Slow", "Big", "Loud"], answer: "Slow"),
            PlacementQuestion(prompt: "What is 7 × 8? 🌟",
                              options: ["54", "56", "48", "63"], answer: "56"),
            PlacementQuestion(prompt: "Which sentence is correct?",
                              options: ["He run fast", "She goes school", "They are happy", "I goed home"], answer: "They are happy"),
        ]
    } else {
        return [
            PlacementQuestion(prompt: "What is 15% of 200? 📊",
                              options: ["25", "30", "20", "35"], answer: "30"),
            PlacementQuestion(prompt: "Which word is a synonym for 'enormous'?",
                              options: ["Tiny", "Gigantic", "Swift", "Dull"], answer: "Gigantic"),
            PlacementQuestion(prompt: "What is the area of a rectangle 8 × 5? 📐",
                              options: ["26", "40", "30", "45"], answer: "40"),
            PlacementQuestion(prompt: "What is a 'simile'?",
                              options: ["A type of poem", "A comparison using 'like' or 'as'", "A math operation", "A punctuation mark"], answer: "A comparison using 'like' or 'as'"),
            PlacementQuestion(prompt: "Solve: 3x = 27. What is x? 🔢",
                              options: ["7", "8", "9", "10"], answer: "9"),
            PlacementQuestion(prompt: "Which is a compound sentence?",
                              options: ["She ran.", "He ate and slept.", "Running fast.", "The blue sky."], answer: "He ate and slept."),
        ]
    }
}

// MARK: - Parental Consent Step

private struct ParentalConsentStepView: View {
    let onContinue: () -> Void
    @State private var agreed = false

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                Image(systemName: "lock.shield.fill")
                    .font(.system(size: 60))
                    .foregroundStyle(.brandPrimary)
                    .padding(.top, 40)

                Text("Parent / Guardian")
                    .font(.title.bold())

                Text("KidSpark Academy is designed for children ages 4–13. Please review our privacy practices:")
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal)

                VStack(alignment: .leading, spacing: 12) {
                    PrivacyBullet(icon: "hand.raised.fill",  text: "No ads of any kind")
                    PrivacyBullet(icon: "eye.slash.fill",    text: "No behavioral tracking or profiling")
                    PrivacyBullet(icon: "person.badge.shield.checkmark", text: "No personal data shared with third parties")
                    PrivacyBullet(icon: "iphone",            text: "All data stays on this device")
                    PrivacyBullet(icon: "trash.fill",        text: "Delete all data at any time")
                }
                .padding()
                .background(Color(.systemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .padding(.horizontal)

                Toggle("I am a parent or guardian and I agree", isOn: $agreed)
                    .padding(.horizontal, 32)
                    .tint(.brandPrimary)

                KidButton(title: "I Agree", color: agreed ? .brandPrimary : .gray) {
                    if agreed { onContinue() }
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 40)
                .disabled(!agreed)
            }
        }
        .background(Color.brandBackground.ignoresSafeArea())
    }
}

private struct PrivacyBullet: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(.brandPrimary)
                .frame(width: 24)
            Text(text)
                .font(.subheadline)
        }
    }
}

// MARK: - All Set Step

private struct AllSetStepView: View {
    let placementLevel: PlacementLevel
    let onFinish: () -> Void

    var body: some View {
        VStack(spacing: 28) {
            Spacer()

            PipMascotView(mood: .celebrate, size: 90)

            VStack(spacing: 10) {
                Text("You're all set!")
                    .font(.largeTitle.bold())
                Text("Time to spark some learning 🚀")
                    .font(.title3)
                    .foregroundStyle(.secondary)

                // Placement result pill
                HStack(spacing: 6) {
                    Image(systemName: placementLevel.icon)
                    Text(placementLevel.label)
                        .font(.subheadline.bold())
                }
                .foregroundStyle(.brandPrimary)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(Color.brandPrimary.opacity(0.12))
                .clipShape(Capsule())
            }

            Spacer()

            KidButton(title: "Start Learning!", color: .brandPrimary, icon: "sparkles", action: onFinish)
                .padding(.horizontal, 32)
                .padding(.bottom, 40)
        }
        .background(Color.brandBackground.ignoresSafeArea())
    }
}
