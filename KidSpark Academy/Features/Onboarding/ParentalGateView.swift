//
//  ParentalGateView.swift
//  KidSpark Academy
//

import SwiftUI

/// Parental gate presented before any purchase or sensitive action.
/// Uses a simple arithmetic challenge suitable for adults but not young children.
struct ParentalGateView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.dismiss) private var dismiss

    @State private var question: GateQuestion = GateQuestion.random()
    @State private var userAnswer: String = ""
    @State private var showError: Bool = false
    @State private var attempts: Int = 0

    var body: some View {
        NavigationStack {
            VStack(spacing: 32) {
                Image(systemName: "lock.shield.fill")
                    .font(.system(size: 60))
                    .foregroundStyle(.brandPrimary)
                    .padding(.top, 24)

                Text("Parent Check")
                    .font(.title.bold())

                Text("Please answer this to continue:")
                    .foregroundStyle(.secondary)

                Text(question.prompt)
                    .font(.title2.bold())
                    .padding()
                    .background(Color(.systemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 16))

                TextField("Your answer", text: $userAnswer)
                    .keyboardType(.numberPad)
                    .textFieldStyle(.roundedBorder)
                    .font(.title2)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 60)

                if showError {
                    Text("Incorrect. Please try again.")
                        .foregroundStyle(.red)
                        .font(.subheadline)
                }

                KidButton(title: "Confirm", color: .brandPrimary) {
                    checkAnswer()
                }
                .padding(.horizontal, 40)

                Spacer()
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .background(Color.brandBackground.ignoresSafeArea())
        }
    }

    private func checkAnswer() {
        guard let answer = Int(userAnswer.trimmingCharacters(in: .whitespaces)) else {
            showError = true
            return
        }
        if answer == question.answer {
            appState.parentalGatePassed()
            dismiss()
        } else {
            showError = true
            attempts += 1
            userAnswer = ""
            // Refresh question after 2 failed attempts
            if attempts >= 2 {
                question = GateQuestion.random()
                attempts = 0
            }
        }
    }
}

// MARK: - Gate Question Generator

private struct GateQuestion {
    let prompt: String
    let answer: Int

    static func random() -> GateQuestion {
        let a = Int.random(in: 12...99)
        let b = Int.random(in: 12...99)
        let op = Int.random(in: 0...1)
        if op == 0 {
            return GateQuestion(prompt: "What is \(a) + \(b)?", answer: a + b)
        } else {
            let big = max(a, b); let small = min(a, b)
            return GateQuestion(prompt: "What is \(big) − \(small)?", answer: big - small)
        }
    }
}
