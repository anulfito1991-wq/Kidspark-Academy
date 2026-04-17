//
//  NotificationService.swift
//  KidSpark Academy
//
//  Manages all local push notifications — streak reminders, daily goals.
//  No remote push, no marketing notifications. COPPA-safe: all notifications
//  are functional (streak protection), not behavioral targeting.
//

import UserNotifications

enum NotificationService {

    // MARK: - Permission

    static func requestPermission() async -> Bool {
        let center = UNUserNotificationCenter.current()
        do {
            return try await center.requestAuthorization(options: [.alert, .sound, .badge])
        } catch {
            return false
        }
    }

    static func authorizationStatus() async -> UNAuthorizationStatus {
        await UNUserNotificationCenter.current().notificationSettings().authorizationStatus
    }

    // MARK: - Streak Reminder

    /// Scheduled after every completed lesson. Fires 24h later if no lesson started.
    static func scheduleStreakReminder(streakDays: Int) {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [NotificationID.streakReminder])

        let content = UNMutableNotificationContent()
        content.title = streakReminderTitle(streakDays: streakDays)
        content.body  = streakReminderBody(streakDays: streakDays)
        content.sound = .default
        content.badge = 1

        // Fire 22 hours after last lesson — enough warning before midnight reset
        var components = DateComponents()
        let now = Date()
        let fireDate = Calendar.current.date(byAdding: .hour, value: 22, to: now)!
        components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: fireDate)

        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        let request = UNNotificationRequest(
            identifier: NotificationID.streakReminder,
            content: content,
            trigger: trigger
        )
        center.add(request)
    }

    /// Cancel streak reminder when a lesson is started (they already opened the app).
    static func cancelStreakReminder() {
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(withIdentifiers: [NotificationID.streakReminder])
    }

    // MARK: - Daily Goal Reminder

    /// Scheduled once during onboarding at a parent-chosen time. Default: 4pm.
    static func scheduleDailyGoalReminder(hour: Int = 16, minute: Int = 0) {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [NotificationID.dailyGoal])

        let content = UNMutableNotificationContent()
        content.title = "Time to learn! ⚡"
        content.body  = "KidSpark Academy is waiting — keep that brain sparking!"
        content.sound = .default

        var components = DateComponents()
        components.hour   = hour
        components.minute = minute

        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        let request = UNNotificationRequest(
            identifier: NotificationID.dailyGoal,
            content: content,
            trigger: trigger
        )
        center.add(request)
    }

    // MARK: - Weekly Progress Summary (parent-facing)

    static func scheduleWeeklySummary() {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [NotificationID.weeklySummary])

        let content = UNMutableNotificationContent()
        content.title = "KidSpark Weekly Report 📊"
        content.body  = "This week's learning summary is ready in the Parent Dashboard."
        content.sound = .default

        var components = DateComponents()
        components.weekday = 1  // Sunday
        components.hour    = 9
        components.minute  = 0

        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        let request = UNNotificationRequest(
            identifier: NotificationID.weeklySummary,
            content: content,
            trigger: trigger
        )
        center.add(request)
    }

    // MARK: - Cancel All

    static func cancelAll() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        UNUserNotificationCenter.current().removeAllDeliveredNotifications()
    }

    // MARK: - Clear Badge Count

    static func clearBadgeCount() {
        UNUserNotificationCenter.current().setBadgeCount(0)
    }

    // MARK: - Private Helpers

    private static func streakReminderTitle(streakDays: Int) -> String {
        switch streakDays {
        case 0:     return "Start your learning streak! 🌟"
        case 1...3: return "Keep it going! 🔥"
        case 4...6: return "Almost at 7 days! 🔥🔥"
        case 7...:  return "Don't break your \(streakDays)-day streak! 🏆"
        default:    return "Time to learn! ⚡"
        }
    }

    private static func streakReminderBody(streakDays: Int) -> String {
        switch streakDays {
        case 0:
            return "Jump into a lesson today — every journey starts with one step!"
        case 1...6:
            return "You're on a \(streakDays)-day streak. One lesson keeps it alive!"
        default:
            return "Tap to keep your \(streakDays)-day streak alive. You've worked so hard!"
        }
    }

    // MARK: - Notification IDs

    private enum NotificationID {
        static let streakReminder = "ksa.streak_reminder"
        static let dailyGoal      = "ksa.daily_goal"
        static let weeklySummary  = "ksa.weekly_summary"
    }
}
