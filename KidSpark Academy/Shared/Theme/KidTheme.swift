//
//  KidTheme.swift
//  KidSpark Academy
//
//  Age-tier colour themes.
//  Spark Starters (4-6)   → warm, bright, primary colours — very playful
//  Junior Learners (7-9)  → vibrant mid-range palette
//  Academy Scholars (10-13) → cooler, richer tones — still engaging
//

import SwiftUI

struct KidTheme {
    let primary:   Color
    let secondary: Color
    let accent:    Color
    let bg:        Color
    let gradient:  [Color]    // used for hero headers and cards
    let buttonGradient: [Color]
    let xpBarGradient:  [Color]
    let stars: [Color]        // confetti / sparkle colours
}

extension AgeTier {
    var theme: KidTheme {
        switch self {

        // ── Spark Starters 4-6: warm rainbow burst ───────────────────────
        case .sparkStarters:
            return KidTheme(
                primary:   Color(red: 0.98, green: 0.35, blue: 0.47),   // hot pink/coral
                secondary: Color(red: 1.00, green: 0.78, blue: 0.10),   // bright sunshine yellow
                accent:    Color(red: 0.48, green: 0.82, blue: 0.20),   // lime green
                bg:        Color(red: 1.00, green: 0.96, blue: 0.97),   // soft rose white
                gradient:  [
                    Color(red: 1.00, green: 0.45, blue: 0.55),
                    Color(red: 1.00, green: 0.65, blue: 0.20),
                    Color(red: 1.00, green: 0.85, blue: 0.10),
                ],
                buttonGradient: [
                    Color(red: 1.00, green: 0.40, blue: 0.52),
                    Color(red: 1.00, green: 0.60, blue: 0.15),
                ],
                xpBarGradient: [
                    Color(red: 1.00, green: 0.45, blue: 0.55),
                    Color(red: 1.00, green: 0.80, blue: 0.10),
                ],
                stars: [.pink, .yellow, .orange, Color(red: 0.48, green: 0.82, blue: 0.20), .white]
            )

        // ── Junior Learners 7-9: vibrant purple-blue-orange ──────────────
        case .juniorLearners:
            return KidTheme(
                primary:   Color(red: 0.49, green: 0.23, blue: 0.96),   // electric violet
                secondary: Color(red: 1.00, green: 0.60, blue: 0.05),   // vivid amber
                accent:    Color(red: 0.06, green: 0.75, blue: 0.60),   // teal-green
                bg:        Color(red: 0.97, green: 0.95, blue: 1.00),   // lavender white
                gradient:  [
                    Color(red: 0.49, green: 0.23, blue: 0.96),
                    Color(red: 0.24, green: 0.55, blue: 0.99),
                    Color(red: 0.06, green: 0.75, blue: 0.86),
                ],
                buttonGradient: [
                    Color(red: 0.54, green: 0.25, blue: 0.99),
                    Color(red: 0.28, green: 0.58, blue: 1.00),
                ],
                xpBarGradient: [
                    Color(red: 0.49, green: 0.23, blue: 0.96),
                    Color(red: 0.06, green: 0.75, blue: 0.86),
                ],
                stars: [Color(red: 0.49, green: 0.23, blue: 0.96), .cyan, .orange, .mint, .white]
            )

        // ── Academy Scholars 10-13: deep indigo + teal + gold ────────────
        case .academyScholars:
            return KidTheme(
                primary:   Color(red: 0.24, green: 0.18, blue: 0.82),   // deep royal blue
                secondary: Color(red: 0.98, green: 0.75, blue: 0.14),   // rich gold
                accent:    Color(red: 0.05, green: 0.67, blue: 0.75),   // deep teal
                bg:        Color(red: 0.95, green: 0.96, blue: 1.00),   // cool blue-white
                gradient:  [
                    Color(red: 0.24, green: 0.18, blue: 0.82),
                    Color(red: 0.13, green: 0.42, blue: 0.84),
                    Color(red: 0.05, green: 0.67, blue: 0.75),
                ],
                buttonGradient: [
                    Color(red: 0.24, green: 0.18, blue: 0.82),
                    Color(red: 0.13, green: 0.42, blue: 0.84),
                ],
                xpBarGradient: [
                    Color(red: 0.24, green: 0.18, blue: 0.82),
                    Color(red: 0.98, green: 0.75, blue: 0.14),
                ],
                stars: [Color(red: 0.24, green: 0.18, blue: 0.82), .cyan, Color(red: 0.98, green: 0.75, blue: 0.14), .white]
            )
        }
    }
}

// MARK: - Environment Key

private struct KidThemeKey: EnvironmentKey {
    static let defaultValue = AgeTier.juniorLearners.theme
}

extension EnvironmentValues {
    var kidTheme: KidTheme {
        get { self[KidThemeKey.self] }
        set { self[KidThemeKey.self] = newValue }
    }
}

extension View {
    /// Injects the age-appropriate theme into the SwiftUI environment.
    func kidTheme(_ tier: AgeTier) -> some View {
        environment(\.kidTheme, tier.theme)
    }
}
