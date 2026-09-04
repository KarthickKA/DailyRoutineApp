import 'package:flutter/material.dart';

class Task {
  final int id;
  final String title;
  final String? category;
  final String? priority;
  final String? completionNote;
  final String description;
  final bool completed;

  Task({
    required this.id,
    required this.title,
    this.category,
    this.priority,
    this.completionNote,
    this.description = '',
    required this.completed,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id:          json['id'],
      title:       json['title'] ?? '',
      category:    json['category'],
      priority:    json['priority'],
      completionNote: json['completionNote'],
      description: json['description'] ?? '',
      completed:   json['completed'] ?? false,
    );
  }

  Task copyWith({
    String? title,
    String? description,
    bool? completed,
    String? category,
    String? priority,
    String? completionNote,
  }) {
    return Task(
      id:          id,
      title:       title       ?? this.title,
      description: description ?? this.description,
      completed:   completed   ?? this.completed,
      category:    category    ?? this.category,
      priority:    priority    ?? this.priority,
      completionNote: completionNote ?? this.completionNote,
    );
  }
}

// ─── TASK CATEGORY ──────────────────────────────────────────
class TaskCategory {
  static const List<String> all = [
    'All', 'Work', 'Personal', 'Health', 'Study', 'Finance'
  ];

  static Map<String, IconData> icons = {
    'Work': Icons.work,
    'Personal': Icons.favorite,
    'Health': Icons.fitness_center,
    'Study': Icons.book,
    'Finance': Icons.money,
  };

  static Map<String, Color> color = {
    'Work': Colors.blue,
    'Personal': Colors.pink,
    'Health': Colors.green,
    'Study': Colors.amber,
    'Finance': Colors.orange,
  };
}

// ─── TASK PRIORITY ──────────────────────────────────────────
class TaskPriority {
  static const List<String> all = [
    'All', 'High', 'Medium', 'Low'
  ];

  static Map<String, IconData> icons = {
    'High': Icons.error,
    'Medium': Icons.arrow_forward,
    'Low': Icons.arrow_back,
  };

  static Map<String, Color> color = {
    'High': Colors.red,
    'Medium': Colors.amber,
    'Low': Colors.grey,
  };
}
