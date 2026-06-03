//
//  TelegramTheme.swift
//  CoakChat
//
//

import SwiftUI

struct TelegramTheme {
    // Colors
    static let darkBackground = Color(hex: "#0E1621") ?? Color.black
    static let darkSecondaryBackground = Color(hex: "#17212B") ?? Color(white: 0.1)
    static let darkAccent = Color(hex: "#2481CC") ?? Color.blue
    static let darkAccentGradient = LinearGradient(
        colors: [Color(hex: "#2A9DF4") ?? .blue, Color(hex: "#128C7E") ?? .teal],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    // Telegram-style gradients
    static let premiumGradients: [LinearGradient] = [
        LinearGradient(colors: [Color(hex: "#00C6FF") ?? .cyan, Color(hex: "#0072FF") ?? .blue], startPoint: .topLeading, endPoint: .bottomTrailing),
        LinearGradient(colors: [Color(hex: "#F72585") ?? .pink, Color(hex: "#7209B7") ?? .purple], startPoint: .topLeading, endPoint: .bottomTrailing),
        LinearGradient(colors: [Color(hex: "#FF9F0A") ?? .orange, Color(hex: "#FF3B30") ?? .red], startPoint: .topLeading, endPoint: .bottomTrailing),
        LinearGradient(colors: [Color(hex: "#34C759") ?? .green, Color(hex: "#00C6FF") ?? .blue], startPoint: .topLeading, endPoint: .bottomTrailing)
    ]
    
    // User bubble gradient (Vibrant Telegram blue-teal or sleek electric blue)
    static let userMessageGradient = LinearGradient(
        colors: [Color(hex: "#24A1DE") ?? .blue, Color(hex: "#1072B4") ?? .blue],
        startPoint: .top,
        endPoint: .bottom
    )
    
    static let aiBubbleBg = Color(hex: "#182533") ?? Color(white: 0.15)
    static let inputBg = Color(hex: "#17212B") ?? Color(white: 0.1)
    
    static let textPrimary = Color.white
    static let textSecondary = Color(hex: "#7F91A4") ?? Color.gray
    
        // Glassmorphism modifier
    struct GlassmorphicCard: ViewModifier {
        var opacity: Double = 0.08
        var cornerRadius: CGFloat = 16
        
        func body(content: Content) -> some View {
            content
                .background(
                    RoundedRectangle(cornerRadius: cornerRadius)
                        .fill(Color.white.opacity(opacity))
                        .background(.ultraThinMaterial)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: cornerRadius)
                        .stroke(
                            LinearGradient(
                                colors: [Color.white.opacity(0.15), Color.clear, Color.white.opacity(0.05)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                )
                .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
        }
    }
}

extension View {
    func glassmorphic(opacity: Double = 0.08, cornerRadius: CGFloat = 16) -> some View {
        self.modifier(TelegramTheme.GlassmorphicCard(opacity: opacity, cornerRadius: cornerRadius))
    }
}

// Telegram custom Chat bubble tail/shape
struct MessageBubbleShape: Shape {
    let isUser: Bool
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let radius: CGFloat = 16
        
        if isUser {
            // Right-aligned bubble shape with a small tail
            path.addRoundedRect(
                in: CGRect(x: rect.minX, y: rect.minY, width: rect.width - 4, height: rect.height),
                cornerSize: CGSize(width: radius, height: radius)
            )
            // Draw custom right tail if desired
        } else {
            // Left-aligned bubble shape
            path.addRoundedRect(
                in: CGRect(x: rect.minX + 4, y: rect.minY, width: rect.width - 4, height: rect.height),
                cornerSize: CGSize(width: radius, height: radius)
            )
        }
        
        return path
    }
}

// Animated Typing dots indicator
struct TypingIndicatorView: View {
    @State private var animate1 = false
    @State private var animate2 = false
    @State private var animate3 = false
    
    var body: some View {
        HStack(spacing: 4) {
            Circle()
                .fill(TelegramTheme.textSecondary)
                .frame(width: 6, height: 6)
                .scaleEffect(animate1 ? 1.5 : 0.8)
                .animation(Animation.easeInOut(duration: 0.6).repeatForever(autoreverses: true), value: animate1)
            Circle()
                .fill(TelegramTheme.textSecondary)
                .frame(width: 6, height: 6)
                .scaleEffect(animate2 ? 1.5 : 0.8)
                .animation(Animation.easeInOut(duration: 0.6).repeatForever(autoreverses: true).delay(0.2), value: animate2)
            Circle()
                .fill(TelegramTheme.textSecondary)
                .frame(width: 6, height: 6)
                .scaleEffect(animate3 ? 1.5 : 0.8)
                .animation(Animation.easeInOut(duration: 0.6).repeatForever(autoreverses: true).delay(0.4), value: animate3)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(TelegramTheme.aiBubbleBg)
        .cornerRadius(12)
        .onAppear {
            animate1 = true
            animate2 = true
            animate3 = true
        }
    }
}
