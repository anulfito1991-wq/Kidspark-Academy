//
//  TapMatchView.swift
//  KidSpark Academy
//
//  Two-column pair-matching question.
//  options encodes pairs as "left::right" e.g. ["Dog::Woof", "Cat::Meow", "Fish::Blub"]
//  Left column displays in original order; right column is shuffled.
//  Children tap one item from each column to form a pair.
//  Correct pairs lock in green; wrong pairs flash red and deselect.
//  When all pairs are matched, onSubmit("matched") is called.
//

import SwiftUI

struct TapMatchView: View {
    let options: [String]         // "left::right" encoded pairs
    let isSubmitted: Bool
    let onSubmit: (String) -> Void

    // Parsed data
    private let leftItems: [String]
    private let pairMap: [String: String]   // left → right (ground truth)

    @State private var rightItems: [String] // shuffled right column
    @State private var selectedLeft: String? = nil
    @State private var matched: [String: String] = [:]   // left → right (confirmed matches)
    @State private var wrongFlash: String? = nil

    init(options: [String], isSubmitted: Bool, onSubmit: @escaping (String) -> Void) {
        self.options = options
        self.isSubmitted = isSubmitted
        self.onSubmit = onSubmit

        // Parse "left::right" pairs
        var lefts: [String] = []
        var map: [String: String] = [:]
        for opt in options {
            let parts = opt.components(separatedBy: "::")
            guard parts.count == 2 else { continue }
            let l = parts[0], r = parts[1]
            lefts.append(l)
            map[l] = r
        }
        leftItems = lefts
        pairMap = map
        _rightItems = State(initialValue: map.values.shuffled())
    }

    var body: some View {
        VStack(spacing: 16) {
            if !isSubmitted {
                Text("Tap one from each side to match them!")
                    .font(.caption.bold())
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }

            // Progress indicator
            let matchedCount = matched.count
            let total = leftItems.count
            HStack(spacing: 6) {
                ForEach(0..<total, id: \.self) { i in
                    Circle()
                        .fill(i < matchedCount ? Color.brandSuccess : Color(.systemGray5))
                        .frame(width: 8, height: 8)
                        .animation(.spring(response: 0.3), value: matchedCount)
                }
            }

            // Two-column grid
            HStack(alignment: .top, spacing: 12) {
                // Left column
                VStack(spacing: 10) {
                    ForEach(leftItems, id: \.self) { item in
                        matchCell(
                            text: item,
                            side: .left,
                            isMatched: matched[item] != nil,
                            isSelected: selectedLeft == item,
                            isWrong: wrongFlash == item
                        )
                    }
                }

                // Connector lines visual (just a subtle divider)
                VStack {
                    Spacer()
                    Rectangle()
                        .fill(Color(.systemGray4))
                        .frame(width: 1)
                    Spacer()
                }
                .frame(width: 1)

                // Right column (shuffled)
                VStack(spacing: 10) {
                    ForEach(rightItems, id: \.self) { item in
                        let isMatched = matched.values.contains(item)
                        matchCell(
                            text: item,
                            side: .right,
                            isMatched: isMatched,
                            isSelected: false,
                            isWrong: false
                        ) {
                            handleRightTap(item)
                        }
                    }
                }
            }
        }
    }

    // MARK: - Cell

    private enum Side { case left, right }

    @ViewBuilder
    private func matchCell(
        text: String,
        side: Side,
        isMatched: Bool,
        isSelected: Bool,
        isWrong: Bool,
        action: (() -> Void)? = nil
    ) -> some View {
        let resolvedAction = action ?? { handleLeftTap(text) }

        Button(action: isMatched ? {} : resolvedAction) {
            Text(text)
                .font(.subheadline.bold())
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .padding(.horizontal, 10)
                .background(cellBackground(isMatched: isMatched, isSelected: isSelected, isWrong: isWrong))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(cellBorder(isMatched: isMatched, isSelected: isSelected, isWrong: isWrong), lineWidth: 2)
                )
                .scaleEffect(isSelected ? 1.04 : (isWrong ? 0.96 : 1.0))
        }
        .buttonStyle(.plain)
        .disabled(isMatched)
        .animation(.spring(response: 0.25, dampingFraction: 0.6), value: isSelected)
        .animation(.spring(response: 0.2, dampingFraction: 0.5), value: isWrong)
    }

    // MARK: - Logic

    private func handleLeftTap(_ item: String) {
        guard !isSubmitted else { return }
        withAnimation(.spring(response: 0.25, dampingFraction: 0.6)) {
            selectedLeft = (selectedLeft == item) ? nil : item
        }
    }

    private func handleRightTap(_ rightItem: String) {
        guard !isSubmitted, let left = selectedLeft else { return }

        let isCorrect = pairMap[left] == rightItem

        if isCorrect {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                matched[left] = rightItem
                selectedLeft = nil
            }
            // Check completion
            if matched.count == leftItems.count {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                    onSubmit("matched")
                }
            }
        } else {
            // Wrong flash
            withAnimation(.spring(response: 0.18, dampingFraction: 0.4)) {
                wrongFlash = left
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.55) {
                withAnimation {
                    wrongFlash = nil
                    selectedLeft = nil
                }
            }
        }
    }

    // MARK: - Styling helpers

    private func cellBackground(isMatched: Bool, isSelected: Bool, isWrong: Bool) -> Color {
        if isMatched  { return Color.brandSuccess.opacity(0.15) }
        if isWrong    { return Color.red.opacity(0.12) }
        if isSelected { return Color.brandPrimary.opacity(0.12) }
        return Color(.systemBackground)
    }

    private func cellBorder(isMatched: Bool, isSelected: Bool, isWrong: Bool) -> Color {
        if isMatched  { return .brandSuccess.opacity(0.6) }
        if isWrong    { return .red.opacity(0.6) }
        if isSelected { return .brandPrimary }
        return Color(.systemGray5)
    }
}
