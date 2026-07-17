import 'project.dart';

enum ContractStatus { active, completed, cancelled }

extension ContractStatusJson on ContractStatus {
  String get raw => switch (this) {
        ContractStatus.active => 'active',
        ContractStatus.completed => 'completed',
        ContractStatus.cancelled => 'cancelled',
      };

  static ContractStatus fromRaw(String v) => switch (v) {
        'completed' => ContractStatus.completed,
        'cancelled' => ContractStatus.cancelled,
        _ => ContractStatus.active,
      };

  String get label => switch (this) {
        ContractStatus.active => 'Active',
        ContractStatus.completed => 'Completed',
        ContractStatus.cancelled => 'Cancelled',
      };
}

enum MilestoneStatus { pending, submitted, approved }

extension MilestoneStatusJson on MilestoneStatus {
  String get raw => switch (this) {
        MilestoneStatus.pending => 'pending',
        MilestoneStatus.submitted => 'submitted',
        MilestoneStatus.approved => 'approved',
      };

  static MilestoneStatus fromRaw(String v) => switch (v) {
        'submitted' => MilestoneStatus.submitted,
        'approved' => MilestoneStatus.approved,
        _ => MilestoneStatus.pending,
      };

  String get label => switch (this) {
        MilestoneStatus.pending => 'In progress',
        MilestoneStatus.submitted => 'Awaiting approval',
        MilestoneStatus.approved => 'Approved',
      };
}

class Milestone {
  Milestone({
    required this.id,
    required this.title,
    this.amount,
    this.status = MilestoneStatus.pending,
    required this.createdAt,
  });

  final String id;
  String title;
  double? amount;
  MilestoneStatus status;
  DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'amount': amount,
        'status': status.raw,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Milestone.fromJson(Map<String, dynamic> json) => Milestone(
        id: json['id'] as String,
        title: json['title'] as String,
        amount: (json['amount'] as num?)?.toDouble(),
        status: MilestoneStatusJson.fromRaw(json['status'] as String? ?? 'pending'),
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}

/// Created when a client accepts a [Proposal]; tracks the engagement to completion.
class Contract {
  Contract({
    required this.id,
    required this.projectId,
    required this.proposalId,
    required this.clientId,
    required this.freelancerId,
    required this.freelancerName,
    required this.projectTitle,
    required this.amount,
    this.bidType = BudgetType.fixed,
    this.status = ContractStatus.active,
    required this.startedAt,
    this.completedAt,
    this.milestones = const [],
  });

  final String id;
  final String projectId;
  final String proposalId;
  final String clientId;

  /// User id of the hired freelancer.
  final String freelancerId;

  /// Display name snapshot of the hired freelancer.
  final String freelancerName;

  /// Title snapshot so the contract renders even if the project is removed.
  final String projectTitle;

  double amount;
  BudgetType bidType;
  ContractStatus status;
  DateTime startedAt;
  DateTime? completedAt;
  List<Milestone> milestones;

  Map<String, dynamic> toJson() => {
        'id': id,
        'projectId': projectId,
        'proposalId': proposalId,
        'clientId': clientId,
        'freelancerId': freelancerId,
        'freelancerName': freelancerName,
        'projectTitle': projectTitle,
        'amount': amount,
        'bidType': bidType.raw,
        'status': status.raw,
        'startedAt': startedAt.toIso8601String(),
        'completedAt': completedAt?.toIso8601String(),
        'milestones': milestones.map((m) => m.toJson()).toList(),
      };

  factory Contract.fromJson(Map<String, dynamic> json) => Contract(
        id: json['id'] as String,
        projectId: json['projectId'] as String,
        proposalId: json['proposalId'] as String,
        clientId: json['clientId'] as String,
        freelancerId: json['freelancerId'] as String,
        freelancerName: json['freelancerName'] as String,
        projectTitle: json['projectTitle'] as String,
        amount: (json['amount'] as num).toDouble(),
        bidType: BudgetTypeJson.fromRaw(json['bidType'] as String? ?? 'fixed'),
        status: ContractStatusJson.fromRaw(json['status'] as String? ?? 'active'),
        startedAt: DateTime.parse(json['startedAt'] as String),
        completedAt: json['completedAt'] != null ? DateTime.parse(json['completedAt'] as String) : null,
        milestones: (json['milestones'] as List<dynamic>? ?? [])
            .map((m) => Milestone.fromJson(m as Map<String, dynamic>))
            .toList(),
      );
}
