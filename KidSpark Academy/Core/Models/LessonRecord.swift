//
//  LessonRecord.swift
//  KidSpark Academy
//
//  A lightweight record of one completed lesson session.
//  Stored in ChildProfile.lessonHistory (capped at 60 entries).
//  100% on-device — no network involved.
//

import Foundation

struct LessonRecord: Identifiable, Codable {
    var id: UUID = UUID()
    var date: Date
    var subject: Subject
    var topicTitle: String
    var score: Double           // 0.0 – 1.0
    var durationSeconds: Int
    var hintsUsed: Int
    var wasDaily: Bool          // True if this was the daily challenge
    var wasPerfect: Bool        { score >= 1.0 }
    var scorePercent: Int       { Int((score * 100).rounded()) }

    /// Human-readable duration string, e.g. "3 min" or "45 sec"
    var durationLabel: String {
        durationSeconds >= 60
            ? "\(durationSeconds / 60) min"
            : "\(durationSeconds) sec"
    }
}
