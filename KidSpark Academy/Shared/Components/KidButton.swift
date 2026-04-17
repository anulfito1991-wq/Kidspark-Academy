//
//  KidButton.swift
//  KidSpark Academy
//
//  Large, accessible, rounded button sized for small fingers.
//  Gradient fill with a satisfying spring bounce on press.
//

import SwiftUI

// MARK: - KidButton

struct KidButton: View {
    let title: String
    let color: Color
    let icon: String?
    let action: () -> Void

    /// Backward-compatible init — `icon` defaults to nil so existing call sites compile unchanged.
    init(title: String, color: Color, icon: String? = nil, action: @escaping () -> Void) {
        self.title  = title
        self.color  = color
        self.icon   = icon
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let icon {
                    Image(systemName: icon)
                        .font(.body.bold())
                }
                Text(title)
                    .font(.title3.bold())
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .background(
                LinearGradient(
                    colors: [color, color.opacity(0.78)],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .shadow(color: color.opacity(0.40), radius: 8, y: 4)
        }
        .buttonStyle(BounceButtonStyle())
        .accessibilityLabel(title)
        .accessibilityAddTraits(.isButton)
        .minTapTarget()
    }
}

// MARK: - Bounce Button Style

/// Drives a subtle spring scale-down on press — works for any button in the app.
struct BounceButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .animation(.spring(response: 0.25, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

// MARK: - Preview

#Preview {
    VStack(spacing: 16) {
        KidButton(title: "Start Lesson",  color: .brandPrimary,  icon: "play.fill") { }
        KidButton(title: "Try Again",     color: Color(red: 1.0, green: 0.45, blue: 0.15)) { }
        KidButton(title: "Go Premium",    color: Color(red: 0.49, green: 0.23, blue: 0.96)) { }
        KidButton(title: "Next",          color: .brandAccent,   icon: "arrow.right") { }
    }
    .padding()
    .background(Color.brandBackground)
}
