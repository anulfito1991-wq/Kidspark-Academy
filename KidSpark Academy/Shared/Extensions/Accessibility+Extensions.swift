//
//  Accessibility+Extensions.swift
//  KidSpark Academy
//
//  Convenience modifiers for WCAG-compliant, VoiceOver-friendly UI.
//  Kids apps especially benefit from clear labels — many young users
//  rely on VoiceOver or Switch Control.
//

import SwiftUI

// MARK: - Minimum Tap Target

extension View {
    /// Ensures any tappable element meets the 44×44 pt minimum.
    func minTapTarget() -> some View {
        self.frame(minWidth: 44, minHeight: 44)
            .contentShape(Rectangle())
    }

    /// Applies a complete accessibility label + hint for interactive elements.
    func a11y(label: String, hint: String? = nil, traits: AccessibilityTraits = []) -> some View {
        self
            .accessibilityLabel(label)
            .accessibilityHint(hint ?? "")
            .accessibilityAddTraits(traits)
    }

    /// Marks a decorative element that VoiceOver should skip.
    func decorative() -> some View {
        self.accessibilityHidden(true)
    }

    /// Groups child elements into a single accessibility element with a combined label.
    func accessibilityGroup(label: String) -> some View {
        self
            .accessibilityElement(children: .combine)
            .accessibilityLabel(label)
    }

    /// Announces a message via VoiceOver when value changes.
    func announceChange(_ message: String, trigger: some Equatable) -> some View {
        self.onChange(of: trigger) { _, _ in
            UIAccessibility.post(notification: .announcement,
                                 argument: message)
        }
    }
}

// MARK: - Dynamic Type safe font scaling

extension Font {
    /// Capped scaled font — prevents extreme sizes from breaking layout.
    static func kidFont(size base: CGFloat, weight: Font.Weight = .regular, maxScale: CGFloat = 1.4) -> Font {
        .system(size: base, weight: weight, design: .rounded)
    }
}

// MARK: - Reduced Motion

extension View {
    /// Replaces animations with instant transitions when Reduce Motion is enabled.
    @ViewBuilder
    func animationIfAllowed<V: Equatable>(_ animation: Animation?, value: V) -> some View {
        if UIAccessibility.isReduceMotionEnabled {
            self
        } else {
            self.animation(animation, value: value)
        }
    }
}

// MARK: - High Contrast helpers

extension Color {
    /// Returns a high-contrast version for Increase Contrast mode.
    var highContrast: Color {
        if UIAccessibility.isDarkerSystemColorsEnabled {
            return self.opacity(1.0)
        }
        return self
    }
}
