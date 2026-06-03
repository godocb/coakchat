//
//  OnboardingView.swift
//  CoakChat
//
//

import SwiftUI
import PhotosUI

struct OnboardingView: View {
    @AppStorage("userName") private var userName = ""
    @AppStorage("geminiAPIKey") private var geminiAPIKey = ""
    @AppStorage("isOnboarded") private var isOnboarded = false
    
    @State private var inputName = ""
    @State private var inputAPIKey = ""
    @State private var selectedItem: PhotosPickerItem? = nil
    @State private var profileImageData: Data? = nil
    
    // Gradient animation states
    @State private var gradientStart = UnitPoint.topLeading
    @State private var gradientEnd = UnitPoint.bottomTrailing
    
    var body: some View {
        ZStack {
            // Animated Premium Background
            LinearGradient(
                colors: [
                    Color(hex: "#0E1621") ?? .black,
                    Color(hex: "#102334") ?? .black,
                    Color(hex: "#1B2A3E") ?? .blue
                ],
                startPoint: gradientStart,
                endPoint: gradientEnd
            )
            .ignoresSafeArea()
            .onAppear {
                withAnimation(Animation.linear(duration: 8.0).repeatForever(autoreverses: true)) {
                    gradientStart = .topTrailing
                    gradientEnd = .bottomLeading
                }
            }
            
            ScrollView {
                VStack(spacing: 28) {
                    Spacer().frame(height: 20)
                    
                    // Logo Section
                    VStack(spacing: 8) {
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [Color(hex: "#00C6FF") ?? .blue, Color(hex: "#7209B7") ?? .purple],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 80, height: 80)
                                .shadow(color: (Color(hex: "#00C6FF") ?? .blue).opacity(0.5), radius: 15)
                            
                            Image(systemName: "paperplane.fill")
                                .font(.system(size: 36, weight: .bold))
                                .foregroundColor(.white)
                        }
                        
                        Text("CoakChat")
                            .font(.system(size: 34, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .shadow(radius: 5)
                        
                        Text("Experience Gemini AI with beautiful Telegram aesthetics")
                            .font(.subheadline)
                            .foregroundColor(TelegramTheme.textSecondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 32)
                    }
                    
                    // Main Glassmorphic Card
                    VStack(spacing: 24) {
                        // Profile Picture Section
                        VStack(spacing: 12) {
                            Text("PROFILE PICTURE")
                                .font(.caption2)
                                .fontWeight(.semibold)
                                .foregroundColor(TelegramTheme.textSecondary)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            
                            HStack(spacing: 16) {
                                // Avatar Display
                                ZStack {
                                    if let profileImageData = profileImageData, let platformImage = PlatformImage(data: profileImageData) {
                                        #if canImport(UIKit)
                                        Image(uiImage: platformImage)
                                            .resizable()
                                            .scaledToFill()
                                            .frame(width: 80, height: 80)
                                            .clipShape(Circle())
                                        #elseif canImport(AppKit)
                                        Image(nsImage: platformImage)
                                            .resizable()
                                            .scaledToFill()
                                            .frame(width: 80, height: 80)
                                            .clipShape(Circle())
                                        #endif
                                    } else {
                                        Circle()
                                            .fill(
                                                LinearGradient(
                                                    colors: [Color(hex: "#FF416C") ?? .red, Color(hex: "#FF4B2B") ?? .orange],
                                                    startPoint: .topLeading,
                                                    endPoint: .bottomTrailing
                                                )
                                            )
                                            .frame(width: 80, height: 80)
                                        
                                        // Initials or placeholder
                                        Text(inputName.isEmpty ? "?" : String(inputName.prefix(2)).uppercased())
                                            .font(.system(size: 28, weight: .bold, design: .rounded))
                                            .foregroundColor(.white)
                                    }
                                }
                                .overlay(
                                    Circle()
                                        .stroke(Color.white.opacity(0.3), lineWidth: 2)
                                )
                                .shadow(radius: 5)
                                
                                // Photo Selector Button
                                PhotosPicker(selection: $selectedItem, matching: .images) {
                                    HStack {
                                        Image(systemName: "photo.on.rectangle.angled")
                                        Text(profileImageData == nil ? "Choose Photo" : "Change Photo")
                                    }
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 10)
                                    .background(Color.white.opacity(0.12))
                                    .cornerRadius(10)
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
                        }
                        
                        // User Name Section
                        VStack(spacing: 8) {
                            Text("YOUR NAME")
                                .font(.caption2)
                                .fontWeight(.semibold)
                                .foregroundColor(TelegramTheme.textSecondary)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            
                            HStack {
                                Image(systemName: "person.fill")
                                    .foregroundColor(TelegramTheme.textSecondary)
                                TextField("Enter your name...", text: $inputName)
                                    .foregroundColor(.white)
                                    .autocorrectionDisabled()
                            }
                            .padding()
                            .background(Color.black.opacity(0.2))
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.white.opacity(0.1), lineWidth: 1)
                            )
                        }
                        
                        // API Key Section
                        VStack(spacing: 8) {
                            HStack {
                                Text("GEMINI API KEY")
                                    .font(.caption2)
                                    .fontWeight(.semibold)
                                    .foregroundColor(TelegramTheme.textSecondary)
                                Spacer()
                                Link(destination: URL(string: "https://aistudio.google.com/app/apikey")!) {
                                    HStack(spacing: 3) {
                                        Text("Get Key")
                                        Image(systemName: "arrow.up.right")
                                    }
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
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.white.opacity(0.1), lineWidth: 1)
                            )
                            
                            Text("Your key is stored securely on device and used only for requests to Google Gemini.")
                                .font(.system(size: 11))
                                .foregroundColor(TelegramTheme.textSecondary)
                                .multilineTextAlignment(.leading)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                    .padding(24)
                    .glassmorphic(opacity: 0.1, cornerRadius: 20)
                    .padding(.horizontal, 20)
                    
                    // Continue Button
                    Button(action: saveAndProceed) {
                        Text("Let's Chat")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                            .background(
                                LinearGradient(
                                    colors: inputName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                                        ? [Color.gray.opacity(0.3)]
                                        : [Color(hex: "#00C6FF") ?? .blue, Color(hex: "#0072FF") ?? .blue],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(16)
                            .shadow(color: inputName.isEmpty ? .clear : (Color(hex: "#0072FF") ?? .blue).opacity(0.4), radius: 10)
                    }
                    .disabled(inputName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .padding(.horizontal, 20)
                    
                    Spacer().frame(height: 20)
                }
            }
        }
        .preferredColorScheme(.dark)
        .onAppear {
            // Load existing profile details if onboarding is redone
            inputName = userName
            inputAPIKey = geminiAPIKey
            profileImageData = PersistenceManager.shared.loadProfilePicture()
        }
    }
    
    private func saveAndProceed() {
        let trimmedName = inputName.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmedName.isEmpty {
            userName = trimmedName
            geminiAPIKey = inputAPIKey.trimmingCharacters(in: .whitespacesAndNewlines)
            
            withAnimation(.easeInOut(duration: 0.5)) {
                isOnboarded = true
            }
        }
    }
}
