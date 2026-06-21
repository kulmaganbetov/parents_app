import 'package:flutter/foundation.dart';
import '../../data/models/homework_model.dart';
import '../../data/repositories/homework_repository.dart';

class HomeworkProvider extends ChangeNotifier {
  final HomeworkRepository _repository = HomeworkRepository();

  List<HomeworkModel> _homework = [];
  int _pendingCount = 0;
  bool _loading = false;

  List<HomeworkModel> get homework => _homework;
  int get pendingCount => _pendingCount;
  bool get loading => _loading;

  Future<void> loadHomework() async {
    _loading = true;
    notifyListeners();
    _homework = await _repository.getAllHomework();
    _pendingCount = await _repository.getPendingCount();
    _loading = false;
    notifyListeners();
  }

  Future<void> addHomework(HomeworkModel item) async {
    await _repository.insertHomework(item);
    await loadHomework();
  }

  Future<void> updateHomework(HomeworkModel item) async {
    await _repository.updateHomework(item);
    await loadHomework();
  }

  Future<void> deleteHomework(int id) async {
    await _repository.deleteHomework(id);
    await loadHomework();
  }

  Future<void> toggleCompleted(int id, bool completed) async {
    await _repository.toggleCompleted(id, completed);
    await loadHomework();
  }
}
