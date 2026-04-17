//
//  TopicCardView.swift
//  KidSpark Academy
//
//  Topic card with a gradient icon bubble, coloured left accent bar,
//  and a subtle coloured border — more inviting than the flat original.
//

import SwiftUI

struct TopicCardView: View {
    let topic: LessonTopic
    let color: Color

    var body: some View {
        HStack(spacing: 0) {

            // ── Left accent bar ──────────────────────────────────────────
            Rectangle()
                .fill(color)
                .frame(width: 4)
                .clipShape(
                    UnevenRoundedRectangle(
                        topLeadingRadius: 16, bottomLeadingRadius: 16,
                        bottomTrailingRadius: 0, topTrailingRadius: 0
                    )
                )

            HStack(spacing: 14) {

                // ── Gradient icon bubble ─────────────────────────────────
                Image(systemName: topic.iconName)
                    .font(.title2)
                    .foregroundStyle(.white)
                    .frame(width: 52, height: 52)
                    .background(
                        LinearGradient(
                            colors: [color, color.opacity(0.70)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 13))
                    .shadow(color: color.opacity(0.35), radius: 6, y: 3)

                // ── Text ─────────────────────────────────────────────────
                VStack(alignment: .leading, spacing: 4) {
                    Text(topic.title)
                        .font(.headline)
                        .foregroundStyle(.primary)
                    Text(topic.subtitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                // ── Chevron ──────────────────────────────────────────────
                Image(systemName: "chevron.right")
                    .font(.caption.bold())
                    .foregroundStyle(color.opacity(0.6))
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 14)
        }
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(color.opacity(0.15), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.05), radius: 6)
    }
}
