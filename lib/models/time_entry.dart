

class TimeEntry {
  final String id;
  String projectId;
  String taskId;
  double totalHours; 
  DateTime date;
  String notes;

  TimeEntry({
    required this.id,
    required this.projectId,
    required this.taskId,
    required this.totalHours,
    required this.date,
    this.notes = '',
  });

 
  int get hours => totalHours.floor();

  int get minutes => ((totalHours - hours) * 60).round();

  
  String get durationLabel {
    if (hours > 0 && minutes > 0) return '${hours}h ${minutes}m';
    if (hours > 0) return '${hours}h';
    return '${minutes}m';
  }

  
  Map<String, dynamic> toJson() => {
        'id': id,
        'projectId': projectId,
        'taskId': taskId,
        'totalHours': totalHours,
        'date': date.toIso8601String(),
        'notes': notes,
      };

  
  factory TimeEntry.fromJson(Map<String, dynamic> json) => TimeEntry(
        id: json['id'] as String,
        projectId: json['projectId'] as String,
        taskId: json['taskId'] as String,
        totalHours: (json['totalHours'] as num).toDouble(),
        date: DateTime.parse(json['date'] as String),
        notes: (json['notes'] as String?) ?? '',
      );

  @override
  bool operator ==(Object other) => other is TimeEntry && other.id == id;

  @override
  int get hashCode => id.hashCode;
}