import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../models/task.dart';

/// The single source of truth for all tasks. Backed by Hive box "tasks".
///
/// Kept intentionally minimal: add / toggle / delete + a category filter.
/// Easy to defend in a graduation viva.
class TaskProvider extends ChangeNotifier {
  static const String boxName = 'tasks';

  final Box<Task> _box;
  final Uuid _uuid = const Uuid();

  String? _categoryFilter; // null = "All"

  TaskProvider({required Box<Task> box}) : _box = box;

  // ---------------- Getters ----------------

  String? get categoryFilter => _categoryFilter;

  /// Tasks after the active category filter is applied.
  /// Pending tasks first (newest on top), completed tasks at the bottom.
  List<Task> get visibleTasks {
    Iterable<Task> result = _box.values;
    if (_categoryFilter != null) {
      result = result.where((t) => t.category == _categoryFilter);
    }
    final list = result.toList();
    list.sort((a, b) {
      if (a.isCompleted != b.isCompleted) {
        return a.isCompleted ? 1 : -1;
      }
      return b.createdAt.compareTo(a.createdAt);
    });
    return list;
  }

  int get totalCount => _box.length;
  int get completedCount => _box.values.where((t) => t.isCompleted).length;
  int get pendingCount => totalCount - completedCount;

  // ---------------- CRUD ----------------

  Future<void> addTask({
    required String title,
    String category = TaskCategory.personal,
    TaskPriority priority = TaskPriority.medium,
  }) async {
    final task = Task(
      id: _uuid.v4(),
      title: title.trim(),
      category: category,
      priority: priority,
    );
    await _box.put(task.id, task);
    notifyListeners();
  }

  Future<void> toggleComplete(String id) async {
    final task = _box.get(id);
    if (task == null) return;
    task.isCompleted = !task.isCompleted;
    await task.save();
    notifyListeners();
  }

  Future<void> deleteTask(String id) async {
    await _box.delete(id);
    notifyListeners();
  }

  Future<void> clearAll() async {
    await _box.clear();
    notifyListeners();
  }

  // ---------------- UI state ----------------

  void setCategoryFilter(String? category) {
    _categoryFilter = category;
    notifyListeners();
  }
}
