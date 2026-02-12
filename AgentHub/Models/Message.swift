//
//  Message.swift
//  AgentHub
//  Test
//  Messaging model for communication
//

import Foundation

struct Message: Identifiable, Codable {
    let id: UUID
    let conversationId: UUID
    let senderId: UUID
    var content: String
    var timestamp: Date
    var isRead: Bool
    
    init(id: UUID = UUID(), conversationId: UUID, senderId: UUID, content: String, timestamp: Date = Date(), isRead: Bool = false) {
        self.id = id
        self.conversationId = conversationId
        self.senderId = senderId
        self.content = content
        self.timestamp = timestamp
        self.isRead = isRead
    }
}

struct Conversation: Identifiable, Codable {
    let id: UUID
    let participant1Id: UUID
    let participant2Id: UUID
    var lastMessage: String?
    var lastMessageTime: Date?
    var unreadCount: Int
    
    init(id: UUID = UUID(), participant1Id: UUID, participant2Id: UUID, lastMessage: String? = nil, lastMessageTime: Date? = nil, unreadCount: Int = 0) {
        self.id = id
        self.participant1Id = participant1Id
        self.participant2Id = participant2Id
        self.lastMessage = lastMessage
        self.lastMessageTime = lastMessageTime
        self.unreadCount = unreadCount
    }
}

