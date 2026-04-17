//
//  View+Extensions.swift
//  KidSpark Academy
//

import SwiftUI

extension View {
    /// Applies a standard card style used throughout the app.
    func kidCardStyle() -> some View {
        self
            .padding()
            .background(Color(.systemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .shadow(color: .black.opacity(0.05), radius: 6)
    }

    /// Conditionally applies a modifier.
    @ViewBuilder
    func `if`<Transform: View>(_ condition: Bool, transform: (Self) -> Transform) -> some View {
        if condition { transform(self) } else { self }
    }
}
