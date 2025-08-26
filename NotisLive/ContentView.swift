import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = ContentViewModel()
    @State private var showingError = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header
                headerSection
                
                // Content
                if viewModel.isLoading {
                    loadingView
                } else if viewModel.topics.isEmpty {
                    emptyStateView
                } else {
                    topicsList
                }
                
                // FCM Token Debug Info
                if !viewModel.fcmToken.isEmpty {
                    debugTokenView
                }
            }
            .navigationTitle("Notis Live")
            .navigationBarTitleDisplayMode(.large)
            .refreshable {
                await viewModel.loadTopics()
            }
            .task {
                await viewModel.loadTopics()
            }
            .alert("Error", isPresented: $showingError) {
                Button("OK") {
                    viewModel.dismissError()
                }
            } message: {
                Text(viewModel.errorMessage ?? "Unknown error occurred")
            }
            .onChange(of: viewModel.errorMessage) { errorMessage in
                showingError = errorMessage != nil
            }
        }
    }
    
    private var headerSection: some View {
        VStack(spacing: 16) {
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.blue.gradient)
                .frame(height: 120)
                .overlay {
                    VStack(spacing: 8) {
                        Text("Notis Live")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                        
                        Text("Manage your notification subscriptions")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.9))
                            .multilineTextAlignment(.center)
                    }
                    .padding(.horizontal)
                }
                .padding(.horizontal)
        }
        .padding(.bottom, 20)
    }
    
    private var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView()
                .scaleEffect(1.5)
            Text("Loading topics...")
                .font(.headline)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "bell.slash")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            Text("No topics available")
                .font(.headline)
            
            Text("Please check your connection and try again")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
    
    private var topicsList: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(viewModel.topics) { topic in
                    TopicRow(
                        topic: topic,
                        isSubscribed: viewModel.isSubscribed(to: topic.id),
                        isProcessing: viewModel.isProcessing
                    ) {
                        Task {
                            await viewModel.toggleTopicSubscription(for: topic.id)
                        }
                    }
                }
            }
            .padding(.horizontal)
        }
    }
    
    private var debugTokenView: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Device Token")
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(.secondary)
            
            Text(String(viewModel.fcmToken.prefix(50)) + "...")
                .font(.caption2)
                .foregroundColor(.secondary)
                .lineLimit(2)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(8)
        .padding(.horizontal)
        .padding(.bottom)
    }
}

struct TopicRow: View {
    let topic: Topic
    let isSubscribed: Bool
    let isProcessing: Bool
    let onToggle: () -> Void
    
    var body: some View {
        RoundedRectangle(cornerRadius: 12)
            .fill(Color(.systemBackground))
            .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
            .overlay {
                HStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(topic.name)
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        Text(topic.description)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                        
                        HStack {
                            Circle()
                                .fill(isSubscribed ? Color.green : Color.gray)
                                .frame(width: 8, height: 8)
                            
                            Text(isSubscribed ? "Subscribed" : "Not subscribed")
                                .font(.caption)
                                .fontWeight(isSubscribed ? .semibold : .regular)
                                .foregroundColor(isSubscribed ? .green : .secondary)
                        }
                    }
                    
                    Spacer()
                    
                    Toggle("", isOn: .constant(isSubscribed))
                        .labelsHidden()
                        .disabled(isProcessing)
                        .onTapGesture {
                            if !isProcessing {
                                onToggle()
                            }
                        }
                }
                .padding(16)
            }
            .frame(minHeight: 100)
    }
}

#Preview {
    ContentView()
}