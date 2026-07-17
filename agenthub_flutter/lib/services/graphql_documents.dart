/// GraphQL operation strings aligned with `AgentHub/Services/GraphQLOperations.swift`.
/// Wire these to [amplify_flutter](https://pub.dev/packages/amplify_flutter) API requests when the backend is connected.
class GraphQLDocuments {
  GraphQLDocuments._();

  static const String listAgents = '''
query ListAgents(\$limit: Int, \$nextToken: String) {
  listAgents(limit: \$limit, nextToken: \$nextToken) {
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
''';

  static const String listProjects = '''
query ListProjects(\$limit: Int, \$nextToken: String) {
  listProjects(limit: \$limit, nextToken: \$nextToken) {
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
''';

  static const String listConversations = '''
query ListConversations(\$limit: Int, \$nextToken: String) {
  listConversations(limit: \$limit, nextToken: \$nextToken) {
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
''';

  static const String messagesByConversation = '''
query MessagesByConversationIdAndTimestamp(\$conversationId: ID!, \$sortDirection: ModelSortDirection, \$limit: Int) {
  messagesByConversationIdAndTimestamp(conversationId: \$conversationId, sortDirection: \$sortDirection, limit: \$limit) {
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
''';

  static const String createAgent = '''
mutation CreateAgent(\$input: CreateAgentInput!) {
  createAgent(input: \$input) {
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
''';

  static const String createProject = '''
mutation CreateProject(\$input: CreateProjectInput!) {
  createProject(input: \$input) {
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
''';

  static const String createConversation = '''
mutation CreateConversation(\$input: CreateConversationInput!) {
  createConversation(input: \$input) {
    id
    participant1Id
    participant2Id
    lastMessage
    lastMessageTime
    unreadCount
  }
}
''';

  static const String updateConversation = '''
mutation UpdateConversation(\$input: UpdateConversationInput!) {
  updateConversation(input: \$input) {
    id
    participant1Id
    participant2Id
    lastMessage
    lastMessageTime
    unreadCount
  }
}
''';

  static const String createMessage = '''
mutation CreateMessage(\$input: CreateMessageInput!) {
  createMessage(input: \$input) {
    id
    conversationId
    senderId
    content
    timestamp
    isRead
  }
}
''';
}
