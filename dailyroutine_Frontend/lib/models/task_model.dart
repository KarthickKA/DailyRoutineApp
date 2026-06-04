class Task {
  final int id;
  final String title;
  final String description;
  final bool completed;

  Task({
    required this.id,
    required this.title,
    this.description = '',
    required this.completed,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id:          json['id'],
      title:       json['title'] ?? '',
      description: json['description'] ?? '',
      completed:   json['completed'] ?? false,
    );
  }

  Task copyWith({String? title, String? description, bool? completed}) {
    return Task(
      id:          id,
      title:       title       ?? this.title,
      description: description ?? this.description,
      completed:   completed   ?? this.completed,
    );
  }
}
