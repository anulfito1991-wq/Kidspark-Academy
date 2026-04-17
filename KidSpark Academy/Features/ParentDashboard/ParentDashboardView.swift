//
//  ParentDashboardView.swift
//  KidSpark Academy
//

import SwiftUI

struct ParentDashboardView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.dismiss)     private var dismiss

    @State private var selectedTab: DashboardTab = .overview

    enum DashboardTab: String, CaseIterable {
        case overview   = "Overview"
        case progress   = "Progress"
        case settings   = "Settings"
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Tab Picker
                Picker("Dashboard", selection: $selectedTab) {
                    ForEach(DashboardTab.allCases, id: \.self) { tab in
                        Text(tab.rawValue).tag(tab)
                    }
                }
                .pickerStyle(.segmented)
                .padding()
                .background(Color(.systemBackground))

                ScrollView {
                    switch selectedTab {
                    case .overview:  OverviewTab()
                    case .progress:  ProgressTab()
                    case .settings:  SettingsTab()
                    }
                }
            }
            .navigationTitle("Parent Dashboard")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .background(Color.brandBackground.ignoresSafeArea())
        }
    }
}

// MARK: - Overview Tab

private struct OverviewTab: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        VStack(spacing: 20) {
            // Profile Switcher
            ProfileSwitcherCard()

            if let profile = appState.activeChildProfile {
                // Hero stats
                HeroStatsCard(profile: profile)

                // Recent activity
                RecentActivityCard(profile: profile)

                // Subscription
                SubscriptionCard()
            }
        }
        .padding()
    }
}

// MARK: - Progress Tab

private struct ProgressTab: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        VStack(spacing: 20) {
            if let profile = appState.activeChildProfile {
                XPDetailCard(xpProgress: profile.xpProgress)
                SubjectBreakdownCard(profile: profile)
                RecentSessionsCard(history: profile.lessonHistory)
                StreakHistoryCard(profile: profile)
                BadgeProgressCard(badges: profile.badges)
            } else {
                Text("No profile selected")
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
    }
}

// MARK: - Settings Tab

private struct SettingsTab: View {
    @Environment(AppState.self) private var appState
    @State private var notifyHour: Int = 16
    @State private var showDeleteConfirm = false
    @State private var dailyReminderOn = true

    // Session limit options in minutes (nil = unlimited)
    private let limitOptions: [(label: String, value: Int?)] = [
        ("Unlimited", nil),
        ("15 min",    15),
        ("20 min",    20),
        ("30 min",    30),
        ("45 min",    45),
        ("60 min",    60),
    ]

    private var currentLimitIndex: Int {
        let current = appState.activeChildProfile?.dailySessionLimitMinutes
        return limitOptions.firstIndex { $0.value == current } ?? 0
    }

    var body: some View {
        VStack(spacing: 20) {

            // ── Session Timer ─────────────────────────────────────────────
            GroupBox {
                VStack(alignment: .leading, spacing: 16) {
                    Label("Daily Screen Time Limit", systemImage: "timer")
                        .font(.headline)

                    Text("Automatically stops new lessons when the daily limit is reached.")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    Picker("Daily limit", selection: Binding(
                        get: { currentLimitIndex },
                        set: { idx in appState.updateSessionLimit(limitOptions[idx].value) }
                    )) {
                        ForEach(0..<limitOptions.count, id: \.self) { i in
                            Text(limitOptions[i].label).tag(i)
                        }
                    }
                    .pickerStyle(.segmented)

                    if let profile = appState.activeChildProfile {
                        HStack {
                            Image(systemName: "clock.fill").foregroundStyle(.brandPrimary)
                            Text("Today: \(profile.minutesSpentTodayLabel)")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .padding(.horizontal)

            // ── Notifications ─────────────────────────────────────────────
            GroupBox {
                VStack(alignment: .leading, spacing: 16) {
                    Label("Notifications", systemImage: "bell.fill")
                        .font(.headline)

                    Toggle("Daily learning reminder", isOn: $dailyReminderOn)
                        .tint(.brandPrimary)
                        .onChange(of: dailyReminderOn) { _, on in
                            if on {
                                NotificationService.scheduleDailyGoalReminder(hour: notifyHour)
                            } else {
                                NotificationService.cancelAll()
                            }
                        }

                    if dailyReminderOn {
                        HStack {
                            Text("Reminder time")
                                .foregroundStyle(.secondary)
                            Spacer()
                            Picker("Hour", selection: $notifyHour) {
                                ForEach(7...21, id: \.self) { h in
                                    Text(hourLabel(h)).tag(h)
                                }
                            }
                            .onChange(of: notifyHour) { _, h in
                                NotificationService.scheduleDailyGoalReminder(hour: h)
                            }
                        }
                    }
                }
            }
            .padding(.horizontal)

            // ── Profiles ──────────────────────────────────────────────────
            GroupBox {
                VStack(alignment: .leading, spacing: 12) {
                    Label("Profiles", systemImage: "person.2.fill")
                        .font(.headline)
                    Text("\(appState.allProfiles.count) of \(appState.subscriptionTier.maxChildProfiles == 999 ? "unlimited" : "\(appState.subscriptionTier.maxChildProfiles)") profiles used")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    if appState.subscriptionTier.maxChildProfiles == 999 ||
                       appState.allProfiles.count < appState.subscriptionTier.maxChildProfiles {
                        Button { } label: {
                            Label("Add Child Profile", systemImage: "plus.circle.fill")
                                .font(.subheadline.bold())
                                .foregroundStyle(.brandPrimary)
                        }
                    } else {
                        Button {
                            // Kids Category: parental gate before any paywall.
                            appState.requestParentalGate {
                                appState.showPaywall = true
                            }
                        } label: {
                            Label("Upgrade to add more profiles", systemImage: "lock.fill")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .padding(.horizontal)

            // ── Privacy & Data ────────────────────────────────────────────
            GroupBox {
                VStack(alignment: .leading, spacing: 12) {
                    Label("Privacy & Data", systemImage: "lock.shield.fill")
                        .font(.headline)

                    InfoRow(label: "Ads",           value: "None — ever")
                    InfoRow(label: "Tracking",      value: "None")
                    InfoRow(label: "Data shared",   value: "Never")
                    InfoRow(label: "Data storage",  value: "On-device only")

                    Divider()

                    Button(role: .destructive) {
                        showDeleteConfirm = true
                    } label: {
                        Label("Delete child's data", systemImage: "trash")
                            .font(.subheadline)
                    }
                }
            }
            .padding(.horizontal)
            .confirmationDialog(
                "Delete all data for \(appState.activeChildProfile?.displayName ?? "this child")?",
                isPresented: $showDeleteConfirm,
                titleVisibility: .visible
            ) {
                Button("Delete", role: .destructive) {
                    if let p = appState.activeChildProfile { appState.deleteProfile(p) }
                }
                Button("Cancel", role: .cancel) {}
            }

            Spacer(minLength: 40)
        }
        .padding(.top)
    }

    private func hourLabel(_ h: Int) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h a"
        var comps = DateComponents(); comps.hour = h; comps.minute = 0
        let date = Calendar.current.date(from: comps) ?? Date()
        return formatter.string(from: date)
    }
}

// MARK: - Cards

private struct ProfileSwitcherCard: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Children")
                .font(.headline)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(appState.allProfiles) { profile in
                        Button { appState.switchProfile(to: profile) } label: {
                            VStack(spacing: 6) {
                                ZStack {
                                    Circle()
                                        .fill(appState.activeChildProfile?.id == profile.id
                                              ? Color.brandPrimary : Color(.systemGray5))
                                        .frame(width: 52, height: 52)
                                    Text(String(profile.displayName.prefix(1)).uppercased())
                                        .font(.title2.bold())
                                        .foregroundStyle(appState.activeChildProfile?.id == profile.id
                                                         ? .white : .primary)
                                }
                                Text(profile.displayName)
                                    .font(.caption.bold())
                                    .foregroundStyle(appState.activeChildProfile?.id == profile.id
                                                     ? .brandPrimary : .secondary)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .kidCardStyle()
    }
}

private struct HeroStatsCard: View {
    let profile: ChildProfile

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(profile.displayName)
                        .font(.title2.bold())
                    Text(profile.ageTier.rawValue + " · " + profile.ageTier.ageRange)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text("Level \(profile.currentLevel)")
                        .font(.title3.bold())
                        .foregroundStyle(.brandPrimary)
                    Text(profile.currentLevelTitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()),
                                GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                MiniStat(value: "\(profile.streakDays)",                  label: "Streak", icon: "flame.fill",             color: .orange)
                MiniStat(value: "\(profile.xpProgress.totalXP)",          label: "XP",     icon: "bolt.fill",              color: .brandPrimary)
                MiniStat(value: "\(profile.completedLessonIDs.count)",     label: "Lessons",icon: "checkmark.circle.fill",  color: .brandSuccess)
                MiniStat(value: "\(profile.unlockedBadges.count)",         label: "Badges", icon: "star.fill",              color: .brandSecondary)
            }
        }
        .kidCardStyle()
    }
}

private struct MiniStat: View {
    let value: String
    let label: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon).foregroundStyle(color).font(.subheadline)
            Text(value).font(.headline.bold())
            Text(label).font(.caption2).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

private struct RecentActivityCard: View {
    let profile: ChildProfile

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Today's Activity")
                .font(.headline)

            HStack(spacing: 0) {
                ActivityCell(
                    label: "Lessons",
                    value: "\(profile.dailyLessonsCompletedToday)",
                    color: .brandPrimary
                )
                Divider()
                ActivityCell(
                    label: "Time",
                    value: profile.minutesSpentTodayLabel,
                    color: .brandSecondary
                )
                Divider()
                ActivityCell(
                    label: "Hints",
                    value: "\(profile.dailyHintsUsedToday)",
                    color: .orange
                )
                Divider()
                ActivityCell(
                    label: "Sparks",
                    value: "\(profile.xpProgress.sparks) ⚡",
                    color: Color(red: 0.98, green: 0.75, blue: 0.14)
                )
            }
            .frame(height: 56)

            // Placement level chip
            HStack(spacing: 6) {
                Image(systemName: profile.placementLevel.icon)
                    .font(.caption)
                Text(profile.placementLevel.label)
                    .font(.caption.bold())
            }
            .foregroundStyle(.brandPrimary)
            .padding(.horizontal, 12)
            .padding(.vertical, 5)
            .background(Color.brandPrimary.opacity(0.10))
            .clipShape(Capsule())
        }
        .kidCardStyle()
    }
}

private struct ActivityCell: View {
    let label: String
    let value: String
    let color: Color

    var body: some View {
        VStack(spacing: 2) {
            Text(value).font(.title3.bold()).foregroundStyle(color)
            Text(label).font(.caption).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

private struct SubscriptionCard: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Subscription", systemImage: "crown.fill")
                    .font(.headline)
                    .foregroundStyle(appState.subscriptionTier.isPremium ? .brandSecondary : .primary)
                Spacer()
                Text(appState.subscriptionTier.displayName)
                    .font(.subheadline.bold())
                    .foregroundStyle(appState.subscriptionTier.isPremium ? .brandPrimary : .secondary)
            }

            if !appState.subscriptionTier.isPremium {
                KidButton(title: "Upgrade — 7 Days Free", color: .brandPrimary) {
                    // Kids Category: parental gate before any paywall.
                    appState.requestParentalGate {
                        appState.showPaywall = true
                    }
                }
            } else {
                HStack(spacing: 6) {
                    Image(systemName: "checkmark.circle.fill").foregroundStyle(.brandSuccess)
                    Text("All features unlocked").font(.subheadline).foregroundStyle(.secondary)
                }
            }
        }
        .kidCardStyle()
    }
}

private struct XPDetailCard: View {
    let xpProgress: XPProgress

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("XP & Level")
                .font(.headline)
            XPBarView(xpProgress: xpProgress)
        }
        .kidCardStyle()
    }
}

private struct SubjectBreakdownCard: View {
    let profile: ChildProfile

    private var englishLessons: Int {
        profile.lessonHistory.filter { $0.subject == .english }.count
    }
    private var mathLessons: Int {
        profile.lessonHistory.filter { $0.subject == .math }.count
    }
    private var englishAvgScore: Double {
        let records = profile.lessonHistory.filter { $0.subject == .english }
        guard !records.isEmpty else { return 0 }
        return records.map(\.score).reduce(0, +) / Double(records.count)
    }
    private var mathAvgScore: Double {
        let records = profile.lessonHistory.filter { $0.subject == .math }
        guard !records.isEmpty else { return 0 }
        return records.map(\.score).reduce(0, +) / Double(records.count)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Subject Progress")
                .font(.headline)

            SubjectRow(subject: .english, lessons: englishLessons,
                       avgScore: englishAvgScore, color: .brandEnglish)
            Divider()
            SubjectRow(subject: .math,    lessons: mathLessons,
                       avgScore: mathAvgScore,    color: .brandMath)
        }
        .kidCardStyle()
    }
}

private struct SubjectRow: View {
    let subject: Subject
    let lessons: Int
    let avgScore: Double
    let color: Color

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: subject.iconName)
                .foregroundStyle(color)
                .frame(width: 28)
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(subject.rawValue).font(.subheadline.bold())
                    Spacer()
                    if lessons > 0 {
                        Text("Avg \(Int(avgScore * 100))%")
                            .font(.caption.bold())
                            .foregroundStyle(color)
                    }
                }
                SwiftUI.ProgressView(value: min(Double(lessons) / 20.0, 1.0))
                    .tint(color)
                Text("\(lessons) lesson\(lessons == 1 ? "" : "s") completed")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

private struct StreakHistoryCard: View {
    let profile: ChildProfile

    private let days = ["Mon","Tue","Wed","Thu","Fri","Sat","Sun"]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Streak")
                    .font(.headline)
                Spacer()
                HStack(spacing: 4) {
                    Image(systemName: "flame.fill").foregroundStyle(.orange)
                    Text("\(profile.streakDays) days").font(.subheadline.bold())
                }
            }

            HStack(spacing: 6) {
                ForEach(0..<7, id: \.self) { i in
                    VStack(spacing: 4) {
                        Circle()
                            .fill(i < (profile.streakDays % 7) ? Color.orange : Color(.systemGray5))
                            .frame(width: 36, height: 36)
                            .overlay {
                                Image(systemName: "flame.fill")
                                    .font(.caption2)
                                    .foregroundStyle(i < (profile.streakDays % 7) ? .white : .clear)
                            }
                        Text(days[i])
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .kidCardStyle()
    }
}

private struct BadgeProgressCard: View {
    let badges: [Badge]

    private var unlocked: [Badge] { badges.filter(\.isUnlocked) }
    private var locked: [Badge]   { badges.filter { !$0.isUnlocked } }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Badges")
                    .font(.headline)
                Spacer()
                Text("\(unlocked.count)/\(badges.count)")
                    .font(.subheadline.bold())
                    .foregroundStyle(.brandPrimary)
            }

            SwiftUI.ProgressView(value: Double(unlocked.count) / Double(max(badges.count, 1)))
                .tint(.brandSecondary)

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 60))], spacing: 12) {
                ForEach(badges) { badge in
                    VStack(spacing: 4) {
                        ZStack {
                            Circle()
                                .fill(badge.isUnlocked ? Color.brandPrimary : Color(.systemGray6))
                                .frame(width: 48, height: 48)
                            Image(systemName: badge.iconName)
                                .font(.title3)
                                .foregroundStyle(badge.isUnlocked ? .white : .gray)
                        }
                        Text(badge.name)
                            .font(.system(size: 9))
                            .foregroundStyle(badge.isUnlocked ? .primary : .secondary)
                            .multilineTextAlignment(.center)
                            .lineLimit(2)
                    }
                    .frame(width: 60)
                }
            }
        }
        .kidCardStyle()
    }
}

// MARK: - Recent Sessions Card

private struct RecentSessionsCard: View {
    let history: [LessonRecord]

    private var recent: [LessonRecord] { Array(history.prefix(8)) }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Recent Sessions")
                    .font(.headline)
                Spacer()
                Text("\(history.count) total")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            if recent.isEmpty {
                HStack {
                    Spacer()
                    VStack(spacing: 8) {
                        Image(systemName: "clock.badge.questionmark")
                            .font(.title2)
                            .foregroundStyle(.secondary)
                        Text("No lessons yet — start learning!")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                }
                .padding(.vertical, 12)
            } else {
                ForEach(recent) { record in
                    SessionRow(record: record)
                    if record.id != recent.last?.id {
                        Divider()
                    }
                }
            }
        }
        .kidCardStyle()
    }
}

private struct SessionRow: View {
    let record: LessonRecord

    private var subjectColor: Color {
        record.subject == .english ? .brandEnglish : .brandMath
    }

    var body: some View {
        HStack(spacing: 12) {
            // Subject dot
            Circle()
                .fill(subjectColor)
                .frame(width: 8, height: 8)

            VStack(alignment: .leading, spacing: 2) {
                Text(record.topicTitle)
                    .font(.subheadline.bold())
                    .lineLimit(1)
                HStack(spacing: 6) {
                    Text(record.subject.rawValue)
                        .font(.caption)
                        .foregroundStyle(subjectColor)
                    Text("·")
                        .foregroundStyle(.secondary)
                    Text(relativeDate(record.date))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    if record.wasDaily {
                        Text("★ Daily")
                            .font(.caption.bold())
                            .foregroundStyle(Color(red: 0.98, green: 0.75, blue: 0.14))
                    }
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text("\(record.scorePercent)%")
                    .font(.subheadline.bold())
                    .foregroundStyle(record.scorePercent >= 80 ? .brandSuccess : (record.scorePercent >= 60 ? .brandSecondary : .red))
                Text(record.durationLabel)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func relativeDate(_ date: Date) -> String {
        let calendar = Calendar.current
        if calendar.isDateInToday(date)     { return "Today" }
        if calendar.isDateInYesterday(date) { return "Yesterday" }
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        return formatter.string(from: date)
    }
}

// MARK: - Shared

private struct InfoRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label).font(.subheadline).foregroundStyle(.secondary)
            Spacer()
            Text(value).font(.subheadline.bold())
        }
    }
}
