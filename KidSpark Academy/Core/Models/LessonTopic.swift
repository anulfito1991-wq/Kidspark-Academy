//
//  LessonTopic.swift
//  KidSpark Academy
//

import Foundation

struct LessonTopic: Identifiable, Hashable {
    let title: String
    let subtitle: String
    let iconName: String

    var id: String { title }
}

extension LessonTopic {
    static func englishTopics(for tier: AgeTier) -> [LessonTopic] {
        switch tier {
        case .sparkStarters:
            return [
                LessonTopic(title: "Phonics",              subtitle: "Letter sounds, blending, and picture matching",   iconName: "textformat.abc"),
                LessonTopic(title: "Sight Words",          subtitle: "Everyday words kids learn by heart",              iconName: "eye.fill"),
                LessonTopic(title: "Alphabet",             subtitle: "Letters, vowels, and sequence practice",          iconName: "character.book.closed.fill"),
                LessonTopic(title: "Reading Stories",      subtitle: "Short stories with fun questions",                iconName: "book.fill"),
                LessonTopic(title: "Vocabulary Builder",   subtitle: "Picture-word matching and new words",             iconName: "text.book.closed.fill"),
                LessonTopic(title: "Creative Writing",     subtitle: "Fill-in story starters — your imagination!",     iconName: "pencil.and.scribble"),
            ]
        case .juniorLearners:
            return [
                LessonTopic(title: "Reading",              subtitle: "Story structure and reading skills",              iconName: "book.fill"),
                LessonTopic(title: "Vocabulary",           subtitle: "Word meanings and stronger language",             iconName: "text.book.closed.fill"),
                LessonTopic(title: "Grammar",              subtitle: "Nouns, verbs, punctuation, and more",             iconName: "text.badge.checkmark"),
                LessonTopic(title: "Reading Comprehension",subtitle: "Passages with inference and detail questions",    iconName: "book.pages.fill"),
                LessonTopic(title: "Creative Writing",     subtitle: "Story prompts, characters, and plot ideas",       iconName: "pencil.and.scribble"),
            ]
        case .academyScholars:
            return [
                LessonTopic(title: "Comprehension",        subtitle: "Theme, inference, and point of view",             iconName: "book.pages.fill"),
                LessonTopic(title: "Advanced Grammar",     subtitle: "Clauses, voice, and sentence structure",          iconName: "graduationcap.fill"),
                LessonTopic(title: "Vocabulary Mastery",   subtitle: "Etymology, connotation, and context clues",       iconName: "text.word.spacing"),
                LessonTopic(title: "Essay Writing",        subtitle: "Structure, thesis, and supporting evidence",      iconName: "doc.text.fill"),
            ]
        }
    }

    static func mathTopics(for tier: AgeTier) -> [LessonTopic] {
        switch tier {
        case .sparkStarters:
            return [
                LessonTopic(title: "Counting",             subtitle: "Numbers, order, and number sense",                iconName: "number"),
                LessonTopic(title: "Shapes",               subtitle: "Corners, sides, and everyday geometry",           iconName: "square.on.circle.fill"),
                LessonTopic(title: "Patterns",             subtitle: "Spot what comes next",                            iconName: "circle.grid.3x3.fill"),
                LessonTopic(title: "Addition & Subtraction", subtitle: "Story problems with cute characters",           iconName: "plus.forwardslash.minus"),
                LessonTopic(title: "Measurement & Time",   subtitle: "Sizes, clocks, and the calendar",                 iconName: "clock.fill"),
            ]
        case .juniorLearners:
            return [
                LessonTopic(title: "Addition",             subtitle: "Add larger numbers with confidence",              iconName: "plus.circle.fill"),
                LessonTopic(title: "Subtraction",          subtitle: "Subtract with regrouping",                        iconName: "minus.circle.fill"),
                LessonTopic(title: "Multiplication",       subtitle: "Build fluency with times tables",                 iconName: "multiply.circle.fill"),
                LessonTopic(title: "Word Problems",        subtitle: "Use math in real-life situations",                iconName: "text.bubble.fill"),
                LessonTopic(title: "Measurement",          subtitle: "Rulers, units, and real-world measuring",         iconName: "ruler.fill"),
                LessonTopic(title: "Time & Calendar",      subtitle: "Read clocks, schedules, and elapsed time",        iconName: "calendar"),
            ]
        case .academyScholars:
            return [
                LessonTopic(title: "Fractions",            subtitle: "Compare, add, and simplify fractions",            iconName: "chart.pie.fill"),
                LessonTopic(title: "Decimals",             subtitle: "Place value and decimal operations",              iconName: "sum"),
                LessonTopic(title: "Pre-Algebra",          subtitle: "Solve for variables and simplify expressions",    iconName: "function"),
                LessonTopic(title: "Geometry",             subtitle: "Angles, area, and circumference",                 iconName: "triangle.inset.filled"),
                LessonTopic(title: "Data & Statistics",    subtitle: "Mean, median, mode, and graphs",                  iconName: "chart.bar.fill"),
            ]
        }
    }

    /// Returns the first `count` topics — used for micro-lesson selection
    static func microTopics(subject: Subject, tier: AgeTier, count: Int = 3) -> [LessonTopic] {
        let all = subject == .english ? englishTopics(for: tier) : mathTopics(for: tier)
        return Array(all.prefix(count))
    }
}
