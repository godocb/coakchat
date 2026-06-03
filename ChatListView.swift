//
//  ChatListView.swift
//  CoakChat
//
//

import SwiftUI

struct ChatListView: View {
    @AppStorage("userName") private var userName = ""
    @State private var chats: [Chat] = []
    
    @State private var showAIPicker = false
    @State private var showSettings = false
    
    // Navigation State
    @State private var navigationPath = NavigationPath()
    
    // User profile image loaded state
    @State private var userProfileImageData: Data? = nil
    
    var body: some View {
        NavigationStack(path: $navigationPath) {
            ZStack {
                // Telegram deep blue-black background
                TelegramTheme.darkBackground
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Custom Navigation Bar
                    customNavigationBar
                    
                    if chats.isEmpty {
                        // Empty State: "no chats yet :("
                        emptyStateView
                    } else {
                        // Active chats list
                        chatListContent
                    }
                }
                .navigationDestination(for: Chat.self) { chat in
                    ChatDetailView(chat: chat, onChatUpdated: { updatedChat in
                        updateChat(updatedChat)
                    })
                }
            }
            .sheet(isPresented: $showAIPicker) {
                AIPickerSheet(onSelect: { selectedAI in
                    startNewChat(with: selectedAI)
                })
            }
            .sheet(isPresented: $showSettings) {
                ProfileSettingsView()
                    .onDisappear {
                        // Reload profile image and details in case they changed
                        loadUserData()
                    }
            }
            .onAppear {
                loadUserData()
            }
        }
        .preferredColorScheme(.dark)
    }
    
    // MARK: - Navigation Bar Component
    private var customNavigationBar: some View {
        HStack {
            // Left Action: Plus Button to start chat
            Button(action: { showAIPicker = true }) {
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.08))
                        .frame(width: 42, height: 42)
                    
                    Image(systemName: "plus")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(Color(hex: "#2A9DF4"))
                }
            }
            
            Spacer()
            
            // App Title
            Text("CoakChat")
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .foregroundColor(.white)
            
            Spacer()
            
            // Right Action: User Profile Thumbnail
            Button(action: { showSettings = true }) {
                ZStack {
                    if let imgData = userProfileImageData, let platformImage = PlatformImage(data: imgData) {
                        #if canImport(UIKit)
                        Image(uiImage: platformImage)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 42, height: 42)
                            .clipShape(Circle())
                        #elseif canImport(AppKit)
                        Image(nsImage: platformImage)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 42, height: 42)
                            .clipShape(Circle())
                        #endif
                    } else {
                        Circle()
                            .fill(TelegramTheme.darkAccentGradient)
                            .frame(width: 42, height: 42)
                        
                        Text(String(userName.prefix(1)).uppercased())
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.white)
                    }
                }
                .overlay(
                    Circle()
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                )
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(
            TelegramTheme.darkSecondaryBackground
                .ignoresSafeArea(edges: .top)
        )
        .overlay(
            Rectangle()
                .fill(Color.white.opacity(0.05))
                .frame(height: 1),
            alignment: .bottom
        )
    }
    
    // MARK: - Empty State View
    private var emptyStateView: some View {
        VStack(spacing: 24) {
            Spacer()
            
            // Visual illustration with dynamic gradient sphere
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: "#00C6FF")?.opacity(0.1) ?? .clear, Color(hex: "#0072FF")?.opacity(0.05) ?? .clear],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 180, height: 180)
                    .blur(radius: 10)
                
                Image(systemName: "bubble.left.and.bubble.right.fill")
                    .font(.system(size: 72))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color(hex: "#2A9DF4") ?? .blue, Color(hex: "#7209B7") ?? .purple],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .shadow(color: (Color(hex: "#2A9DF4") ?? .blue).opacity(0.3), radius: 10)
            }
            
            VStack(spacing: 8) {
                Text("no chats yet :(")
                    .font(.system(size: 20, weight: .semibold, design: .rounded))
                    .foregroundColor(.white)
                
                Text("Tap the plus button or the button below to start a chat with an AI personality.")
                    .font(.system(size: 14))
                    .foregroundColor(TelegramTheme.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 48)
            }
            
            Button(action: { showAIPicker = true }) {
                Text("Explore Personalities")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 28)
                    .padding(.vertical, 14)
                    .background(
                        LinearGradient(
                            colors: [Color(hex: "#2A9DF4") ?? .blue, Color(hex: "#1072B4") ?? .blue],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(24)
                    .shadow(color: (Color(hex: "#2A9DF4") ?? .blue).opacity(0.4), radius: 8)
            }
            
            Spacer()
            Spacer()
        }
    }
    
    // MARK: - Active Chat List
    private var chatListContent: some View {
        List {
            ForEach(chats) { chat in
                Button(action: {
                    navigationPath.append(chat)
                }) {
                    HStack(spacing: 16) {
                        // AI Avatar representation
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [chat.personality.gradientStart, chat.personality.gradientEnd],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 54, height: 54)
                            
                            Text(chat.personality.emoji)
                                .font(.system(size: 24))
                        }
                        
                        VStack(alignment: .leading, spacing: 5) {
                            HStack {
                                Text(chat.personality.name)
                                    .font(.system(size: 17, weight: .bold, design: .rounded))
                                    .foregroundColor(.white)
                                
                                Spacer()
                                
                                // Time of last activity
                                Text(formatTime(chat.lastActivity))
                                    .font(.system(size: 12))
                                    .foregroundColor(TelegramTheme.textSecondary)
                            }
                            
                            // Last message preview
                            Text(chat.messages.last?.text ?? "Start a conversation...")
                                .font(.system(size: 14))
                                .foregroundColor(TelegramTheme.textSecondary)
                                .lineLimit(1)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                    .padding(.vertical, 4)
                }
                .listRowBackground(TelegramTheme.darkBackground)
                .listRowSeparatorTint(Color.white.opacity(0.06))
            }
            .onDelete(perform: deleteChat)
        }
        .listStyle(.plain)
        .background(TelegramTheme.darkBackground)
    }
    
    // MARK: - Helper Actions
    
    private func loadUserData() {
        // Load chats and profile image from local sandbox storage
        chats = PersistenceManager.shared.loadChats()
        userProfileImageData = PersistenceManager.shared.loadProfilePicture()
    }
    
    private func startNewChat(with personality: AIPersonality) {
        // Check if chat with this AI already exists
        if let existingChat = chats.first(where: { $0.personality.name == personality.name }) {
            // Navigate to existing chat
            navigationPath.append(existingChat)
        } else {
            // Create a brand new chat session
            let newChat = Chat(
                id: UUID(),
                personality: personality,
                messages: [],
                lastActivity: Date()
            )
            
            chats.insert(newChat, at: 0)
            PersistenceManager.shared.saveChats(chats)
            
            // Navigate to newly created chat
            navigationPath.append(newChat)
        }
    }
    
    private func updateChat(_ updatedChat: Chat) {
        if let idx = chats.firstIndex(where: { $0.id == updatedChat.id }) {
            chats[idx] = updatedChat
            // Re-sort chats so the most active is at the top
            chats.sort(by: { $0.lastActivity > $1.lastActivity })
            PersistenceManager.shared.saveChats(chats)
        }
    }
    
    private func deleteChat(at offsets: IndexSet) {
        chats.remove(atOffsets: offsets)
        PersistenceManager.shared.saveChats(chats)
    }
    
    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        if Calendar.current.isDateInToday(date) {
            formatter.dateFormat = "HH:mm"
        } else if Calendar.current.isDateInYesterday(date) {
            return "Yesterday"
        } else {
            formatter.dateFormat = "dd/MM"
        }
        return formatter.string(from: date)
    }
}
