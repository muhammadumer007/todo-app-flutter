import 'package:material_ui/material_ui.dart';

import '../models/todo_item.dart';
import '../services/todo_api_service.dart';

class TodoController extends ChangeNotifier {
  TodoController({TodoApiService? apiService})
      : _apiService = apiService ?? TodoApiService(),
        _ownsApiService = apiService == null;

  final TodoApiService _apiService;
  final bool _ownsApiService;

  final List<TodoItem> _items = [];
  TodoFilter _filter = TodoFilter.all;
  bool _isLoading = false;
  bool _isBusy = false;
  String? _errorMessage;

  TodoFilter get filter => _filter;

  bool get isLoading => _isLoading;

  bool get isBusy => _isBusy;

  String? get errorMessage => _errorMessage;

  List<TodoItem> get items => List.unmodifiable(_items);

  int get totalCount => _items.length;

  int get activeCount => _items.where((item) => !item.isComplete).length;

  int get doneCount => _items.where((item) => item.isComplete).length;

  int countFor(TodoFilter target) {
    return switch (target) {
      TodoFilter.all => totalCount,
      TodoFilter.active => activeCount,
      TodoFilter.done => doneCount,
    };
  }

  List<TodoItem> get filteredItems {
    return switch (_filter) {
      TodoFilter.all => List.unmodifiable(_items),
      TodoFilter.active =>
        List.unmodifiable(_items.where((item) => !item.isComplete)),
      TodoFilter.done =>
        List.unmodifiable(_items.where((item) => item.isComplete)),
    };
  }

  void setFilter(TodoFilter nextFilter) {
    if (_filter == nextFilter) return;
    _filter = nextFilter;
    notifyListeners();
  }

  Future<void> loadTodos() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final fetched = await _apiService.fetchTodos();
      _items
        ..clear()
        ..addAll(fetched);
    } catch (error) {
      _errorMessage = error.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addTodo({
    required String name,
    required String description,
    required String priority,
  }) async {
    final cleanName = name.trim();
    if (cleanName.isEmpty) return false;

    _isBusy = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final created = await _apiService.createTodo(
        name: cleanName,
        description: description.trim(),
        priority: priority.trim().isEmpty ? 'Normal' : priority.trim(),
      );
      _items.insert(0, created);
      return true;
    } catch (error) {
      _errorMessage = error.toString();
      return false;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<bool> updateTodo({
    required String id,
    required String name,
    required String description,
    required String priority,
    required bool isComplete,
  }) async {
    final cleanName = name.trim();
    if (cleanName.isEmpty) return false;

    final index = _items.indexWhere((item) => item.id == id);
    if (index == -1) return false;

    final previous = _items[index];
    final updated = previous.copyWith(
      name: cleanName,
      description: description.trim(),
      priority: priority.trim().isEmpty ? 'Normal' : priority.trim(),
      isComplete: isComplete,
    );

    _items[index] = updated;
    _errorMessage = null;
    notifyListeners();

    try {
      final saved = await _apiService.updateTodo(updated);
      final currentIndex = _items.indexWhere((item) => item.id == id);
      if (currentIndex != -1) {
        _items[currentIndex] = saved;
      }
      notifyListeners();
      return true;
    } catch (error) {
      final currentIndex = _items.indexWhere((item) => item.id == id);
      if (currentIndex != -1) {
        _items[currentIndex] = previous;
      }
      _errorMessage = error.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> toggleTodo(String id) async {
    final index = _items.indexWhere((item) => item.id == id);
    if (index == -1) return false;

    final item = _items[index];
    return updateTodo(
      id: item.id,
      name: item.name,
      description: item.description,
      priority: item.priority,
      isComplete: !item.isComplete,
    );
  }

  Future<TodoItem?> deleteTodo(String id) async {
    final index = _items.indexWhere((item) => item.id == id);
    if (index == -1) return null;

    final removed = _items.removeAt(index);
    _errorMessage = null;
    notifyListeners();

    try {
      await _apiService.deleteTodo(id);
      return removed;
    } catch (error) {
      final safeIndex = index.clamp(0, _items.length);
      _items.insert(safeIndex, removed);
      _errorMessage = error.toString();
      notifyListeners();
      return null;
    }
  }

  Future<bool> clearCompleted() async {
    final completedIds = _items
        .where((item) => item.isComplete)
        .map((item) => item.id)
        .toList();
    if (completedIds.isEmpty) return true;

    _isBusy = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await Future.wait(completedIds.map(_apiService.deleteTodo));
      _items.removeWhere((item) => completedIds.contains(item.id));
      return true;
    } catch (error) {
      _errorMessage = error.toString();
      return false;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    if (_ownsApiService) {
      _apiService.dispose();
    }
    super.dispose();
  }
}
