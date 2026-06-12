class TaskModel {
  final int? id;
  final int userId;
  final String title;
  final String zone;
  final String priority;
  final int completed; // 0 or 1

  TaskModel({this.id, required this.userId, required this.title, this.zone = 'Work', this.priority = 'Medium', this.completed = 0});

  Map<String, Object?> toMap() => {
        'id': id,
        'userId': userId,
        'title': title,
        'zone': zone,
        'priority': priority,
        'completed': completed,
      };

  factory TaskModel.fromMap(Map<String, Object?> m) => TaskModel(
        id: m['id'] as int?,
        userId: m['userId'] as int,
        title: m['title'] as String,
        zone: m['zone'] as String,
        priority: m['priority'] as String,
        completed: m['completed'] as int,
      );
}
