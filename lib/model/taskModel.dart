class Task {
  final int id;
  final String title;
  final String descruiption;
  final bool isCompleted;

  Task({
    required this.id,
    required this.title,
    required this.descruiption,
    required this.isCompleted,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'],
      title: json['title'],
      descruiption: json['descruiption'] ?? '',
      isCompleted: json['is_completed'] == 1 || json['is_completed'] == true,
    );
  }
}
