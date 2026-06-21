import 'package:sqflite/sqflite.dart';
import '../../core/database/database_helper.dart';
import '../models/homework_model.dart';

class HomeworkRepository {
  Future<Database> get _db => DatabaseHelper.instance.database;

  Future<List<HomeworkModel>> getAllHomework() async {
    final db = await _db;
    final results = await db.query('homework', orderBy: 'deadline ASC');
    return results.map(HomeworkModel.fromMap).toList();
  }

  Future<int> getPendingCount() async {
    final db = await _db;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM homework WHERE completed = 0',
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> insertHomework(HomeworkModel homework) async {
    final db = await _db;
    return db.insert('homework', homework.toMap());
  }

  Future<void> updateHomework(HomeworkModel homework) async {
    final db = await _db;
    await db.update(
      'homework',
      homework.toMap(),
      where: 'id = ?',
      whereArgs: [homework.id],
    );
  }

  Future<void> deleteHomework(int id) async {
    final db = await _db;
    await db.delete('homework', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> toggleCompleted(int id, bool completed) async {
    final db = await _db;
    await db.update(
      'homework',
      {'completed': completed ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
