import Foundation
import FirebaseMessaging

@MainActor
class ContentViewModel: ObservableObject {
    @Published var topics: [Topic] = []
    @Published var subscribedTopics: Set<String> = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var fcmToken: String = ""
    @Published var isProcessing = false
    
    private let apiService = NotisAPIService()
    private let userDefaults = UserDefaults.standard
    
    init() {
        loadFCMToken()
        loadSubscribedTopics()
        setupNotificationObservers()
    }
    
    private func setupNotificationObservers() {
        NotificationCenter.default.addObserver(
            forName: Notification.Name("FCMToken"),
            object: nil,
            queue: .main
        ) { [weak self] notification in
            if let token = notification.userInfo?["token"] as? String {
                self?.fcmToken = token
            }
        }
    }
    
    private func loadFCMToken() {
        if let token = userDefaults.string(forKey: "FCMToken") {
            fcmToken = token
        }
        
        // Also try to get current token from Firebase
        Messaging.messaging().token { [weak self] token, error in
            DispatchQueue.main.async {
                if let token = token {
                    self?.fcmToken = token
                    self?.userDefaults.set(token, forKey: "FCMToken")
                }
            }
        }
    }
    
    private func loadSubscribedTopics() {
        if let savedTopics = userDefaults.object(forKey: "SubscribedTopics") as? [String] {
            subscribedTopics = Set(savedTopics)
        }
    }
    
    private func saveSubscribedTopics() {
        userDefaults.set(Array(subscribedTopics), forKey: "SubscribedTopics")
    }
    
    func loadTopics() async {
        isLoading = true
        errorMessage = nil
        
        do {
            topics = try await apiService.fetchTopics()
        } catch {
            errorMessage = "Failed to load topics: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    func toggleTopicSubscription(for topicId: String) async {
        guard !fcmToken.isEmpty else {
            errorMessage = "FCM token not available"
            return
        }
        
        isProcessing = true
        
        let isCurrentlySubscribed = subscribedTopics.contains(topicId)
        
        do {
            if isCurrentlySubscribed {
                let results = try await apiService.unsubscribeFromTopics([topicId], token: fcmToken)
                if let result = results.first, result.success {
                    subscribedTopics.remove(topicId)
                    saveSubscribedTopics()
                } else {
                    errorMessage = "Failed to unsubscribe from topic"
                }
            } else {
                let results = try await apiService.subscribeToTopics([topicId], token: fcmToken)
                if let result = results.first, result.success {
                    subscribedTopics.insert(topicId)
                    saveSubscribedTopics()
                } else {
                    errorMessage = "Failed to subscribe to topic"
                }
            }
        } catch {
            errorMessage = "Error toggling subscription: \(error.localizedDescription)"
        }
        
        isProcessing = false
    }
    
    func isSubscribed(to topicId: String) -> Bool {
        return subscribedTopics.contains(topicId)
    }
    
    func dismissError() {
        errorMessage = nil
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
}