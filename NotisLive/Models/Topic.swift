import Foundation

struct Topic: Codable, Identifiable {
    let id: String
    let name: String
    let description: String
}

struct TopicsResponse: Codable {
    let topics: [Topic]
}

struct SubscriptionRequest: Codable {
    let token: String
    let topics: [String]
}

struct SubscriptionResult: Codable {
    let topic: String
    let success: Bool
    let error: String?
}

struct SubscriptionResponse: Codable {
    let results: [SubscriptionResult]
}