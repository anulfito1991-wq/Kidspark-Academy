//
//  ProgressView.swift
//  KidSpark Academy
//

import SwiftUI

struct ProgressView: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    if let profile = appState.activeChildProfile {
                        StatsGridView(profile: profile)
                            .padding(.horizontal)

                        SubjectProgressView(subject: .english)
                            .padding(.horizontal)

                        SubjectProgressView(subject: .math)
                            .padding(.horizontal)

                        StreakCalendarView(streakDays: profile.streakDays)
                            .padding(.horizontal)
                    }
                }
                .padding(.top)
            }
            .navigationTitle("Progress")
            .background(Color.brandBackground.ignoresSafeArea())
        }
    }
}

// MARK: - Stats Grid

private struct StatsGridView: View {
    let profile: ChildProfile

    var body: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
            StatCard(label: "Level",       value: "\(profile.currentLevel)",         icon: "star.fill",       color: .brandPrimary)
            StatCard(label: "Streak",      value: "\(profile.streakDays) days",      icon: "flame.fill",      color: .orange)
            StatCard(label: "Total XP",    value: "\(profile.xpProgress.totalXP)",   icon: "bolt.fill",       color: .brandSecondary)
            StatCard(label: "Lessons",     value: "\(profile.completedLessonIDs.count)", icon: "checkmark.circle.fill", color: .brandSuccess)
        }
    }
}

private struct StatCard: View {
    let label: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)
            Text(value)
                .font(.title3.bold())
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.05), radius: 6)
    }
}

// MARK: - Subject Progress

private struct SubjectProgressView: View {
    let subject: Subject

    var color: Color { subject == .english ? .brandEnglish : .brandMath }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: subject.iconName)
                    .foregroundStyle(color)
                Text(subject.rawValue)
                    .font(.headline)
                Spacer()
                Text("0 / 0 complete")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            SwiftUI.ProgressView(value: 0.0)
                .tint(color)
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.05), radius: 6)
    }
}

// MARK: - Streak Calendar (Simple)

private struct StreakCalendarView: View {
    let streakDays: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Current Streak")
                .font(.headline)
            HStack(spacing: 8) {
                ForEach(0..<7, id: \.self) { day in
                    Circle()
                        .fill(day < streakDays % 7 ? Color.orange : Color(.systemGray5))
                        .frame(width: 36, height: 36)
                        .overlay {
                            Text(weekdayLetter(for: day))
                                .font(.caption2.bold())
                                .foregroundStyle(day < streakDays % 7 ? .white : .secondary)
                        }
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.05), radius: 6)
    }

    private func weekdayLetter(for index: Int) -> String {
        ["M","T","W","T","F","S","S"][index]
    }
}
