//
//  PersistenceManager.swift
//  CoakChat
//
//

import Foundation

class PersistenceManager {
    static let shared = PersistenceManager()
    
    private init() {}
    
    private var documentsDirectory: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
    
    private var chatsFileURL: URL {
        documentsDirectory.appendingPathComponent("chats.json")
    }
    
    private var profileImageURL: URL {
        documentsDirectory.appendingPathComponent("profile_picture.jpg")
    }
    
    // MARK: - Chats Persistence
    
    func saveChats(_ chats: [Chat]) {
        do {
            let data = try JSONEncoder().encode(chats)
            try data.write(to: chatsFileURL, options: [.atomic, .completeFileProtection])
            print("Chats saved successfully.")
        } catch {
            print("Failed to save chats: \(error)")
        }
    }
    
    func loadChats() -> [Chat] {
        guard FileManager.default.fileExists(atPath: chatsFileURL.path) else {
            return []
        }
        
        do {
            let data = try Data(contentsOf: chatsFileURL)
            let chats = try JSONDecoder().decode([Chat].self, from: data)
            return chats.sorted(by: { $0.lastActivity > $1.lastActivity })
        } catch {
            print("Failed to load chats, returning empty list: \(error)")
            return []
        }
    }
    
    // MARK: - Profile Image Persistence
    
    func saveProfilePicture(data: Data) {
        do {
            try data.write(to: profileImageURL, options: [.atomic])
            print("Profile picture saved successfully.")
        } catch {
            print("Failed to save profile picture: \(error)")
        }
    }
    
    func loadProfilePicture() -> Data? {
        guard FileManager.default.fileExists(atPath: profileImageURL.path) else {
            return nil
        }
        
        do {
            return try Data(contentsOf: profileImageURL)
        } catch {
            print("Failed to load profile picture: \(error)")
            return nil
        }
    }
    
    func deleteProfilePicture() {
        if FileManager.default.fileExists(atPath: profileImageURL.path) {
            do {
                try FileManager.default.removeItem(at: profileImageURL)
                print("Profile picture deleted successfully.")
            } catch {
                print("Failed to delete profile picture: \(error)")
            }
        }
    }
}
