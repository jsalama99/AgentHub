import 'project.dart';

enum ProposalStatus { pending, accepted, declined, withdrawn }

extension ProposalStatusJson on ProposalStatus {
  String get raw => switch (this) {
        ProposalStatus.pending => 'pending',
        ProposalStatus.accepted => 'accepted',
        ProposalStatus.declined => 'declined',
        ProposalStatus.withdrawn => 'withdrawn',
      };

  static ProposalStatus fromRaw(String v) => switch (v) {
        'accepted' => ProposalStatus.accepted,
        'declined' => ProposalStatus.declined,
        'withdrawn' => ProposalStatus.withdrawn,
        _ => ProposalStatus.pending,
      };

  String get label => switch (this) {
        ProposalStatus.pending => 'Pending',
        ProposalStatus.accepted => 'Accepted',
        ProposalStatus.declined => 'Declined',
        ProposalStatus.withdrawn => 'Withdrawn',
      };
}

/// A freelancer's bid on an open [Project].
class Proposal {
  Proposal({
    required this.id,
    required this.projectId,
    required this.bidderId,
    required this.bidderName,
    required this.coverLetter,
    required this.bidAmount,
    this.bidType = BudgetType.fixed,
    this.estimatedDays,
    this.status = ProposalStatus.pending,
    required this.createdAt,
  });

  final String id;
  final String projectId;

  /// User id of the freelancer who placed the bid.
  final String bidderId;

  /// Display name snapshot so the bid renders even without an agent profile.
  final String bidderName;

  String coverLetter;
  double bidAmount;
  BudgetType bidType;
  int? estimatedDays;
  ProposalStatus status;
  DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'projectId': projectId,
        'bidderId': bidderId,
        'bidderName': bidderName,
        'coverLetter': coverLetter,
        'bidAmount': bidAmount,
        'bidType': bidType.raw,
        'estimatedDays': estimatedDays,
        'status': status.raw,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Proposal.fromJson(Map<String, dynamic> json) => Proposal(
        id: json['id'] as String,
        projectId: json['projectId'] as String,
        bidderId: json['bidderId'] as String,
        bidderName: json['bidderName'] as String,
        coverLetter: json['coverLetter'] as String? ?? '',
        bidAmount: (json['bidAmount'] as num).toDouble(),
        bidType: BudgetTypeJson.fromRaw(json['bidType'] as String? ?? 'fixed'),
        estimatedDays: json['estimatedDays'] as int?,
        status: ProposalStatusJson.fromRaw(json['status'] as String? ?? 'pending'),
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
