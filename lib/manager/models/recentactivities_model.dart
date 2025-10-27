class Activity {
  final int id;
  final String activityName;
  final DateTime createdAt;

  Activity({
    required this.id,
    required this.activityName,
    required this.createdAt,
  });

  factory Activity.fromJson(Map<String, dynamic> json) {
    return Activity(
      id: json['id'],
      activityName: json['activity_name'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'activity_name': activityName,
      'created_at': createdAt.toIso8601String(),
    };
  }
}