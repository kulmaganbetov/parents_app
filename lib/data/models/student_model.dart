class StudentModel {
  final int? id;
  final String childName;
  final String school;
  final String className;

  const StudentModel({
    this.id,
    required this.childName,
    required this.school,
    required this.className,
  });

  factory StudentModel.fromMap(Map<String, dynamic> map) {
    return StudentModel(
      id: map['id'] as int?,
      childName: map['child_name'] as String,
      school: map['school'] as String,
      className: map['class_name'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'child_name': childName,
      'school': school,
      'class_name': className,
    };
  }

  StudentModel copyWith({
    int? id,
    String? childName,
    String? school,
    String? className,
  }) {
    return StudentModel(
      id: id ?? this.id,
      childName: childName ?? this.childName,
      school: school ?? this.school,
      className: className ?? this.className,
    );
  }
}
