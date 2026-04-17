//
//  HomeView.swift
//  KidSpark Academy
//

import SwiftUI

struct HomeView: View {
    @Environment(AppState.self) private var appState
    @State private var dailyLesson: Lesson? = nil

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {

                    // Greeting + streak
                    if let profile = appState.activeChildProfile {
                        GreetingHeaderView(profile: profile,
                                           theme: profile.ageTier.theme)
                    }

                    // XP Bar
                    if let profile = appState.activeChildProfile {
                        XPBarView(xpProgress: profile.xpProgress)
                            .padding(.horizontal)
                    }

                    // ── Session Limit Warning ────────────────────────────
                    if appState.isSessionLimitReached {
                        SessionLimitCard(profile: appState.activeChildProfile)
                    }

                    // ── Daily Challenge ──────────────────────────────────
                    DailyChallengeCard(isCompleted: appState.dailyChallengeCompletedToday) {
                        if let profile = appState.activeChildProfile {
                            dailyLesson = LessonService.shared.dailyChallenge(for: profile.ageTier)
                        }
                    }
                    .padding(.horizontal)

                    // ── Word of the Day ──────────────────────────────────
                    if let profile = appState.activeChildProfile {
                        WordOfDayCard(word: WordOfDayService.shared.todaysWord(for: profile.ageTier))
                            .padding(.horizontal)
                    }

                    // Daily Goal Ring
                    DailyGoalView(
                        completed: appState.activeChildProfile?.dailyLessonsCompletedToday ?? 0,
                        limit: appState.subscriptionTier.dailyLessonLimit
                    )
                    .padding(.horizontal)

                    // Subject Cards
                    HStack(spacing: 16) {
                        SubjectCardView(subject: .english)
                        SubjectCardView(subject: .math)
                    }
                    .padding(.horizontal)

                    Spacer(minLength: 24)
                }
                .padding(.top)
            }
            .navigationTitle(AppConstants.App.name)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    ParentDashboardButton()
                }
            }
            .background(Color.brandBackground.ignoresSafeArea())
            .fullScreenCover(item: $dailyLesson) { lesson in
                LessonSessionView(lesson: lesson, tier: appState.subscriptionTier)
                    .environment(appState)
            }
        }
    }
}

// MARK: - Daily Challenge Card

private struct DailyChallengeCard: View {
    let isCompleted: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: isCompleted ? {} : onTap) {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(isCompleted ? Color.brandSuccess : Color.brandSecondary)
                        .frame(width: 50, height: 50)
                    Image(systemName: isCompleted ? "checkmark.seal.fill" : "bolt.fill")
                        .font(.title3)
                        .foregroundStyle(.white)
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text(isCompleted ? "Challenge Complete! ⭐" : "Today's Daily Challenge")
                        .font(.headline)
                        .foregroundStyle(.primary)
                    Text(isCompleted ? "Come back tomorrow for a new one!"
                                     : "New challenge every day — earn bonus XP!")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                if !isCompleted {
                    Image(systemName: "chevron.right")
                        .foregroundStyle(.secondary)
                }
            }
            .padding()
            .background(
                isCompleted
                    ? Color.brandSuccess.opacity(0.08)
                    : Color.brandSecondary.opacity(0.10)
            )
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay {
                RoundedRectangle(cornerRadius: 16)
                    .stroke(
                        isCompleted ? Color.brandSuccess.opacity(0.3) : Color.brandSecondary.opacity(0.3),
                        lineWidth: 1
                    )
            }
        }
        .buttonStyle(.plain)
        .disabled(isCompleted)
        .accessibilityLabel(isCompleted ? "Daily challenge completed" : "Start today's daily challenge")
    }
}

// MARK: - Word of the Day Card

private struct WordOfDayCard: View {
    let word: WordOfDay
    @State private var isExpanded = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                withAnimation(.spring(response: 0.3)) { isExpanded.toggle() }
            } label: {
                HStack(spacing: 12) {
                    Text(word.emoji)
                        .font(.title2)
                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 6) {
                            Text("Word of the Day")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Text("·")
                                .foregroundStyle(.secondary)
                            Text(word.partOfSpeech)
                                .font(.caption)
                                .italic()
                                .foregroundStyle(.secondary)
                        }
                        Text(word.word)
                            .font(.title3.bold())
                            .foregroundStyle(.brandPrimary)
                    }
                    Spacer()
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .foregroundStyle(.secondary)
                        .font(.caption)
                }
                .padding()
            }
            .buttonStyle(.plain)

            if isExpanded {
                Divider()
                    .padding(.horizontal)
                VStack(alignment: .leading, spacing: 8) {
                    Text(word.pronunciation)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(word.definition)
                        .font(.subheadline)
                    Text("\"\(word.exampleSentence)\"")
                        .font(.subheadline)
                        .italic()
                        .foregroundStyle(.secondary)
                }
                .padding()
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.05), radius: 6)
    }
}

// MARK: - Session Limit Card

private struct SessionLimitCard: View {
    let profile: ChildProfile?

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(Color.brandSecondary.opacity(0.2))
                    .frame(width: 48, height: 48)
                Image(systemName: "timer")
                    .font(.title3)
                    .foregroundStyle(.brandSecondary)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text("Great learning today! 🌟")
                    .font(.headline)
                    .foregroundStyle(.primary)
                if let profile {
                    Text("You've spent \(profile.minutesSpentTodayLabel) — come back tomorrow!")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else {
                    Text("Daily session limit reached. See you tomorrow!")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer()
        }
        .padding()
        .background(Color.brandSecondary.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.brandSecondary.opacity(0.25), lineWidth: 1))
    }
}

// MARK: - Sub-components

private struct GreetingHeaderView: View {
    let profile: ChildProfile
    let theme: KidTheme

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            // Gradient name text using age-tier theme colours
            Text("Hi, \(profile.displayName)! 👋")
                .font(.system(size: 28, weight: .black, design: .rounded))
                .foregroundStyle(
                    LinearGradient(
                        colors: theme.gradient,
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )

            // Streak row with themed flame
            HStack(spacing: 6) {
                Image(systemName: "flame.fill")
                    .foregroundStyle(theme.secondary)
                Text(profile.streakDays == 1
                     ? "1 day streak — keep it up!"
                     : "\(profile.streakDays) day streak 🔥")
                    .font(.subheadline.bold())
                    .foregroundStyle(theme.primary.opacity(0.8))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal)
    }
}

private struct DailyGoalView: View {
    let completed: Int
    let limit: Int

    private var displayLimit: Int { min(limit, 10) }
    private var progress: Double { Double(completed) / Double(displayLimit) }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Today's Goal")
                .font(.headline)
            SwiftUI.ProgressView(value: min(progress, 1.0))
                .tint(.brandSecondary)
            Text("\(completed) of \(limit == Int.max ? "unlimited" : "\(displayLimit)") lessons")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.05), radius: 6)
    }
}

private struct SubjectCardView: View {
    let subject: Subject

    var color: Color {
        subject == .english ? .brandEnglish : .brandMath
    }

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: subject.iconName)
                .font(.largeTitle)
                .foregroundStyle(.white)
            Text(subject.rawValue)
                .font(.headline)
                .foregroundStyle(.white)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 28)
        .background(color)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: color.opacity(0.4), radius: 8, y: 4)
    }
}

private struct ParentDashboardButton: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        Button {
            appState.requestParentalGate {
                // Navigate to parent dashboard
            }
        } label: {
            Image(systemName: "person.fill.badge.plus")
                .imageScale(.large)
        }
    }
}
