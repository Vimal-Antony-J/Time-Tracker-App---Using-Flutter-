

class Project {
  final String id;
  String name;
  String color; 

  Project({
    required this.id,
    required this.name,
    this.color = '#4A90D9',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'color': color,
      };

 
  factory Project.fromJson(Map<String, dynamic> json) => Project(
        id: json['id'] as String,
        name: json['name'] as String,
        color: (json['color'] as String?) ?? '#4A90D9',
      );

  @override
  bool operator ==(Object other) => other is Project && other.id == id;

  @override
  int get hashCode => id.hashCode;
}