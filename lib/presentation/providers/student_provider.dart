import 'package:flutter/foundation.dart';
import '../../data/models/student_model.dart';
import '../../data/repositories/student_repository.dart';

class StudentProvider extends ChangeNotifier {
  final StudentRepository _repository = StudentRepository();

  StudentModel? _student;
  bool _loading = false;

  StudentModel? get student => _student;
  bool get loading => _loading;

  Future<void> loadStudent() async {
    _loading = true;
    notifyListeners();
    _student = await _repository.getOrCreateStudent();
    _loading = false;
    notifyListeners();
  }

  Future<void> updateStudent(StudentModel student) async {
    await _repository.updateStudent(student);
    _student = student;
    notifyListeners();
  }
}
