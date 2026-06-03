//
//  ProfileSettingsView.swift
//  CoakChat
//
//

import SwiftUI
import PhotosUI

struct ProfileSettingsView: View {
    @Environment(\.dismiss) private var dismiss
    
    @AppStorage("userName") private var userName = ""
    @AppStorage("geminiAPIKey") private var geminiAPIKey = ""
    @AppStorage("isOnboarded") private var isOnboarded = false
    
    @State private var inputName = ""
    @State private var inputAPIKey = ""
    @State private var selectedItem: PhotosPickerItem? = nil
    @State private var profileImageData: Data? = nil
    
    // Alert state
    @State private var showingResetAlert = false
    
    var body: some View {
        ZStack {
            TelegramTheme.darkBackground
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    // Header Bar
                    HStack {
                        Text("Settings")
                            .font(.system(size: 24, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                        
                        Spacer()
                        
                        Button("Done") {
                            saveChanges()
                            dismiss()
                        }
                        .fontWeight(.semibold)
                        .foregroundColor(Color(hex: "#2A9DF4"))
                    }
                    .padding(.top, 24)
                    
                    // Profile Image Selector
                    VStack(spacing: 12) {
                        ZStack {
                            if let profileImageData = profileImageData, let platformImage = PlatformImage(data: profileImageData) {
                                #if canImport(UIKit)
                                Image(uiImage: platformImage)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 100, height: 100)
                                    .clipShape(Circle())
                                #elseif canImport(AppKit)
                                Image(nsImage: platformImage)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 100, height: 100)
                                    .clipShape(Circle())
                                #endif
                            } else {
                                Circle()
                                    .fill(Color.gray)
                                    .frame(width: 100, height: 100)
                            }
                        }
                        .overlay(
                            Circle()
                                .stroke(Color.white.opacity(0.3), lineWidth: 3)
                        )
                        .shadow(radius: 6)
                        
                        PhotosPicker(selection: $selectedItem, matching: .images) {
                            Text("Change Profile Picture")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(Color(hex: "#2A9DF4"))
                        }
                        .onChange(of: selectedItem) { newItem in
                            Task {
                                if let data = try? await newItem?.loadTransferable(type: Data.self) {
                                    self.profileImageData = data
                                    PersistenceManager.shared.saveProfilePicture(data: data)
                                }
                            }
                        }
                    }
                    .padding(.vertical, 16)
                    
                    // Name and Key Configuration Card
                    VStack(spacing: 20) {
                        // Name Input
                        VStack(spacing: 8) {
                            Text("YOUR NAME")
                                .font(.caption2)
                                .fontWeight(.semibold)
                                .foregroundColor(TelegramTheme.textSecondary)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            
                            HStack {
                                Image(systemName: "person.fill")
                                    .foregroundColor(TelegramTheme.textSecondary)
                                TextField("Enter your name", text: $inputName)
                                    .foregroundColor(.white)
                                    .autocorrectionDisabled()
                            }
                            .padding()
                            .background(Color.black.opacity(0.2))
                            .cornerRadius(12)
                        }
                        
                        // API Key Input
                        VStack(spacing: 8) {
                            HStack {
                                Text("GEMINI API KEY")
                                    .font(.caption2)
                                    .fontWeight(.semibold)
                                    .foregroundColor(TelegramTheme.textSecondary)
                                Spacer()
                                Link(destination: URL(string: "https://aistudio.google.com/app/apikey")!) {
                                    Text("Get Key ↗")
                                        .font(.caption2)
                                        .foregroundColor(Color(hex: "#2A9DF4"))
                                }
                            }
                            
                            HStack {
                                Image(systemName: "key.fill")
                                    .foregroundColor(TelegramTheme.textSecondary)
                                SecureField("AIzaSy...", text: $inputAPIKey)
                                    .foregroundColor(.white)
                                    .autocorrectionDisabled()
                                    .textInputAutocapitalization(.never)
                            }
                            .padding()
                            .background(Color.black.opacity(0.2))
                            .cornerRadius(12)
                        }
                    }
                    .padding(20)
                    .glassmorphic(opacity: 0.08, cornerRadius: 20)
                    
                    // Bottom actions
                    VStack(spacing: 12) {
                        // Reset App Button
                        Button(action: { showingResetAlert = true }) {
                            HStack {
                                Image(systemName: "trash.fill")
                                Text("Reset Account & Chats")
                            }
                            .foregroundColor(.red)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(Color.red.opacity(0.1))
                            .cornerRadius(14)
                        }
                    }
                    .padding(.top, 16)
                    
                    Spacer()
                }
                .padding(.horizontal, 24)
            }
        }
        .preferredColorScheme(.dark)
        .onAppear {
            inputName = userName
            inputAPIKey = geminiAPIKey
            profileImageData = PersistenceManager.shared.loadProfilePicture()
        }
        .alert("Reset Account?", isPresented: $showingResetAlert) {
            Button("Delete Everything", role: .destructive) {
                resetAllData()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This will permanently delete your profile information, profile picture, API Key, and all active chat histories. This action cannot be undone.")
        }
    }
    
    private func saveChanges() {
        let trimmedName = inputName.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmedName.isEmpty {
            userName = trimmedName
        }
        geminiAPIKey = inputAPIKey.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    private func resetAllData() {
        // Clear User Defaults
        userName = ""
        geminiAPIKey = ""
        isOnboarded = false
        
        // Remove files
        PersistenceManager.shared.deleteProfilePicture()
        PersistenceManager.shared.saveChats([])
        
        dismiss()
    }
}
