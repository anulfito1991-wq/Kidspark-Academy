//
//  DragDropSortView.swift
//  KidSpark Academy
//
//  Sorting question: children reorder items using tap-to-move or drag handles.
//  options  = initial shuffled items e.g. ["4", "2", "1", "3"]
//  correctAnswer = space-separated correct order e.g. "1 2 3 4"
//

import SwiftUI

struct DragDropSortView: View {
    let options: [String]
    let isSubmitted: Bool
    let correctAnswer: String?
    let onSubmit: (String) -> Void

    @State private var order: [String]
    @State private var draggedItem: String? = nil
    @State private var dragOffset: CGFloat = 0

    private let rowHeight: CGFloat = 62
    private let rowSpacing: CGFloat = 8

    init(options: [String], isSubmitted: Bool, correctAnswer: String?, onSubmit: @escaping (String) -> Void) {
        self.options = options
        self.isSubmitted = isSubmitted
        self.correctAnswer = correctAnswer
        self.onSubmit = onSubmit
        _order = State(initialValue: options)
    }

    private var correctItems: [String] {
        (correctAnswer ?? "").components(separatedBy: " ").filter { !$0.isEmpty }
    }

    var body: some View {
        VStack(spacing: 14) {
            if !isSubmitted {
                Label("Hold & drag to sort, or tap ↑↓", systemImage: "arrow.up.arrow.down")
                    .font(.caption.bold())
                    .foregroundStyle(.secondary)
            }

            // Sortable list
            ZStack(alignment: .topLeading) {
                // Placeholder spacers so other items animate into position
                VStack(spacing: rowSpacing) {
                    ForEach(order, id: \.self) { item in
                        Color.clear.frame(height: rowHeight)
                    }
                }

                ForEach(Array(order.enumerated()), id: \.element) { index, item in
                    itemRow(item: item, index: index)
                        .frame(height: rowHeight)
                        .offset(y: CGFloat(index) * (rowHeight + rowSpacing) + (draggedItem == item ? dragOffset : 0))
                        .zIndex(draggedItem == item ? 1 : 0)
                }
            }
            .frame(height: CGFloat(order.count) * (rowHeight + rowSpacing) - rowSpacing)

            if !isSubmitted {
                KidButton(title: "Lock In My Order!", color: .brandPrimary, icon: "lock.fill") {
                    onSubmit(order.joined(separator: " "))
                }
                .padding(.top, 4)
            }
        }
    }

    // MARK: - Row

    @ViewBuilder
    private func itemRow(item: String, index: Int) -> some View {
        let isDragging = draggedItem == item
        let isCorrectPos = isSubmitted && index < correctItems.count && correctItems[index] == item

        HStack(spacing: 12) {
            // Position number
            Text("\(index + 1)")
                .font(.caption.bold())
                .foregroundStyle(.secondary)
                .frame(width: 20)

            if isSubmitted {
                Image(systemName: isCorrectPos ? "checkmark.circle.fill" : "xmark.circle.fill")
                    .foregroundStyle(isCorrectPos ? .brandSuccess : .red)
            }

            Text(item)
                .font(.title3.bold())
                .foregroundStyle(.primary)

            Spacer()

            if isSubmitted {
                // Nothing on right after submission
            } else {
                // Up / Down tap buttons
                HStack(spacing: 4) {
                    Button {
                        moveItem(item: item, direction: -1)
                    } label: {
                        Image(systemName: "chevron.up.circle.fill")
                            .font(.title2)
                            .foregroundStyle(index > 0 ? Color.brandPrimary : Color.secondary.opacity(0.25))
                    }
                    .disabled(index == 0)

                    Button {
                        moveItem(item: item, direction: 1)
                    } label: {
                        Image(systemName: "chevron.down.circle.fill")
                            .font(.title2)
                            .foregroundStyle(index < order.count - 1 ? Color.brandPrimary : Color.secondary.opacity(0.25))
                    }
                    .disabled(index == order.count - 1)
                }

                // Drag handle
                Image(systemName: "line.3.horizontal")
                    .foregroundStyle(.tertiary)
                    .padding(.leading, 4)
            }
        }
        .padding(.horizontal, 16)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(rowBackground(isDragging: isDragging, isSubmitted: isSubmitted,
                                    isCorrectPos: isCorrectPos))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(isDragging ? Color.brandPrimary.opacity(0.5) : Color.clear, lineWidth: 2)
        )
        .scaleEffect(isDragging ? 1.03 : 1.0)
        .shadow(color: .black.opacity(isDragging ? 0.14 : 0.05), radius: isDragging ? 10 : 3, y: isDragging ? 4 : 1)
        .animation(.spring(response: 0.22, dampingFraction: 0.75), value: isDragging)
        .animation(.spring(response: 0.28, dampingFraction: 0.8), value: order)
        .gesture(
            isSubmitted ? nil : DragGesture(minimumDistance: 6)
                .onChanged { value in
                    if draggedItem == nil { draggedItem = item }
                    guard draggedItem == item else { return }
                    dragOffset = value.translation.height

                    // Determine target slot
                    guard let currentIdx = order.firstIndex(of: item) else { return }
                    let stride = rowHeight + rowSpacing
                    let rawTarget = Double(currentIdx) + Double(value.translation.height) / Double(stride)
                    let targetIdx = max(0, min(order.count - 1, Int(rawTarget.rounded())))

                    if targetIdx != currentIdx {
                        withAnimation(.spring(response: 0.22, dampingFraction: 0.75)) {
                            order.move(fromOffsets: IndexSet(integer: currentIdx),
                                       toOffset: targetIdx > currentIdx ? targetIdx + 1 : targetIdx)
                        }
                        // Reset offset so new position animates cleanly
                        dragOffset = 0
                    }
                }
                .onEnded { _ in
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                        draggedItem = nil
                        dragOffset = 0
                    }
                }
        )
    }

    // MARK: - Helpers

    private func moveItem(item: String, direction: Int) {
        guard let idx = order.firstIndex(of: item) else { return }
        let target = idx + direction
        guard target >= 0, target < order.count else { return }
        withAnimation(.spring(response: 0.3, dampingFraction: 0.75)) {
            order.swapAt(idx, target)
        }
    }

    private func rowBackground(isDragging: Bool, isSubmitted: Bool, isCorrectPos: Bool) -> Color {
        if isSubmitted {
            return isCorrectPos ? Color.brandSuccess.opacity(0.12) : Color.red.opacity(0.12)
        }
        return isDragging ? Color.brandPrimary.opacity(0.10) : Color(.systemBackground)
    }
}
