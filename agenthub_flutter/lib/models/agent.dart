enum AvailabilityStatus { available, busy, unavailable }

extension AvailabilityJson on AvailabilityStatus {
  String get raw => switch (this) {
        AvailabilityStatus.available => 'available',
        AvailabilityStatus.busy => 'busy',
        AvailabilityStatus.unavailable => 'unavailable',
      };

  static AvailabilityStatus fromRaw(String v) => switch (v) {
        'busy' => AvailabilityStatus.busy,
        'unavailable' => AvailabilityStatus.unavailable,
        _ => AvailabilityStatus.available,
      };
}

class Agent {
  Agent({
    required this.id,
    required this.userId,
    required this.displayName,
    required this.bio,
    this.skills = const [],
    this.hourlyRate,
    this.projectRate,
    this.experience = 0,
    this.portfolioURL,
    this.profileImageURL,
    this.location,
    this.availability = AvailabilityStatus.available,
    this.rating = 0,
    this.reviewCount = 0,
    this.completedProjects = 0,
    required this.createdAt,
    this.isVerified = false,
  });

  final String id;
  final String userId;
  String displayName;
  String bio;
  List<String> skills;
  double? hourlyRate;
  double? projectRate;
  int experience;
  String? portfolioURL;
  String? profileImageURL;
  String? location;
  AvailabilityStatus availability;
  double rating;
  int reviewCount;
  int completedProjects;
  DateTime createdAt;
  bool isVerified;

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'displayName': displayName,
        'bio': bio,
        'skills': skills,
        'hourlyRate': hourlyRate,
        'projectRate': projectRate,
        'experience': experience,
        'portfolioURL': portfolioURL,
        'profileImageURL': profileImageURL,
        'location': location,
        'availability': availability.raw,
        'rating': rating,
        'reviewCount': reviewCount,
        'completedProjects': completedProjects,
        'createdAt': createdAt.toIso8601String(),
        'isVerified': isVerified,
      };

  factory Agent.fromJson(Map<String, dynamic> json) => Agent(
        id: json['id'] as String,
        userId: json['userId'] as String,
        displayName: json['displayName'] as String,
        bio: json['bio'] as String,
        skills: List<String>.from(json['skills'] as List<dynamic>? ?? []),
        hourlyRate: (json['hourlyRate'] as num?)?.toDouble(),
        projectRate: (json['projectRate'] as num?)?.toDouble(),
        experience: json['experience'] as int? ?? 0,
        portfolioURL: json['portfolioURL'] as String?,
        profileImageURL: json['profileImageURL'] as String?,
        location: json['location'] as String?,
        availability: AvailabilityJson.fromRaw(json['availability'] as String? ?? 'available'),
        rating: (json['rating'] as num?)?.toDouble() ?? 0,
        reviewCount: json['reviewCount'] as int? ?? 0,
        completedProjects: json['completedProjects'] as int? ?? 0,
        createdAt: DateTime.parse(json['createdAt'] as String),
        isVerified: json['isVerified'] as bool? ?? false,
      );
}
