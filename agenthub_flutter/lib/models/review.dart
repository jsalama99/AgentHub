/// Feedback left by either party after a contract completes.
class Review {
  Review({
    required this.id,
    required this.contractId,
    required this.projectId,
    required this.reviewerId,
    required this.reviewerName,
    required this.revieweeId,
    required this.rating,
    this.comment = '',
    required this.createdAt,
  });

  final String id;
  final String contractId;
  final String projectId;
  final String reviewerId;
  final String reviewerName;
  final String revieweeId;

  /// 1–5 stars.
  final double rating;
  final String comment;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'contractId': contractId,
        'projectId': projectId,
        'reviewerId': reviewerId,
        'reviewerName': reviewerName,
        'revieweeId': revieweeId,
        'rating': rating,
        'comment': comment,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Review.fromJson(Map<String, dynamic> json) => Review(
        id: json['id'] as String,
        contractId: json['contractId'] as String,
        projectId: json['projectId'] as String,
        reviewerId: json['reviewerId'] as String,
        reviewerName: json['reviewerName'] as String? ?? '',
        revieweeId: json['revieweeId'] as String,
        rating: (json['rating'] as num).toDouble(),
        comment: json['comment'] as String? ?? '',
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
