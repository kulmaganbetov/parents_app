import 'package:flutter/foundation.dart';
import '../../data/models/grade_model.dart';
import '../../data/repositories/grade_repository.dart';

class GradeProvider extends ChangeNotifier {
  final GradeRepository _repository = GradeRepository();

  List<GradeModel> _grades = [];
  double? _average;
  bool _loading = false;

  List<GradeModel> get grades => _grades;
  double? get average => _average;
  bool get loading => _loading;

  Future<void> loadGrades() async {
    _loading = true;
    notifyListeners();
    _grades = await _repository.getAllGrades();
    _average = await _repository.getAverageGrade();
    _loading = false;
    notifyListeners();
  }

  Future<GradeModel?> getLatestGrade() => _repository.getLatestGrade();

  Future<void> addGrade(GradeModel grade) async {
    await _repository.insertGrade(grade);
    await loadGrades();
  }

  Future<void> deleteGrade(int id) async {
    await _repository.deleteGrade(id);
    await loadGrades();
  }
}
