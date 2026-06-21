class HomeworkModel {
  final int? id;
  final String subject;
  final String description;
  final DateTime deadline;
  final bool completed;

  const HomeworkModel({
    this.id,
    required this.subject,
    required this.description,
    required this.deadline,
    this.completed = false,
  });

  factory HomeworkModel.fromMap(Map<String, dynamic> map) {
    return HomeworkModel(
      id: map['id'] as int?,
      subject: map['subject'] as String,
      description: map['description'] as String,
      deadline: DateTime.parse(map['deadline'] as String),
      completed: (map['completed'] as int) == 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'subject': subject,
      'description': description,
      'deadline': deadline.toIso8601String(),
      'completed': completed ? 1 : 0,
    };
  }

  HomeworkModel copyWith({
    int? id,
    String? subject,
    String? description,
    DateTime? deadline,
    bool? completed,
  }) {
    return HomeworkModel(
      id: id ?? this.id,
      subject: subject ?? this.subject,
      description: description ?? this.description,
      deadline: deadline ?? this.deadline,
      completed: completed ?? this.completed,
    );
  }
}
