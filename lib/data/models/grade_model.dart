class GradeModel {
  final int? id;
  final String subject;
  final int grade;
  final DateTime date;

  const GradeModel({
    this.id,
    required this.subject,
    required this.grade,
    required this.date,
  });

  factory GradeModel.fromMap(Map<String, dynamic> map) {
    return GradeModel(
      id: map['id'] as int?,
      subject: map['subject'] as String,
      grade: map['grade'] as int,
      date: DateTime.parse(map['date'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'subject': subject,
      'grade': grade,
      'date': date.toIso8601String(),
    };
  }

  GradeModel copyWith({
    int? id,
    String? subject,
    int? grade,
    DateTime? date,
  }) {
    return GradeModel(
      id: id ?? this.id,
      subject: subject ?? this.subject,
      grade: grade ?? this.grade,
      date: date ?? this.date,
    );
  }
}
