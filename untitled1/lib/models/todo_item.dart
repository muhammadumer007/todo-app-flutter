enum TodoFilter {
  all('All'),
  active('Active'),
  done('Done');

  const TodoFilter(this.label);

  final String label;
}

class TodoItem {
  const TodoItem({
    required this.id,
    required this.name,
    this.description = '',
    this.priority = 'Normal',
    this.isComplete = false,
  });

  final String id;
  final String name;
  final String description;
  final String priority;
  final bool isComplete;

  factory TodoItem.fromJson(Map<String, dynamic> json) {
    return TodoItem(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['discription']?.toString() ?? '',
      priority: json['priority']?.toString() ?? 'Normal',
      isComplete: _parseIsComplete(json['is_complete']),
    );
  }

  Map<String, dynamic> toJson({bool includeId = false}) {
    return {
      if (includeId && id.isNotEmpty) 'id': id,
      'name': name,
      'discription': description,
      'is_complete': isComplete,
      'priority': priority,
    };
  }

  TodoItem copyWith({
    String? id,
    String? name,
    String? description,
    String? priority,
    bool? isComplete,
  }) {
    return TodoItem(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      priority: priority ?? this.priority,
      isComplete: isComplete ?? this.isComplete,
    );
  }

  static bool _parseIsComplete(Object? value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final normalized = value.trim().toLowerCase();
      return normalized == 'true' || normalized == '1' || normalized == 'yes';
    }
    return false;
  }
}
