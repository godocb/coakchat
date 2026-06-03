//
//  GeminiClient.swift
//  CoakChat
//
//

import Foundation

class GeminiClient {
    static let shared = GeminiClient()
    
    private init() {}
    
    // Structs for request payload mapping
    struct RequestPayload: Encodable {
        let contents: [Content]
        let systemInstruction: SystemInstruction?
        
        struct Content: Encodable {
            let role: String // "user" or "model"
            let parts: [Part]
        }
        
        struct Part: Encodable {
            let text: String
        }
        
        struct SystemInstruction: Encodable {
            let parts: [Part]
        }
    }
    
    // Structs for response payload parsing
    struct ResponsePayload: Decodable {
        struct Candidate: Decodable {
            struct Content: Decodable {
                struct Part: Decodable {
                    let text: String?
                }
                let parts: [Part]?
            }
            let content: Content?
        }
        let candidates: [Candidate]?
    }
    
    func generateResponse(
        apiKey: String,
        userName: String,
        personality: AIPersonality,
        chatHistory: [Message]
    ) async throws -> String {
        guard !apiKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw NSError(domain: "GeminiClient", code: 400, userInfo: [NSLocalizedDescriptionKey: "API Key is empty. Please configure it in Settings."])
        }
        
        // Construct API URL
        let modelName = "gemini-2.5-flash"
        let urlString = "https://generativelanguage.googleapis.com/v1beta/models/\(modelName):generateContent?key=\(apiKey)"
        guard let url = URL(string: urlString) else {
            throw NSError(domain: "GeminiClient", code: 400, userInfo: [NSLocalizedDescriptionKey: "Invalid API URL."])
        }
        
        // Formulate system instruction including user's name
        let customizedSystemPrompt = """
        You are \(personality.name), \(personality.subtitle).
        \(personality.systemPrompt)
        
        The user you are chatting with is named: \(userName). Always address them by their name when appropriate and act strictly within your personality guidelines.
        """
        
        // Convert chatHistory to Gemini API contents
        // Gemini API requires alternating user/model roles and expects "user" and "model"
        var contents: [RequestPayload.Content] = []
        
        // Take last 30 messages to keep context size reasonable and responses fast
        let recentHistory = chatHistory.suffix(30)
        
        for msg in recentHistory {
            let role = msg.sender == .user ? "user" : "model"
            let text = msg.text
            
            // Clean/skip empty messages
            guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { continue }
            
            contents.append(
                RequestPayload.Content(
                    role: role,
                    parts: [RequestPayload.Part(text: text)]
                )
            )
        }
        
        // If history is empty, add a dummy user prompt or throw error
        // But since this is called after the user sends a message, history will have at least the user's message.
        guard !contents.isEmpty else {
            throw NSError(domain: "GeminiClient", code: 400, userInfo: [NSLocalizedDescriptionKey: "No message context found."])
        }
        
        // Build the payload
        let payload = RequestPayload(
            contents: contents,
            systemInstruction: RequestPayload.SystemInstruction(
                parts: [RequestPayload.Part(text: customizedSystemPrompt)]
            )
        )
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(payload)
        
        // Perform network request
        let (data, response) = try await URLSession.shared.data(for: request)
        
        if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode != 200 {
            // Read error response body if possible
            let errorText = String(data: data, encoding: .utf8) ?? "Unknown HTTP Error \(httpResponse.statusCode)"
            print("Gemini API Error details: \(errorText)")
            throw NSError(
                domain: "GeminiClient",
                code: httpResponse.statusCode,
                userInfo: [NSLocalizedDescriptionKey: "Gemini API returned code \(httpResponse.statusCode). Please make sure your API key is valid."]
            )
        }
        
        // Decode response
        let apiResponse = try JSONDecoder().decode(ResponsePayload.self, from: data)
        
        guard let text = apiResponse.candidates?.first?.content?.parts?.first?.text else {
            throw NSError(
                domain: "GeminiClient",
                code: 500,
                userInfo: [NSLocalizedDescriptionKey: "Failed to parse text from Gemini response."]
            )
        }
        
        return text
    }
}
