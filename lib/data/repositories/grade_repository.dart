import 'package:sqflite/sqflite.dart';
import '../../core/database/database_helper.dart';
import '../models/grade_model.dart';

class GradeRepository {
  Future<Database> get _db => DatabaseHelper.instance.database;

  Future<List<GradeModel>> getAllGrades() async {
    final db = await _db;
    final results = await db.query('grades', orderBy: 'date DESC');
    return results.map(GradeModel.fromMap).toList();
  }

  Future<double?> getAverageGrade() async {
    final db = await _db;
    final result = await db.rawQuery('SELECT AVG(grade) as avg FROM grades');
    final avg = result.first['avg'];
    if (avg == null) return null;
    return (avg as num).toDouble();
  }

  Future<GradeModel?> getLatestGrade() async {
    final grades = await getAllGrades();
    if (grades.isEmpty) return null;
    return grades.first;
  }

  Future<int> insertGrade(GradeModel grade) async {
    final db = await _db;
    return db.insert('grades', grade.toMap());
  }

  Future<void> deleteGrade(int id) async {
    final db = await _db;
    await db.delete('grades', where: 'id = ?', whereArgs: [id]);
  }
}
