//
//  MessagesView.swift
//  AgentHub
//
//  Messaging interface
//

import SwiftUI

struct MessagesView: View {
    @EnvironmentObject var dataManager: DataManager
    @EnvironmentObject var authManager: AuthenticationManager
    @EnvironmentObject var subscriptionManager: SubscriptionManager
    @State private var showingNewMessage = false
    
    var body: some View {
        NavigationView {
            Group {
                let subscription = subscriptionManager.getSubscription(for: authManager.currentUser?.id ?? UUID())
                
                if subscription.canMessageAgents {
                    if dataManager.conversations.isEmpty {
                        VStack(spacing: 24) {
                            Image(systemName: "message.fill")
                                .font(.system(size: 50))
                                .foregroundColor(.secondary)
                            Text("No messages yet")
                                .font(.headline)
                                .foregroundColor(.secondary)
                            Text("Start a conversation with an agent")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            
                            Button(action: { showingNewMessage = true }) {
                                Text("Start New Message")
                                    .fontWeight(.semibold)
                                    .padding()
                                    .frame(maxWidth: 200)
                                    .background(Color.blue)
                                    .foregroundColor(.white)
                                    .cornerRadius(12)
                            }
                        }
                    } else {
                        List {
                            ForEach(dataManager.conversations) { conversation in
                                NavigationLink(destination: ChatView(conversation: conversation)) {
                                    ConversationRowView(conversation: conversation)
                                }
                                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                    Button(role: .destructive) {
                                        dataManager.deleteConversation(conversation)
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                                .swipeActions(edge: .leading, allowsFullSwipe: false) {
                                    Button {
                                        dataManager.markConversationAsRead(conversation)
                                    } label: {
                                        Label("Read", systemImage: "envelope.open")
                                    }
                                    .tint(.blue)
                                }
                            }
                        }
                    }
                } else {
                    VStack(spacing: 24) {
                        Image(systemName: "lock.fill")
                            .font(.system(size: 50))
                            .foregroundColor(.secondary)
                        Text("Messaging Unavailable")
                            .font(.headline)
                        Text("Upgrade your subscription to message agents")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                        NavigationLink(destination: SubscriptionView()) {
                            Text("View Plans")
                                .fontWeight(.semibold)
                                .padding()
                                .frame(maxWidth: 200)
                                .background(Color.blue)
                                .foregroundColor(.white)
                                .cornerRadius(12)
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Messages")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    let subscription = subscriptionManager.getSubscription(for: authManager.currentUser?.id ?? UUID())
                    if subscription.canMessageAgents {
                        Button(action: { showingNewMessage = true }) {
                            Image(systemName: "square.and.pencil")
                        }
                    }
                }
            }
            .sheet(isPresented: $showingNewMessage) {
                NewMessageView()
                    .environmentObject(dataManager)
                    .environmentObject(authManager)
            }
        }
    }
}

struct ConversationRowView: View {
    let conversation: Conversation
    @EnvironmentObject var dataManager: DataManager
    @EnvironmentObject var authManager: AuthenticationManager
    
    private var otherParticipantId: UUID? {
        guard let me = authManager.currentUser?.id else { return nil }
        if conversation.participant1Id == me { return conversation.participant2Id }
        if conversation.participant2Id == me { return conversation.participant1Id }
        return conversation.participant2Id
    }
    
    private var displayName: String {
        guard let otherId = otherParticipantId else { return "User" }
        if let agent = dataManager.agents.first(where: { $0.userId == otherId }) {
            return agent.displayName
        }
        return "User"
    }
    
    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(Color.blue.opacity(0.3))
                .frame(width: 50, height: 50)
                .overlay(
                    Text(String(displayName.prefix(1)).uppercased())
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                )
            
            VStack(alignment: .leading, spacing: 4) {
                Text(displayName)
                    .font(.headline)
                if let lastMessage = conversation.lastMessage {
                    Text(lastMessage)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                if let lastMessageTime = conversation.lastMessageTime {
                    Text(lastMessageTime, style: .time)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                if conversation.unreadCount > 0 {
                    Text("\(conversation.unreadCount)")
                        .font(.caption)
                        .fontWeight(.bold)
                        .padding(6)
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .clipShape(Circle())
                }
            }
        }
        .padding(.vertical, 4)
    }
}

struct ChatView: View {
    let conversation: Conversation
    @EnvironmentObject var dataManager: DataManager
    @EnvironmentObject var authManager: AuthenticationManager
    @State private var messageText = ""
    
    var messages: [Message] {
        dataManager.messages[conversation.id] ?? []
    }
    
    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 12) {
                    ForEach(messages) { message in
                        MessageBubbleView(message: message)
                    }
                }
                .padding()
            }
            
            HStack {
                TextField("Type a message...", text: $messageText)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                Button(action: sendMessage) {
                    Image(systemName: "paperplane.fill")
                        .padding(8)
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                }
                .disabled(messageText.isEmpty)
            }
            .padding()
        }
        .navigationTitle("Chat")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await dataManager.loadMessages(for: conversation.id)
        }
    }
    
    private func sendMessage() {
        let content = messageText
        messageText = ""
        
        let message = Message(
            conversationId: conversation.id,
            senderId: authManager.currentUser?.id ?? UUID(),
            content: content
        )
        
        Task {
            do {
                try await dataManager.sendMessage(message)
            } catch {
                print("Error sending message: \(error)")
            }
        }
    }
}

struct MessageBubbleView: View {
    let message: Message
    @EnvironmentObject var authManager: AuthenticationManager
    
    var isFromCurrentUser: Bool {
        message.senderId == authManager.currentUser?.id
    }
    
    var body: some View {
        HStack {
            if isFromCurrentUser {
                Spacer()
            }
            
            VStack(alignment: isFromCurrentUser ? .trailing : .leading, spacing: 4) {
                Text(message.content)
                    .padding()
                    .background(isFromCurrentUser ? Color.blue : Color(.systemGray5))
                    .foregroundColor(isFromCurrentUser ? .white : .primary)
                    .cornerRadius(16)
                
                Text(message.timestamp, style: .time)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: 250, alignment: isFromCurrentUser ? .trailing : .leading)
            
            if !isFromCurrentUser {
                Spacer()
            }
        }
    }
}

struct MessageComposeView: View {
    let recipientId: UUID
    let recipientName: String
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var dataManager: DataManager
    @EnvironmentObject var authManager: AuthenticationManager
    @State private var messageText = ""
    @State private var isSending = false
    
    var body: some View {
        VStack(spacing: 16) {
            HStack(spacing: 12) {
                Circle()
                    .fill(LinearGradient(
                        gradient: Gradient(colors: [Color.blue, Color.purple]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ))
                    .frame(width: 60, height: 60)
                    .overlay(
                        Text(String(recipientName.prefix(1)))
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                    )
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(recipientName)
                        .font(.headline)
                    Text("Send a message")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
            }
            .padding()
            
            Divider()
            
            TextField("Your message...", text: $messageText, axis: .vertical)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .lineLimit(5...10)
                .padding()
            
            Button(action: sendMessage) {
                HStack {
                    if isSending {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    } else {
                        Text("Send Message")
                            .fontWeight(.semibold)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.blue)
                .foregroundColor(.white)
                .cornerRadius(12)
            }
            .padding()
            .disabled(messageText.isEmpty || isSending)
            
            Spacer()
        }
        .navigationTitle("New Message")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button("Cancel") {
                    dismiss()
                }
            }
        }
    }
    
    private func sendMessage() {
        isSending = true
        let content = messageText
        let currentUserId = authManager.currentUser?.id ?? UUID()
        
        Task {
            do {
                let conversation = try await dataManager.createOrUpdateConversation(
                    participant1Id: currentUserId,
                    participant2Id: recipientId,
                    lastMessage: content
                )
                
                let message = Message(
                    conversationId: conversation.id,
                    senderId: currentUserId,
                    content: content
                )
                
                try await dataManager.sendMessage(message)
                
                await MainActor.run {
                    isSending = false
                    dismiss()
                }
            } catch {
                print("Error sending message: \(error)")
                await MainActor.run {
                    isSending = false
                }
            }
        }
    }
}

struct NewMessageView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var dataManager: DataManager
    @EnvironmentObject var authManager: AuthenticationManager
    @State private var searchText = ""
    
    var filteredAgents: [Agent] {
        if searchText.isEmpty {
            return dataManager.agents
        }
        return dataManager.agents.filter { agent in
            agent.displayName.localizedCaseInsensitiveContains(searchText) ||
            agent.bio.localizedCaseInsensitiveContains(searchText)
        }
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.secondary)
                    TextField("Search agents...", text: $searchText)
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
                .padding()
                
                if filteredAgents.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "person.3.fill")
                            .font(.system(size: 50))
                            .foregroundColor(.secondary)
                        Text("No agents found")
                            .font(.headline)
                            .foregroundColor(.secondary)
                        Text("Try a different search term")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List(filteredAgents) { agent in
                        NavigationLink(destination: MessageComposeView(
                            recipientId: agent.userId,
                            recipientName: agent.displayName
                        )
                        .environmentObject(dataManager)
                        .environmentObject(authManager)) {
                            HStack(spacing: 12) {
                                Circle()
                                    .fill(LinearGradient(
                                        gradient: Gradient(colors: [Color.blue, Color.purple]),
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ))
                                    .frame(width: 50, height: 50)
                                    .overlay(
                                        Text(String(agent.displayName.prefix(1)))
                                            .font(.title3)
                                            .fontWeight(.bold)
                                            .foregroundColor(.white)
                                    )
                                
                                VStack(alignment: .leading, spacing: 4) {
                                    HStack {
                                        Text(agent.displayName)
                                            .font(.headline)
                                        if agent.isVerified {
                                            Image(systemName: "checkmark.seal.fill")
                                                .foregroundColor(.blue)
                                                .font(.caption)
                                        }
                                    }
                                    Text(agent.bio)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                        .lineLimit(1)
                                }
                                
                                Spacer()
                            }
                            .padding(.vertical, 4)
                        }
                    }
                    .listStyle(PlainListStyle())
                }
            }
            .navigationTitle("New Message")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
}
