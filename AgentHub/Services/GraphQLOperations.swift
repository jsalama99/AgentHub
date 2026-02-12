//
//  GraphQLOperations.swift
//  AgentHub
//
//  GraphQL query and mutation documents for Amplify API
//

import Foundation

// MARK: - GraphQL Documents

struct GraphQL {
    
    // MARK: - Queries
    
    static let listAgents = """
    query ListAgents($limit: Int, $nextToken: String) {
        listAgents(limit: $limit, nextToken: $nextToken) {
            items {
                id
                userId
                displayName
                bio
                skills
                hourlyRate
                projectRate
                experience
                portfolioURL
                profileImageURL
                location
                availability
                rating
                reviewCount
                completedProjects
                createdAt
                isVerified
            }
            nextToken
        }
    }
    """
    
    static let listProjects = """
    query ListProjects($limit: Int, $nextToken: String) {
        listProjects(limit: $limit, nextToken: $nextToken) {
            items {
                id
                clientId
                title
                description
                requiredSkills
                budget
                budgetType
                status
                createdAt
                deadline
                location
                isRemote
            }
            nextToken
        }
    }
    """
    
    static let listConversations = """
    query ListConversations($limit: Int, $nextToken: String) {
        listConversations(limit: $limit, nextToken: $nextToken) {
            items {
                id
                participant1Id
                participant2Id
                lastMessage
                lastMessageTime
                unreadCount
            }
            nextToken
        }
    }
    """
    
    static let messagesByConversation = """
    query MessagesByConversationIdAndTimestamp($conversationId: ID!, $sortDirection: ModelSortDirection, $limit: Int) {
        messagesByConversationIdAndTimestamp(conversationId: $conversationId, sortDirection: $sortDirection, limit: $limit) {
            items {
                id
                conversationId
                senderId
                content
                timestamp
                isRead
            }
            nextToken
        }
    }
    """
    
    // MARK: - Mutations
    
    static let createAgent = """
    mutation CreateAgent($input: CreateAgentInput!) {
        createAgent(input: $input) {
            id
            userId
            displayName
            bio
            skills
            hourlyRate
            projectRate
            experience
            portfolioURL
            profileImageURL
            location
            availability
            rating
            reviewCount
            completedProjects
            createdAt
            isVerified
        }
    }
    """
    
    static let createProject = """
    mutation CreateProject($input: CreateProjectInput!) {
        createProject(input: $input) {
            id
            clientId
            title
            description
            requiredSkills
            budget
            budgetType
            status
            createdAt
            deadline
            location
            isRemote
        }
    }
    """
    
    static let createConversation = """
    mutation CreateConversation($input: CreateConversationInput!) {
        createConversation(input: $input) {
            id
            participant1Id
            participant2Id
            lastMessage
            lastMessageTime
            unreadCount
        }
    }
    """
    
    static let updateConversation = """
    mutation UpdateConversation($input: UpdateConversationInput!) {
        updateConversation(input: $input) {
            id
            participant1Id
            participant2Id
            lastMessage
            lastMessageTime
            unreadCount
        }
    }
    """
    
    static let createMessage = """
    mutation CreateMessage($input: CreateMessageInput!) {
        createMessage(input: $input) {
            id
            conversationId
            senderId
            content
            timestamp
            isRead
        }
    }
    """
}
