//
//  CoakChatApp.swift
//  CoakChat
//
//  Created by Hugo on 02/06/2026.
//

import SwiftUI

@main
struct CoakChatApp: App {
    @AppStorage("isOnboarded") private var isOnboarded = false
    
    var body: some Scene {
        WindowGroup {
            if isOnboarded {
                ChatListView()
            } else {
                OnboardingView()
            }
        }
    }
}
