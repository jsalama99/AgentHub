enum UserType { developer, client, both }

extension UserTypeJson on UserType {
  String get raw => switch (this) {
        UserType.developer => 'developer',
        UserType.client => 'client',
        UserType.both => 'both',
      };

  static UserType fromRaw(String v) => switch (v) {
        'developer' => UserType.developer,
        'client' => UserType.client,
        _ => UserType.both,
      };
}

class AppUser {
  AppUser({
    required this.id,
    required this.email,
    required this.name,
    required this.userType,
    this.profileImageURL,
    required this.createdAt,
    this.isVerified = false,
  });

  final String id;
  final String email;
  final String name;
  final UserType userType;
  final String? profileImageURL;
  final DateTime createdAt;
  final bool isVerified;

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'name': name,
        'userType': userType.raw,
        'profileImageURL': profileImageURL,
        'createdAt': createdAt.toIso8601String(),
        'isVerified': isVerified,
      };

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
        id: json['id'] as String,
        email: json['email'] as String,
        name: json['name'] as String,
        userType: UserTypeJson.fromRaw(json['userType'] as String),
        profileImageURL: json['profileImageURL'] as String?,
        createdAt: DateTime.parse(json['createdAt'] as String),
        isVerified: json['isVerified'] as bool? ?? false,
      );
}
