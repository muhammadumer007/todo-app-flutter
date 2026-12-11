import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/todo_item.dart';

class TodoApiService {
  TodoApiService({
    http.Client? client,
    String baseUrl = defaultBaseUrl,
  })  : _client = client ?? http.Client(),
        _baseUri = Uri.parse(baseUrl);

  static const String defaultBaseUrl =
      'https://6b1bfc6611ecea21e8b7bea6.mockapi.io/todo';

  final http.Client _client;
  final Uri _baseUri;

  Future<List<TodoItem>> fetchTodos() async {
    final response = await _client.get(_baseUri);
    _ensureSuccess(response, 'fetch todos');

    final decoded = jsonDecode(response.body);
    if (decoded is! List) {
      throw const FormatException('Expected a JSON list from todo API.');
    }

    return decoded
        .whereType<Map<String, dynamic>>()
        .map(TodoItem.fromJson)
        .toList();
  }

  Future<TodoItem> createTodo({
    required String name,
    required String description,
    required String priority,
    bool isComplete = false,
  }) async {
    final payload = TodoItem(
      id: '',
      name: name,
      description: description,
      priority: priority,
      isComplete: isComplete,
    ).toJson();

    final response = await _client.post(
      _baseUri,
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );
    _ensureSuccess(response, 'create todo');

    return TodoItem.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<TodoItem> updateTodo(TodoItem item) async {
    final uri = _baseUri.replace(path: '${_baseUri.path}/${item.id}');
    final response = await _client.put(
      uri,
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode(item.toJson()),
    );
    _ensureSuccess(response, 'update todo');

    return TodoItem.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<void> deleteTodo(String id) async {
    final uri = _baseUri.replace(path: '${_baseUri.path}/$id');
    final response = await _client.delete(uri);
    _ensureSuccess(response, 'delete todo');
  }

  void _ensureSuccess(http.Response response, String action) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Failed to $action (HTTP ${response.statusCode})');
    }
  }

  void dispose() {
    _client.close();
  }
}
