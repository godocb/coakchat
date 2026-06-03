//
//  ChatDetailView.swift
//  CoakChat
//
//

import SwiftUI

struct ChatDetailView: View {
    @Environment(\.dismiss) private var dismiss
    
    // User profile settings for the request
    @AppStorage("userName") private var userName = ""
    @AppStorage("geminiAPIKey") private var geminiAPIKey = ""
    
    @State var chat: Chat
    var onChatUpdated: (Chat) -> Void
    
    @State private var messageText = ""
    @State private var isTyping = false
    @State private var errorMessage: String? = nil
    
    // Auto Scroll identifier
    private let bottomId = "BottomID"
    
    var body: some View {
        ZStack {
            // Telegram chat dark background
            TelegramTheme.darkBackground
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Custom Chat Header
                chatHeaderView
                
                // Message List
                ScrollViewReader { proxy in
                    ScrollView {
                        VStack(spacing: 12) {
                            if chat.messages.isEmpty {
                                welcomeMessageView
                            } else {
                                ForEach(chat.messages) { message in
                                    messageBubble(for: message)
                                        .id(message.id)
                                }
                            }
                            
                            // Typing indicator
                            if isTyping {
                                HStack {
                                    TypingIndicatorView()
                                    Spacer()
                                }
                                .padding(.leading, 16)
                                .id("TypingIndicator")
                            }
                            
                            // Error banner
                            if let errorMsg = errorMessage {
                                errorBannerView(errorMsg)
                                    .id("ErrorBanner")
                            }
                            
                            // Empty spacer that acts as bottom anchor for scrolling
                            Spacer()
                                .frame(height: 1)
                                .id(bottomId)
                        }
                        .padding(.vertical, 16)
                    }
                    .onChange(of: chat.messages) { _ in
                        withAnimation {
                            proxy.scrollTo(bottomId, anchor: .bottom)
                        }
                    }
                    .onChange(of: isTyping) { typing in
                        if typing {
                            withAnimation {
                                proxy.scrollTo("TypingIndicator", anchor: .bottom)
                            }
                        }
                    }
                    .onAppear {
                        // Scroll to bottom when opening the chat
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                            proxy.scrollTo(bottomId, anchor: .bottom)
                        }
                    }
                }
                
                // Bottom Input Composer
                inputComposerView
            }
        }
        .navigationBarBackButtonHidden(true)
    }
    
    // MARK: - Header
    private var chatHeaderView: some View {
        HStack(spacing: 12) {
            // Back Button
            Button(action: { dismiss() }) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(Color(hex: "#2A9DF4"))
            }
            
            // AI Avatar
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [chat.personality.gradientStart, chat.personality.gradientEnd],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 40, height: 40)
                
                Text(chat.personality.emoji)
                    .font(.system(size: 20))
            }
            
            // Name & Status
            VStack(alignment: .leading, spacing: 2) {
                Text(chat.personality.name)
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                
                Text(isTyping ? "typing..." : "online")
                    .font(.system(size: 12))
                    .foregroundColor(isTyping ? Color(hex: "#2A9DF4") : TelegramTheme.textSecondary)
            }
            
            Spacer()
            
            // Info info button/icon
            Image(systemName: "info.circle")
                .foregroundColor(TelegramTheme.textSecondary)
                .font(.system(size: 20))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(TelegramTheme.darkSecondaryBackground.ignoresSafeArea(edges: .top))
        .overlay(
            Rectangle()
                .fill(Color.white.opacity(0.04))
                .frame(height: 1),
            alignment: .bottom
        )
    }
    
    // MARK: - Welcome View
    private var welcomeMessageView: some View {
        VStack(spacing: 12) {
            Spacer().frame(height: 40)
            
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [chat.personality.gradientStart.opacity(0.15), chat.personality.gradientEnd.opacity(0.05)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 100, height: 100)
                
                Text(chat.personality.emoji)
                    .font(.system(size: 50))
            }
            
            Text("Say hi to \(chat.personality.name)!")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.white)
            
            Text("They know you as \(userName) and are ready to chat in character.")
                .font(.system(size: 14))
                .foregroundColor(TelegramTheme.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 48)
            
            Spacer()
        }
    }
    
    // MARK: - Message Bubble Builder
    private func messageBubble(for message: Message) -> some View {
        let isUser = message.sender == .user
        
        return HStack {
            if isUser { Spacer() }
            
            VStack(alignment: isUser ? .trailing : .leading, spacing: 3) {
                Text(message.text)
                    .font(.system(size: 16))
                    .foregroundColor(.white)
                    .textSelection(.enabled)
                
                // Timestamp
                Text(formatMessageTime(message.timestamp))
                    .font(.system(size: 10))
                    .foregroundColor(isUser ? Color.white.opacity(0.6) : TelegramTheme.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(
                isUser ? TelegramTheme.userMessageGradient : LinearGradient(colors: [TelegramTheme.aiBubbleBg], startPoint: .top, endPoint: .bottom)
            )
            .clipShape(MessageBubbleShape(isUser: isUser))
            .shadow(color: Color.black.opacity(isUser ? 0.15 : 0.05), radius: 2, x: 0, y: 1)
            .frame(maxWidth: 290, alignment: isUser ? .trailing : .leading)
            
            if !isUser { Spacer() }
        }
        .padding(.horizontal, 16)
    }
    
    // MARK: - Error Banner View
    private func errorBannerView(_ message: String) -> some View {
        VStack(spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundColor(.yellow)
                Text(message)
                    .font(.system(size: 13))
                    .foregroundColor(.white)
                    .lineLimit(3)
            }
            
            if message.contains("API key") {
                Link(destination: URL(string: "https://aistudio.google.com/app/apikey")!) {
                    Text("Get API Key ↗")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(Color(hex: "#2A9DF4"))
                }
            }
        }
        .padding()
        .background(Color.red.opacity(0.15))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.red.opacity(0.3), lineWidth: 1)
        )
        .padding(.horizontal, 16)
    }
    
    // MARK: - Input Composer View
    private var inputComposerView: some View {
        VStack(spacing: 0) {
            // Divider line
            Rectangle()
                .fill(Color.white.opacity(0.04))
                .frame(height: 1)
            
            HStack(spacing: 12) {
                // Message Field
                TextField("Message", text: $messageText)
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(Color.white.opacity(0.05))
                    .cornerRadius(20)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(Color.white.opacity(0.05), lineWidth: 1)
                    )
                
                // Send Button
                Button(action: sendMessage) {
                    ZStack {
                        Circle()
                            .fill(
                                messageText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                                    ? Color.white.opacity(0.05)
                                    : Color(hex: "#2A9DF4") ?? .blue
                            )
                            .frame(width: 40, height: 40)
                        
                        Image(systemName: "paperplane.fill")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(
                                messageText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                                    ? TelegramTheme.textSecondary
                                    : .white
                            )
                            .offset(x: messageText.isEmpty ? 0 : 1, y: messageText.isEmpty ? 0 : -1)
                    }
                }
                .disabled(messageText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isTyping)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(TelegramTheme.darkSecondaryBackground.ignoresSafeArea(edges: .bottom))
        }
    }
    
    // MARK: - Actions
    
    private func sendMessage() {
        let trimmedMsg = messageText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedMsg.isEmpty else { return }
        
        errorMessage = nil
        messageText = ""
        
        let userMsg = Message(sender: .user, text: trimmedMsg, timestamp: Date())
        chat.messages.append(userMsg)
        chat.lastActivity = Date()
        onChatUpdated(chat)
        
        // Call API
        Task {
            isTyping = true
            
            do {
                let response = try await GeminiClient.shared.generateResponse(
                    apiKey: geminiAPIKey,
                    userName: userName,
                    personality: chat.personality,
                    chatHistory: chat.messages
                )
                
                await MainActor.run {
                    let aiMsg = Message(sender: .ai, text: response, timestamp: Date())
                    chat.messages.append(aiMsg)
                    chat.lastActivity = Date()
                    onChatUpdated(chat)
                    isTyping = false
                }
            } catch {
                await MainActor.run {
                    errorMessage = error.localizedDescription
                    isTyping = false
                }
            }
        }
    }
    
    private func formatMessageTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: date)
    }
}
