import 'package:flutter/material.dart';

class Task {
  final int? id;
  final String title;
  final String description;
  final DateTime deadline;
  final Color color;
  final String? img;

  const Task({
    this.id,
    required this.title,
    required this.description,
    required this.deadline,
    required this.color,
    this.img,
  });

  // Convert a task into a database record.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'deadline': deadline.toIso8601String(),
      'color': color.toARGB32(),
      'img': img,
    };
  }

  // Convert a database record back into a task.
  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'] as int,
      title: map['title'] as String,
      description: map['description'] as String,
      deadline: DateTime.parse(map['deadline'] as String),
      color: Color(map['color'] as int),
      img: map['img'] as String?,
    );
  }
}