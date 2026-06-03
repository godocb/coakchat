//
//  Models.swift
//  CoakChat
//
//

import Foundation
import SwiftUI

#if canImport(UIKit)
import UIKit
typealias PlatformImage = UIImage
#elseif canImport(AppKit)
import AppKit
typealias PlatformImage = NSImage
#endif


enum SenderType: String, Codable {
    case user
    case ai
}

struct Message: Identifiable, Codable, Equatable, Hashable {
    var id = UUID()
    let sender: SenderType
    let text: String
    let timestamp: Date
}

struct AIPersonality: Identifiable, Codable, Equatable, Hashable {
    var id: String { name }
    let name: String
    let subtitle: String
    let emoji: String
    let systemPrompt: String
    
    // Custom coding keys to avoid saving complex SwiftUI Colors
    let gradientStartHex: String
    let gradientEndHex: String
    
    var gradientStart: Color {
        Color(hex: gradientStartHex) ?? .blue
    }
    
    var gradientEnd: Color {
        Color(hex: gradientEndHex) ?? .purple
    }
}

struct Chat: Identifiable, Codable, Equatable, Hashable {
    let id: UUID
    let personality: AIPersonality
    var messages: [Message]
    var lastActivity: Date
}

// Helper extension to handle Hex colors easily
extension Color {
    init?(hex: String) {
        var hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        hexSanitized = hexSanitized.replacingOccurrences(of: "#", with: "")
        
        var rgb: UInt64 = 0
        
        var r: Double = 0.0
        var g: Double = 0.0
        var b: Double = 0.0
        var a: Double = 1.0
        
        let length = hexSanitized.count
        
        guard Scanner(string: hexSanitized).scanHexInt64(&rgb) else { return nil }
        
        if length == 6 {
            r = Double((rgb & 0xFF0000) >> 16) / 255.0
            g = Double((rgb & 0x00FF00) >> 8) / 255.0
            b = Double(rgb & 0x0000FF) / 255.0
        } else if length == 8 {
            r = Double((rgb & 0xFF000000) >> 24) / 255.0
            g = Double((rgb & 0x00FF0000) >> 16) / 255.0
            b = Double((rgb & 0x0000FF00) >> 8) / 255.0
            a = Double(rgb & 0x000000FF) / 255.0
        } else {
            return nil
        }
        
        self.init(red: r, green: g, blue: b, opacity: a)
    }
}
