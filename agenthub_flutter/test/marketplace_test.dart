import 'package:agenthub_flutter/models/contract.dart';
import 'package:agenthub_flutter/models/project.dart';
import 'package:agenthub_flutter/models/proposal.dart';
import 'package:agenthub_flutter/models/review.dart';
import 'package:agenthub_flutter/models/user.dart';
import 'package:agenthub_flutter/services/auth_manager.dart';
import 'package:agenthub_flutter/services/data_manager.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Project _project({String clientId = 'client-1'}) => Project(
      id: 'project-1',
      clientId: clientId,
      title: 'Test Project',
      description: 'A test project',
      budget: 1000,
      budgetType: BudgetType.fixed,
      createdAt: DateTime.now(),
    );

Proposal _proposal({
  String id = 'proposal-1',
  String bidderId = 'dev-1',
  String bidderName = 'Dev One',
  double amount = 900,
}) =>
    Proposal(
      id: id,
      projectId: 'project-1',
      bidderId: bidderId,
      bidderName: bidderName,
      coverLetter: 'I would love to work on this.',
      bidAmount: amount,
      createdAt: DateTime.now(),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Proposals', () {
    test('submitting a bid on an open project succeeds', () {
      final data = DataManager();
      data.addProject(_project());

      data.submitProposal(_proposal());

      expect(data.proposalsForProject('project-1'), hasLength(1));
      expect(data.activeProposal(projectId: 'project-1', bidderId: 'dev-1'), isNotNull);
    });

    test('clients cannot bid on their own project', () {
      final data = DataManager();
      data.addProject(_project(clientId: 'dev-1'));

      expect(() => data.submitProposal(_proposal()), throwsStateError);
    });

    test('duplicate active bids are rejected', () {
      final data = DataManager();
      data.addProject(_project());
      data.submitProposal(_proposal());

      expect(() => data.submitProposal(_proposal(id: 'proposal-2')), throwsStateError);
    });

    test('withdrawing frees the bidder to bid again', () {
      final data = DataManager();
      data.addProject(_project());
      data.submitProposal(_proposal());

      data.withdrawProposal('proposal-1');

      expect(data.activeProposal(projectId: 'project-1', bidderId: 'dev-1'), isNull);
      expect(data.proposalsForProject('project-1'), isEmpty,
          reason: 'withdrawn proposals are hidden from the client');
      data.submitProposal(_proposal(id: 'proposal-2'));
    });
  });

  group('Hiring', () {
    test('accepting a proposal starts a contract and declines the rest', () {
      final data = DataManager();
      data.addProject(_project());
      data.submitProposal(_proposal());
      data.submitProposal(_proposal(id: 'proposal-2', bidderId: 'dev-2', bidderName: 'Dev Two'));

      final contract = data.acceptProposal('proposal-1');

      expect(contract.freelancerId, 'dev-1');
      expect(contract.amount, 900);
      expect(data.projectById('project-1')!.status, ProjectStatus.inProgress);
      expect(
        data.proposals.firstWhere((p) => p.id == 'proposal-2').status,
        ProposalStatus.declined,
      );
      expect(data.contractsForUser('client-1'), hasLength(1));
      expect(data.contractsForUser('dev-1'), hasLength(1));
    });

    test('cannot bid once the project is in progress', () {
      final data = DataManager();
      data.addProject(_project());
      data.submitProposal(_proposal());
      data.acceptProposal('proposal-1');

      expect(
        () => data.submitProposal(_proposal(id: 'proposal-3', bidderId: 'dev-3')),
        throwsStateError,
      );
    });
  });

  group('Contracts', () {
    test('completing a contract completes the project', () {
      final data = DataManager();
      data.addProject(_project());
      data.submitProposal(_proposal());
      final contract = data.acceptProposal('proposal-1');

      data.endContract(contract.id, completed: true);

      expect(data.contractById(contract.id)!.status, ContractStatus.completed);
      expect(data.projectById('project-1')!.status, ProjectStatus.completed);
    });

    test('cancelling a contract reopens the project', () {
      final data = DataManager();
      data.addProject(_project());
      data.submitProposal(_proposal());
      final contract = data.acceptProposal('proposal-1');

      data.endContract(contract.id, completed: false);

      expect(data.contractById(contract.id)!.status, ContractStatus.cancelled);
      expect(data.projectById('project-1')!.status, ProjectStatus.open);
    });

    test('milestones move pending → submitted → approved', () {
      final data = DataManager();
      data.addProject(_project());
      data.submitProposal(_proposal());
      final contract = data.acceptProposal('proposal-1');

      data.addMilestone(
        contract.id,
        Milestone(id: 'm1', title: 'First deliverable', amount: 300, createdAt: DateTime.now()),
      );
      data.setMilestoneStatus(contract.id, 'm1', MilestoneStatus.submitted);
      data.setMilestoneStatus(contract.id, 'm1', MilestoneStatus.approved);

      expect(data.contractById(contract.id)!.milestones.single.status, MilestoneStatus.approved);
    });
  });

  group('Reviews', () {
    test('a review folds into the agent rating and cannot be repeated', () {
      final data = DataManager();
      final agent = data.agentByUserId(SampleIds.alexChen)!;
      final oldRating = agent.rating;
      final oldCount = agent.reviewCount;

      final review = Review(
        id: 'r1',
        contractId: 'c1',
        projectId: 'project-1',
        reviewerId: 'client-1',
        reviewerName: 'Client',
        revieweeId: SampleIds.alexChen,
        rating: 5,
        createdAt: DateTime.now(),
      );
      data.submitReview(review);

      expect(agent.reviewCount, oldCount + 1);
      expect(agent.rating, greaterThan(oldRating));
      expect(() => data.submitReview(review), throwsStateError);
    });
  });

  group('Auth', () {
    test('sign up, sign out, and sign back in with the right password', () async {
      final auth = AuthManager();
      await auth.signUp(
        email: 'Test@Example.com',
        password: 'password123',
        name: 'Test User',
        userType: UserType.both,
      );
      expect(auth.isAuthenticated, isTrue);

      await auth.signOut();
      expect(auth.isAuthenticated, isFalse);

      await auth.signIn('test@example.com', 'password123');
      expect(auth.isAuthenticated, isTrue);
      expect(auth.currentUser!.name, 'Test User');
    });

    test('wrong password and unknown emails are rejected', () async {
      final auth = AuthManager();
      await auth.signUp(
        email: 'test@example.com',
        password: 'password123',
        name: 'Test User',
        userType: UserType.both,
      );

      await expectLater(
        auth.signIn('test@example.com', 'wrong-pass'),
        throwsA(isA<AuthException>()),
      );
      await expectLater(
        auth.signIn('nobody@example.com', 'password123'),
        throwsA(isA<AuthException>()),
      );
    });

    test('duplicate registration and weak passwords are rejected', () async {
      final auth = AuthManager();
      await auth.signUp(
        email: 'test@example.com',
        password: 'password123',
        name: 'Test User',
        userType: UserType.both,
      );

      await expectLater(
        auth.signUp(
          email: 'TEST@example.com',
          password: 'password456',
          name: 'Other',
          userType: UserType.client,
        ),
        throwsA(isA<AuthException>()),
      );
      await expectLater(
        auth.signUp(
          email: 'new@example.com',
          password: 'short',
          name: 'New',
          userType: UserType.client,
        ),
        throwsA(isA<AuthException>()),
      );
    });
  });
}
