//
//  TrueFalseView.swift
//  KidSpark Academy
//

import SwiftUI

struct TrueFalseView: View {
    let selectedAnswer: String?
    let correctAnswer: String?
    let onSelect: (String) -> Void

    var body: some View {
        HStack(spacing: 20) {
            TFButton(
                label: "True",
                emoji: "✅",
                color: .brandSuccess,
                state: buttonState(for: "True"),
                onTap: { onSelect("True") }
            )
            TFButton(
                label: "False",
                emoji: "❌",
                color: .red,
                state: buttonState(for: "False"),
                onTap: { onSelect("False") }
            )
        }
    }

    private func buttonState(for value: String) -> TFButton.State {
        guard let selected = selectedAnswer else { return .idle }
        if let correct = correctAnswer {
            if value == correct { return .correct }
            if value == selected && value != correct { return .wrong }
        } else {
            if value == selected { return .selected }
        }
        return .idle
    }
}

private struct TFButton: View {
    enum State { case idle, selected, correct, wrong }

    let label: String
    let emoji: String
    let color: Color
    let state: State
    let onTap: () -> Void

    private var bgColor: Color {
        switch state {
        case .idle:     return Color(.systemBackground)
        case .selected: return color.opacity(0.15)
        case .correct:  return color.opacity(0.25)
        case .wrong:    return Color.red.opacity(0.15)
        }
    }

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 10) {
                Text(emoji)
                    .font(.system(size: 44))
                Text(label)
                    .font(.title3.bold())
                    .foregroundStyle(state == .idle ? .primary : color)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 28)
            .background(bgColor)
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .overlay {
                RoundedRectangle(cornerRadius: 20)
                    .stroke(state == .idle ? Color(.systemGray4) : color, lineWidth: 2)
            }
        }
        .buttonStyle(.plain)
        .disabled(state == .correct || state == .wrong)
        .animation(.spring(duration: 0.25), value: state)
        .accessibilityLabel(a11yLabel)
        .accessibilityHint(state == .idle ? "Double tap to answer \(label)" : "")
        .minTapTarget()
    }

    private var a11yLabel: String {
        switch state {
        case .correct:  return "\(label). Correct!"
        case .wrong:    return "\(label). Incorrect"
        default:        return label
        }
    }
}
