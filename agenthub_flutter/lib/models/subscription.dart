enum SubscriptionTier { free, basic, professional, enterprise }

extension SubscriptionTierJson on SubscriptionTier {
  String get raw => switch (this) {
        SubscriptionTier.free => 'free',
        SubscriptionTier.basic => 'basic',
        SubscriptionTier.professional => 'professional',
        SubscriptionTier.enterprise => 'enterprise',
      };

  static SubscriptionTier fromRaw(String v) => switch (v) {
        'basic' => SubscriptionTier.basic,
        'professional' => SubscriptionTier.professional,
        'enterprise' => SubscriptionTier.enterprise,
        _ => SubscriptionTier.free,
      };
}

class Subscription {
  Subscription({
    required this.id,
    required this.userId,
    this.tier = SubscriptionTier.free,
    required this.startDate,
    this.endDate,
    this.isActive = true,
    this.autoRenew = false,
  });

  final String id;
  final String userId;
  SubscriptionTier tier;
  DateTime startDate;
  DateTime? endDate;
  bool isActive;
  bool autoRenew;

  int get maxActiveProjects => switch (tier) {
        SubscriptionTier.free => 1,
        SubscriptionTier.basic => 5,
        SubscriptionTier.professional => 20,
        SubscriptionTier.enterprise => -1,
      };

  bool get canMessageAgents => tier != SubscriptionTier.free;

  int get maxProfileViews => switch (tier) {
        SubscriptionTier.free => 10,
        SubscriptionTier.basic => 100,
        SubscriptionTier.professional => 1000,
        SubscriptionTier.enterprise => -1,
      };

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'tier': tier.raw,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate?.toIso8601String(),
        'isActive': isActive,
        'autoRenew': autoRenew,
      };

  factory Subscription.fromJson(Map<String, dynamic> json) => Subscription(
        id: json['id'] as String,
        userId: json['userId'] as String,
        tier: SubscriptionTierJson.fromRaw(json['tier'] as String? ?? 'free'),
        startDate: DateTime.parse(json['startDate'] as String),
        endDate: json['endDate'] != null ? DateTime.parse(json['endDate'] as String) : null,
        isActive: json['isActive'] as bool? ?? true,
        autoRenew: json['autoRenew'] as bool? ?? false,
      );
}
