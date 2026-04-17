//
//  MultipleChoiceView.swift
//  KidSpark Academy
//

import SwiftUI

struct MultipleChoiceView: View {
    let options: [String]
    let selectedAnswer: String?
    let correctAnswer: String?     // nil while unanswered, revealed after submit
    let onSelect: (String) -> Void

    var body: some View {
        VStack(spacing: 14) {
            ForEach(options, id: \.self) { option in
                OptionButton(
                    text: option,
                    state: buttonState(for: option),
                    onTap: { onSelect(option) }
                )
            }
        }
    }

    private func buttonState(for option: String) -> OptionButton.State {
        guard let selected = selectedAnswer else { return .idle }
        if let correct = correctAnswer {
            if option == correct { return .correct }
            if option == selected && option != correct { return .wrong }
        } else {
            if option == selected { return .selected }
        }
        return .idle
    }
}

// MARK: - Option Button

struct OptionButton: View {
    enum State { case idle, selected, correct, wrong }

    let text: String
    let state: State
    let onTap: () -> Void

    private var bgColor: Color {
        switch state {
        case .idle:     return Color(.systemBackground)
        case .selected: return .brandPrimary.opacity(0.15)
        case .correct:  return .brandSuccess.opacity(0.2)
        case .wrong:    return .red.opacity(0.15)
        }
    }

    private var borderColor: Color {
        switch state {
        case .idle:     return Color(.systemGray4)
        case .selected: return .brandPrimary
        case .correct:  return .brandSuccess
        case .wrong:    return .red
        }
    }

    private var icon: String? {
        switch state {
        case .correct:  return "checkmark.circle.fill"
        case .wrong:    return "xmark.circle.fill"
        default:        return nil
        }
    }

    var body: some View {
        Button(action: onTap) {
            HStack {
                Text(text)
                    .font(.body.weight(.medium))
                    .multilineTextAlignment(.leading)
                    .foregroundStyle(.primary)
                Spacer()
                if let icon {
                    Image(systemName: icon)
                        .foregroundStyle(state == .correct ? .brandSuccess : .red)
                        .font(.title3)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 18)
            .background(bgColor)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay {
                RoundedRectangle(cornerRadius: 16)
                    .stroke(borderColor, lineWidth: 2)
            }
        }
        .buttonStyle(.plain)
        .disabled(state == .correct || state == .wrong)
        .animation(.spring(duration: 0.25), value: state)
        .accessibilityLabel(accessibilityLabel)
        .accessibilityHint(state == .idle ? "Double tap to select this answer" : "")
        .accessibilityAddTraits(state == .correct || state == .selected ? .isSelected : [])
        .minTapTarget()
    }

    private var accessibilityLabel: String {
        switch state {
        case .correct:  return "\(text). Correct answer"
        case .wrong:    return "\(text). Incorrect"
        case .selected: return "\(text). Selected"
        case .idle:     return text
        }
    }
}
