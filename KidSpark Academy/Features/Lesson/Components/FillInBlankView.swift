//
//  FillInBlankView.swift
//  KidSpark Academy
//

import SwiftUI

struct FillInBlankView: View {
    @Binding var text: String
    let isSubmitted: Bool
    let isCorrect: Bool?
    let onSubmit: () -> Void

    @FocusState private var isFocused: Bool

    private var borderColor: Color {
        guard let correct = isCorrect else { return isFocused ? .brandPrimary : Color(.systemGray4) }
        return correct ? .brandSuccess : .red
    }

    private var feedbackIcon: String? {
        guard let correct = isCorrect else { return nil }
        return correct ? "checkmark.circle.fill" : "xmark.circle.fill"
    }

    var body: some View {
        VStack(spacing: 16) {
            HStack(spacing: 12) {
                TextField("Type your answer...", text: $text)
                    .font(.title3)
                    .multilineTextAlignment(.center)
                    .disabled(isSubmitted)
                    .focused($isFocused)
                    .onSubmit { if !isSubmitted { onSubmit() } }

                if let icon = feedbackIcon {
                    Image(systemName: icon)
                        .font(.title2)
                        .foregroundStyle(isCorrect == true ? .brandSuccess : .red)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 18)
            .background(Color(.systemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay {
                RoundedRectangle(cornerRadius: 16)
                    .stroke(borderColor, lineWidth: 2)
            }
            .animation(.spring(duration: 0.25), value: isCorrect)

            if !isSubmitted {
                KidButton(title: "Check Answer", color: text.isEmpty ? .gray : .brandPrimary) {
                    onSubmit()
                }
                .disabled(text.isEmpty)
            }
        }
        .onAppear { isFocused = true }
    }
}
