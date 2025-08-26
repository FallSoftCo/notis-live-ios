import Foundation

class NotisAPIService: ObservableObject {
    private let baseURL = "http://localhost:3000" // Change this to your server URL
    private let session = URLSession.shared
    
    func fetchTopics() async throws -> [Topic] {
        guard let url = URL(string: "\(baseURL)/api/topics") else {
            throw APIError.invalidURL
        }
        
        let (data, response) = try await session.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw APIError.networkError
        }
        
        let topicsResponse = try JSONDecoder().decode(TopicsResponse.self, from: data)
        return topicsResponse.topics
    }
    
    func subscribeToTopics(_ topicIds: [String], token: String) async throws -> [SubscriptionResult] {
        guard let url = URL(string: "\(baseURL)/api/subscribe") else {
            throw APIError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let subscriptionRequest = SubscriptionRequest(token: token, topics: topicIds)
        request.httpBody = try JSONEncoder().encode(subscriptionRequest)
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw APIError.networkError
        }
        
        let subscriptionResponse = try JSONDecoder().decode(SubscriptionResponse.self, from: data)
        return subscriptionResponse.results
    }
    
    func unsubscribeFromTopics(_ topicIds: [String], token: String) async throws -> [SubscriptionResult] {
        guard let url = URL(string: "\(baseURL)/api/unsubscribe") else {
            throw APIError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let subscriptionRequest = SubscriptionRequest(token: token, topics: topicIds)
        request.httpBody = try JSONEncoder().encode(subscriptionRequest)
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw APIError.networkError
        }
        
        let subscriptionResponse = try JSONDecoder().decode(SubscriptionResponse.self, from: data)
        return subscriptionResponse.results
    }
}

enum APIError: Error {
    case invalidURL
    case networkError
    case decodingError
    
    var localizedDescription: String {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .networkError:
            return "Network error occurred"
        case .decodingError:
            return "Failed to decode response"
        }
    }
}