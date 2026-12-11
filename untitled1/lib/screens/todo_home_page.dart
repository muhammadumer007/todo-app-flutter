import 'package:material_ui/material_ui.dart';

import '../models/todo_item.dart';
import '../state/todo_controller.dart';
import '../widgets/add_todo_sheet.dart';
import '../widgets/todo_filter_bar.dart';
import '../widgets/todo_tile.dart';

class TodoHomePage extends StatefulWidget {
  const TodoHomePage({
    super.key,
    this.controller,
  });

  final TodoController? controller;

  @override
  State<TodoHomePage> createState() => _TodoHomePageState();
}

class _TodoHomePageState extends State<TodoHomePage> {
  late final TodoController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? TodoController();
    _controller.loadTodos();
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  Future<void> _openAddSheet() async {
    final result = await showAddTodoSheet(context);
    if (result == null) return;

    final ok = await _controller.addTodo(
      name: result.name,
      description: result.description,
      priority: result.priority,
    );
    if (!ok && mounted) {
      _showErrorSnackBar(_controller.errorMessage ?? 'Could not create todo.');
    }
  }

  Future<void> _openEditSheet(TodoItem item) async {
    final result = await showAddTodoSheet(context, initialItem: item);
    if (result == null) return;

    final ok = await _controller.updateTodo(
      id: item.id,
      name: result.name,
      description: result.description,
      priority: result.priority,
      isComplete: result.isComplete,
    );
    if (!ok && mounted) {
      _showErrorSnackBar(_controller.errorMessage ?? 'Could not update todo.');
    }
  }

  Future<void> _handleToggle(TodoItem item) async {
    final ok = await _controller.toggleTodo(item.id);
    if (!ok && mounted) {
      _showErrorSnackBar(_controller.errorMessage ?? 'Could not update status.');
    }
  }

  Future<void> _handleDelete(TodoItem item) async {
    final removed = await _controller.deleteTodo(item.id);
    if (!mounted) return;

    if (removed == null) {
      _showErrorSnackBar(_controller.errorMessage ?? 'Could not delete todo.');
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(content: Text('Deleted "${removed.name}"')),
    );
  }

  void _showErrorSnackBar(String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final visibleItems = _controller.filteredItems;
        final activeCount = _controller.activeCount;
        final totalCount = _controller.totalCount;
        final doneCount = _controller.doneCount;

        return Scaffold(
          appBar: AppBar(
            centerTitle: false,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('My Tasks'),
                Text(
                  '$activeCount pending • $totalCount total',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: 'Refresh from API',
                onPressed: _controller.isLoading ? null : _controller.loadTodos,
                icon: const Icon(Icons.refresh),
              ),
              if (doneCount > 0)
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: TextButton(
                    onPressed: _controller.isBusy
                        ? null
                        : _controller.clearCompleted,
                    child: const Text('Clear done'),
                  ),
                ),
            ],
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Column(
                children: [
                  if (_controller.isBusy)
                    const LinearProgressIndicator(minHeight: 2),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: TodoFilterBar(controller: _controller),
                  ),
                  Expanded(
                    child: _buildBody(visibleItems),
                  ),
                ],
              ),
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _controller.isBusy ? null : _openAddSheet,
            icon: const Icon(Icons.add),
            label: const Text('Add Todo'),
          ),
        );
      },
    );
  }

  Widget _buildBody(List<TodoItem> visibleItems) {
    if (_controller.isLoading && _controller.items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_controller.errorMessage != null && _controller.items.isEmpty) {
      return _ErrorTodoState(
        message: _controller.errorMessage!,
        onRetry: _controller.loadTodos,
      );
    }

    if (visibleItems.isEmpty) {
      return _EmptyTodoState(
        filter: _controller.filter,
        onAddTask: _openAddSheet,
      );
    }

    return RefreshIndicator(
      onRefresh: _controller.loadTodos,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        itemCount: visibleItems.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final item = visibleItems[index];
          return TodoTile(
            item: item,
            onToggle: () => _handleToggle(item),
            onDelete: () => _handleDelete(item),
            onEdit: () => _openEditSheet(item),
          );
        },
      ),
    );
  }
}

class _ErrorTodoState extends StatelessWidget {
  const _ErrorTodoState({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off_rounded,
              size: 40,
              color: colorScheme.error,
            ),
            const SizedBox(height: 12),
            Text(
              'Could not load todos',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.tonalIcon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyTodoState extends StatelessWidget {
  const _EmptyTodoState({
    required this.filter,
    required this.onAddTask,
  });

  final TodoFilter filter;
  final VoidCallback onAddTask;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final message = switch (filter) {
      TodoFilter.all => 'No todos yet',
      TodoFilter.active => 'No pending todos — enjoy your day!',
      TodoFilter.done => 'No completed todos yet',
    };

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: colorScheme.secondaryContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                Icons.check_rounded,
                size: 28,
                color: colorScheme.onSecondaryContainer,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            if (filter != TodoFilter.done) ...[
              const SizedBox(height: 12),
              FilledButton.tonalIcon(
                onPressed: onAddTask,
                icon: const Icon(Icons.add),
                label: const Text('Add Todo'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
