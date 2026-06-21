import 'package:sqflite/sqflite.dart';
import '../../core/database/database_helper.dart';
import '../models/student_model.dart';

class StudentRepository {
  Future<Database> get _db => DatabaseHelper.instance.database;

  Future<StudentModel?> getStudent() async {
    final db = await _db;
    final results = await db.query('student', limit: 1);
    if (results.isEmpty) return null;
    return StudentModel.fromMap(results.first);
  }

  Future<StudentModel> getOrCreateStudent() async {
    final existing = await getStudent();
    if (existing != null) return existing;

    final db = await _db;
    final id = await db.insert('student', {
      'child_name': '',
      'school': '',
      'class_name': '',
    });
    return StudentModel(
      id: id,
      childName: '',
      school: '',
      className: '',
    );
  }

  Future<void> updateStudent(StudentModel student) async {
    final db = await _db;
    if (student.id == null) {
      await db.insert('student', student.toMap());
    } else {
      await db.update(
        'student',
        student.toMap(),
        where: 'id = ?',
        whereArgs: [student.id],
      );
    }
  }
}
