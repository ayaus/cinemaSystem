//
//  ThickAuthFieldStyle.swift
//  CinemaSystem
//
//  Created by Ayaulym Serikova on 19.05.2025.
//


import SwiftUI

struct ThickAuthFieldStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding()
            .background(Color.white.opacity(0.2))
            .cornerRadius(12)
            .foregroundColor(.white)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.white.opacity(0.5), lineWidth: 1.5)
            )
            .shadow(color: .black.opacity(0.4), radius: 6, x: 0, y: 5)
    }
}

// Быстрое использование: .modifier(ThickAuthFieldStyle())
extension View {
    func thickAuthField() -> some View {
        self.modifier(ThickAuthFieldStyle())
    }
}
