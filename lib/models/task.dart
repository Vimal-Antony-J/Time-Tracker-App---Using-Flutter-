// lib/models/task.dart

class Task {
  final String id;
  String name;
  String projectId; 

  Task({
    required this.id,
    required this.name,
    required this.projectId,
  });

  
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'projectId': projectId,
      };

  
  factory Task.fromJson(Map<String, dynamic> json) => Task(
        id: json['id'] as String,
        name: json['name'] as String,
        projectId: json['projectId'] as String,
      );

  @override
  bool operator ==(Object other) => other is Task && other.id == id;

  @override
  int get hashCode => id.hashCode;
}