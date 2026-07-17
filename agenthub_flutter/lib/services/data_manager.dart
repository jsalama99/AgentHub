import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../models/agent.dart';
import '../models/contract.dart';
import '../models/message.dart';
import '../models/project.dart';
import '../models/proposal.dart';
import '../models/review.dart';

/// Sample UUIDs aligned with the Swift [DataManager].
class SampleIds {
  SampleIds._();

  static const alexChen = '11111111-1111-1111-1111-111111111111';
  static const sarahJohnson = '22222222-2222-2222-2222-222222222222';
  static const michaelRodriguez = '33333333-3333-3333-3333-333333333333';
  static const clientA = '44444444-4444-4444-4444-444444444444';
  static const clientB = '55555555-5555-5555-5555-555555555555';
}

/// Mirrors [DataManager] from the iOS app.
class DataManager extends ChangeNotifier {
  DataManager() {
    _loadSampleData();
    loadDataFromLocal();
  }

  static const _conversationsKey = 'savedConversations';
  static const _messagesKey = 'savedMessages';
  static const _projectsKey = 'savedProjects';
  static const _proposalsKey = 'savedProposals';
  static const _contractsKey = 'savedContracts';
  static const _reviewsKey = 'savedReviews';

  final _uuid = const Uuid();

  List<Agent> agents = [];
  List<Project> projects = [];
  List<Proposal> proposals = [];
  List<Contract> contracts = [];
  List<Review> reviews = [];
  List<Conversation> conversations = [];
  Map<String, List<Message>> messages = {};

  void _loadSampleData() {
    agents = [
      Agent(
        id: 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa',
        userId: SampleIds.alexChen,
        displayName: 'Alex Chen',
        bio:
            'AI/ML engineer with 5+ years building intelligent systems. Specialized in NLP and computer vision.',
        skills: const ['Python', 'TensorFlow', 'PyTorch', 'NLP', 'Computer Vision'],
        hourlyRate: 150,
        experience: 5,
        location: 'San Francisco, CA',
        availability: AvailabilityStatus.available,
        rating: 4.8,
        reviewCount: 23,
        completedProjects: 15,
        createdAt: DateTime.now(),
        isVerified: true,
      ),
      Agent(
        id: 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb',
        userId: SampleIds.sarahJohnson,
        displayName: 'Sarah Johnson',
        bio: 'Full-stack developer specializing in AI integration for web and mobile applications.',
        skills: const ['JavaScript', 'React', 'Node.js', 'OpenAI API', 'LangChain'],
        hourlyRate: 120,
        experience: 4,
        location: 'New York, NY',
        availability: AvailabilityStatus.available,
        rating: 4.9,
        reviewCount: 18,
        completedProjects: 12,
        createdAt: DateTime.now(),
        isVerified: true,
      ),
      Agent(
        id: 'cccccccc-cccc-cccc-cccc-cccccccccccc',
        userId: SampleIds.michaelRodriguez,
        displayName: 'Michael Rodriguez',
        bio: 'AI consultant helping businesses automate workflows with custom AI agents.',
        skills: const ['Python', 'Automation', 'RPA', 'AI Agents', 'Business Intelligence'],
        hourlyRate: 100,
        experience: 6,
        location: 'Austin, TX',
        availability: AvailabilityStatus.busy,
        rating: 4.7,
        reviewCount: 31,
        completedProjects: 22,
        createdAt: DateTime.now(),
        isVerified: true,
      ),
    ];

    projects = [
      Project(
        id: _uuid.v4(),
        clientId: SampleIds.clientA,
        title: 'AI Chatbot for Customer Support',
        description:
            'Looking for an experienced developer to build a custom AI chatbot for our e-commerce platform. Should integrate with our existing systems and handle common customer inquiries.',
        requiredSkills: const ['Python', 'NLP', 'OpenAI API', 'Chatbot Development'],
        budget: 5000,
        budgetType: BudgetType.fixed,
        status: ProjectStatus.open,
        createdAt: DateTime.now(),
        isRemote: true,
      ),
      Project(
        id: _uuid.v4(),
        clientId: SampleIds.clientB,
        title: 'AI Agent for Data Analysis',
        description:
            'Need an AI agent that can analyze sales data and generate insights. Should be able to connect to our database and create automated reports.',
        requiredSkills: const ['Python', 'Data Analysis', 'AI Agents', 'SQL'],
        budget: 8000,
        budgetType: BudgetType.fixed,
        status: ProjectStatus.open,
        createdAt: DateTime.now(),
        isRemote: true,
      ),
    ];
  }

  List<Agent> searchAgents({required String query, List<String> skills = const []}) {
    var results = List<Agent>.from(agents);

    if (query.isNotEmpty) {
      final q = query.toLowerCase();
      results = results.where((a) {
        return a.displayName.toLowerCase().contains(q) || a.bio.toLowerCase().contains(q);
      }).toList();
    }

    if (skills.isNotEmpty) {
      results = results.where((agent) {
        return skills.every((skill) {
          return agent.skills.any((s) => s.toLowerCase().contains(skill.toLowerCase()));
        });
      }).toList();
    }

    return results;
  }

  Project? projectById(String id) {
    final i = projects.indexWhere((p) => p.id == id);
    return i >= 0 ? projects[i] : null;
  }

  Agent? agentByUserId(String userId) {
    final i = agents.indexWhere((a) => a.userId == userId);
    return i >= 0 ? agents[i] : null;
  }

  void addProject(Project project) {
    projects = [...projects, project];
    saveDataToLocal();
    notifyListeners();
  }

  void addAgent(Agent agent) {
    agents = [...agents, agent];
    notifyListeners();
  }

  // MARK: - Proposals (bids)

  /// Proposals a client should see for their project (withdrawn ones are hidden).
  List<Proposal> proposalsForProject(String projectId) {
    return proposals
        .where((p) => p.projectId == projectId && p.status != ProposalStatus.withdrawn)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  List<Proposal> proposalsByBidder(String bidderId) {
    return proposals.where((p) => p.bidderId == bidderId).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  /// The bidder's live proposal on a project, if any (pending or accepted).
  Proposal? activeProposal({required String projectId, required String bidderId}) {
    final i = proposals.indexWhere(
      (p) =>
          p.projectId == projectId &&
          p.bidderId == bidderId &&
          (p.status == ProposalStatus.pending || p.status == ProposalStatus.accepted),
    );
    return i >= 0 ? proposals[i] : null;
  }

  /// Places a bid. Throws [StateError] if the project can't accept it.
  void submitProposal(Proposal proposal) {
    final project = projectById(proposal.projectId);
    if (project == null || project.status != ProjectStatus.open) {
      throw StateError('This project is no longer accepting proposals.');
    }
    if (project.clientId == proposal.bidderId) {
      throw StateError('You can\'t bid on your own project.');
    }
    if (activeProposal(projectId: proposal.projectId, bidderId: proposal.bidderId) != null) {
      throw StateError('You already have an active proposal on this project.');
    }
    proposals = [...proposals, proposal];
    saveDataToLocal();
    notifyListeners();
  }

  void withdrawProposal(String proposalId) {
    final i = proposals.indexWhere((p) => p.id == proposalId);
    if (i < 0 || proposals[i].status != ProposalStatus.pending) return;
    proposals[i].status = ProposalStatus.withdrawn;
    saveDataToLocal();
    notifyListeners();
  }

  void declineProposal(String proposalId) {
    final i = proposals.indexWhere((p) => p.id == proposalId);
    if (i < 0 || proposals[i].status != ProposalStatus.pending) return;
    proposals[i].status = ProposalStatus.declined;
    saveDataToLocal();
    notifyListeners();
  }

  /// Hires the bidder: accepts this proposal, declines the other pending ones,
  /// moves the project to in-progress, and opens a contract.
  Contract acceptProposal(String proposalId) {
    final i = proposals.indexWhere((p) => p.id == proposalId);
    if (i < 0) throw StateError('Proposal not found.');
    final proposal = proposals[i];
    if (proposal.status != ProposalStatus.pending) {
      throw StateError('This proposal is no longer pending.');
    }
    final project = projectById(proposal.projectId);
    if (project == null || project.status != ProjectStatus.open) {
      throw StateError('This project is no longer open.');
    }

    proposal.status = ProposalStatus.accepted;
    for (final other in proposals) {
      if (other.projectId == proposal.projectId &&
          other.id != proposal.id &&
          other.status == ProposalStatus.pending) {
        other.status = ProposalStatus.declined;
      }
    }
    project.status = ProjectStatus.inProgress;

    final contract = Contract(
      id: _uuid.v4(),
      projectId: project.id,
      proposalId: proposal.id,
      clientId: project.clientId,
      freelancerId: proposal.bidderId,
      freelancerName: proposal.bidderName,
      projectTitle: project.title,
      amount: proposal.bidAmount,
      bidType: proposal.bidType,
      startedAt: DateTime.now(),
      milestones: [],
    );
    contracts = [...contracts, contract];
    saveDataToLocal();
    notifyListeners();
    return contract;
  }

  // MARK: - Contracts

  List<Contract> contractsForUser(String userId) {
    return contracts.where((c) => c.clientId == userId || c.freelancerId == userId).toList()
      ..sort((a, b) => b.startedAt.compareTo(a.startedAt));
  }

  Contract? contractById(String id) {
    final i = contracts.indexWhere((c) => c.id == id);
    return i >= 0 ? contracts[i] : null;
  }

  void addMilestone(String contractId, Milestone milestone) {
    final contract = contractById(contractId);
    if (contract == null || contract.status != ContractStatus.active) return;
    contract.milestones = [...contract.milestones, milestone];
    saveDataToLocal();
    notifyListeners();
  }

  void setMilestoneStatus(String contractId, String milestoneId, MilestoneStatus status) {
    final contract = contractById(contractId);
    if (contract == null) return;
    final i = contract.milestones.indexWhere((m) => m.id == milestoneId);
    if (i < 0) return;
    contract.milestones[i].status = status;
    saveDataToLocal();
    notifyListeners();
  }

  /// Ends a contract. Completion marks the project done and credits the
  /// freelancer's profile; cancellation reopens the project for new bids.
  void endContract(String contractId, {required bool completed}) {
    final contract = contractById(contractId);
    if (contract == null || contract.status != ContractStatus.active) return;

    contract.status = completed ? ContractStatus.completed : ContractStatus.cancelled;
    contract.completedAt = DateTime.now();

    final project = projectById(contract.projectId);
    if (project != null) {
      project.status = completed ? ProjectStatus.completed : ProjectStatus.open;
    }

    if (completed) {
      final agent = agentByUserId(contract.freelancerId);
      if (agent != null) agent.completedProjects += 1;
    }
    saveDataToLocal();
    notifyListeners();
  }

  // MARK: - Reviews

  List<Review> reviewsForContract(String contractId) {
    return reviews.where((r) => r.contractId == contractId).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  List<Review> reviewsForUser(String revieweeId) {
    return reviews.where((r) => r.revieweeId == revieweeId).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  bool hasReviewed({required String contractId, required String reviewerId}) {
    return reviews.any((r) => r.contractId == contractId && r.reviewerId == reviewerId);
  }

  /// Records a review and folds the rating into the reviewee's agent profile.
  void submitReview(Review review) {
    if (hasReviewed(contractId: review.contractId, reviewerId: review.reviewerId)) {
      throw StateError('You already reviewed this contract.');
    }
    reviews = [...reviews, review];

    final agent = agentByUserId(review.revieweeId);
    if (agent != null) {
      final total = agent.rating * agent.reviewCount + review.rating;
      agent.reviewCount += 1;
      agent.rating = double.parse((total / agent.reviewCount).toStringAsFixed(2));
    }
    saveDataToLocal();
    notifyListeners();
  }

  // MARK: - Messaging

  Future<void> loadMessagesForConversation(String conversationId) async {}

  Future<void> sendMessage(Message message) async {
    final list = List<Message>.from(messages[message.conversationId] ?? []);
    list.add(message);
    messages = {...messages, message.conversationId: list};

    final i = conversations.indexWhere((c) => c.id == message.conversationId);
    if (i >= 0) {
      final old = conversations[i];
      conversations = List<Conversation>.from(conversations);
      conversations[i] = Conversation(
        id: old.id,
        participant1Id: old.participant1Id,
        participant2Id: old.participant2Id,
        lastMessage: message.content,
        lastMessageTime: message.timestamp,
        unreadCount: old.unreadCount,
      );
    }
    saveDataToLocal();
    notifyListeners();
  }

  Future<Conversation> createOrUpdateConversation({
    required String participant1Id,
    required String participant2Id,
    required String lastMessage,
  }) async {
    final i = conversations.indexWhere(
      (c) =>
          (c.participant1Id == participant1Id && c.participant2Id == participant2Id) ||
          (c.participant1Id == participant2Id && c.participant2Id == participant1Id),
    );

    if (i >= 0) {
      final existing = conversations[i];
      final updated = Conversation(
        id: existing.id,
        participant1Id: existing.participant1Id,
        participant2Id: existing.participant2Id,
        lastMessage: lastMessage,
        lastMessageTime: DateTime.now(),
        unreadCount: existing.unreadCount,
      );
      conversations = List<Conversation>.from(conversations)..[i] = updated;
      saveDataToLocal();
      notifyListeners();
      return updated;
    }

    final newConv = Conversation(
      id: _uuid.v4(),
      participant1Id: participant1Id,
      participant2Id: participant2Id,
      lastMessage: lastMessage,
      lastMessageTime: DateTime.now(),
    );
    conversations = [...conversations, newConv];
    saveDataToLocal();
    notifyListeners();
    return newConv;
  }

  void deleteConversation(Conversation conversation) {
    conversations = conversations.where((c) => c.id != conversation.id).toList();
    final next = Map<String, List<Message>>.from(messages);
    next.remove(conversation.id);
    messages = next;
    saveDataToLocal();
    notifyListeners();
  }

  void markConversationRead(Conversation conversation) {
    final i = conversations.indexWhere((c) => c.id == conversation.id);
    if (i < 0) return;
    final c = conversations[i];
    conversations = List<Conversation>.from(conversations);
    conversations[i] = Conversation(
      id: c.id,
      participant1Id: c.participant1Id,
      participant2Id: c.participant2Id,
      lastMessage: c.lastMessage,
      lastMessageTime: c.lastMessageTime,
      unreadCount: 0,
    );
    saveDataToLocal();
    notifyListeners();
  }

  // MARK: - Persistence

  void saveDataToLocal() {
    SharedPreferences.getInstance().then((prefs) {
      final convJson = jsonEncode(conversations.map((c) => c.toJson()).toList());
      prefs.setString(_conversationsKey, convJson);

      final msgMap = <String, dynamic>{};
      for (final e in messages.entries) {
        msgMap[e.key] = e.value.map((m) => m.toJson()).toList();
      }
      prefs.setString(_messagesKey, jsonEncode(msgMap));

      prefs.setString(_projectsKey, jsonEncode(projects.map((p) => p.toJson()).toList()));
      prefs.setString(_proposalsKey, jsonEncode(proposals.map((p) => p.toJson()).toList()));
      prefs.setString(_contractsKey, jsonEncode(contracts.map((c) => c.toJson()).toList()));
      prefs.setString(_reviewsKey, jsonEncode(reviews.map((r) => r.toJson()).toList()));
    });
  }

  void loadDataFromLocal() {
    SharedPreferences.getInstance().then((prefs) {
      final convRaw = prefs.getString(_conversationsKey);
      if (convRaw != null) {
        try {
          final list = jsonDecode(convRaw) as List<dynamic>;
          conversations = list
              .map((e) => Conversation.fromJson(e as Map<String, dynamic>))
              .toList();
        } catch (_) {}
      }

      final msgRaw = prefs.getString(_messagesKey);
      if (msgRaw != null) {
        try {
          final map = jsonDecode(msgRaw) as Map<String, dynamic>;
          final next = <String, List<Message>>{};
          for (final e in map.entries) {
            final msgs = (e.value as List<dynamic>)
                .map((m) => Message.fromJson(m as Map<String, dynamic>))
                .toList();
            next[e.key] = msgs;
          }
          messages = next;
        } catch (_) {}
      }

      final projRaw = prefs.getString(_projectsKey);
      if (projRaw != null) {
        try {
          final list = jsonDecode(projRaw) as List<dynamic>;
          projects = list.map((e) => Project.fromJson(e as Map<String, dynamic>)).toList();
        } catch (_) {}
      }

      final propRaw = prefs.getString(_proposalsKey);
      if (propRaw != null) {
        try {
          final list = jsonDecode(propRaw) as List<dynamic>;
          proposals = list.map((e) => Proposal.fromJson(e as Map<String, dynamic>)).toList();
        } catch (_) {}
      }

      final contractRaw = prefs.getString(_contractsKey);
      if (contractRaw != null) {
        try {
          final list = jsonDecode(contractRaw) as List<dynamic>;
          contracts = list.map((e) => Contract.fromJson(e as Map<String, dynamic>)).toList();
        } catch (_) {}
      }

      final reviewRaw = prefs.getString(_reviewsKey);
      if (reviewRaw != null) {
        try {
          final list = jsonDecode(reviewRaw) as List<dynamic>;
          reviews = list.map((e) => Review.fromJson(e as Map<String, dynamic>)).toList();
        } catch (_) {}
      }
      notifyListeners();
    });
  }
}
