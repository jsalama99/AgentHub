enum BudgetType { hourly, fixed, negotiable }

enum ProjectStatus { open, inProgress, completed, cancelled }

extension BudgetTypeJson on BudgetType {
  String get raw => switch (this) {
        BudgetType.hourly => 'hourly',
        BudgetType.fixed => 'fixed',
        BudgetType.negotiable => 'negotiable',
      };

  static BudgetType fromRaw(String v) => switch (v) {
        'hourly' => BudgetType.hourly,
        'fixed' => BudgetType.fixed,
        _ => BudgetType.negotiable,
      };
}

extension ProjectStatusJson on ProjectStatus {
  String get raw => switch (this) {
        ProjectStatus.open => 'open',
        ProjectStatus.inProgress => 'in_progress',
        ProjectStatus.completed => 'completed',
        ProjectStatus.cancelled => 'cancelled',
      };

  static ProjectStatus fromRaw(String v) => switch (v) {
        'in_progress' => ProjectStatus.inProgress,
        'completed' => ProjectStatus.completed,
        'cancelled' => ProjectStatus.cancelled,
        _ => ProjectStatus.open,
      };

  String get label => switch (this) {
        ProjectStatus.open => 'Open',
        ProjectStatus.inProgress => 'In progress',
        ProjectStatus.completed => 'Completed',
        ProjectStatus.cancelled => 'Cancelled',
      };
}

class Project {
  Project({
    required this.id,
    required this.clientId,
    required this.title,
    required this.description,
    this.requiredSkills = const [],
    this.budget,
    this.budgetType = BudgetType.negotiable,
    this.status = ProjectStatus.open,
    required this.createdAt,
    this.deadline,
    this.location,
    this.isRemote = true,
  });

  final String id;
  final String clientId;
  String title;
  String description;
  List<String> requiredSkills;
  double? budget;
  BudgetType budgetType;
  ProjectStatus status;
  DateTime createdAt;
  DateTime? deadline;
  String? location;
  bool isRemote;

  Map<String, dynamic> toJson() => {
        'id': id,
        'clientId': clientId,
        'title': title,
        'description': description,
        'requiredSkills': requiredSkills,
        'budget': budget,
        'budgetType': budgetType.raw,
        'status': status.raw,
        'createdAt': createdAt.toIso8601String(),
        'deadline': deadline?.toIso8601String(),
        'location': location,
        'isRemote': isRemote,
      };

  factory Project.fromJson(Map<String, dynamic> json) => Project(
        id: json['id'] as String,
        clientId: json['clientId'] as String,
        title: json['title'] as String,
        description: json['description'] as String,
        requiredSkills: List<String>.from(json['requiredSkills'] as List<dynamic>? ?? []),
        budget: (json['budget'] as num?)?.toDouble(),
        budgetType: BudgetTypeJson.fromRaw(json['budgetType'] as String? ?? 'negotiable'),
        status: ProjectStatusJson.fromRaw(json['status'] as String? ?? 'open'),
        createdAt: DateTime.parse(json['createdAt'] as String),
        deadline: json['deadline'] != null ? DateTime.parse(json['deadline'] as String) : null,
        location: json['location'] as String?,
        isRemote: json['isRemote'] as bool? ?? true,
      );
}
