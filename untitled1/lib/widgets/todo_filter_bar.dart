import 'package:material_ui/material_ui.dart';

import '../models/todo_item.dart';
import '../state/todo_controller.dart';

class TodoFilterBar extends StatelessWidget {
  const TodoFilterBar({
    super.key,
    required this.controller,
  });

  final TodoController controller;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: SegmentedButton<TodoFilter>(
        showSelectedIcon: false,
        segments: [
          for (final filter in TodoFilter.values)
            ButtonSegment<TodoFilter>(
              value: filter,
              label: Text('${filter.label} (${controller.countFor(filter)})'),
            ),
        ],
        selected: {controller.filter},
        onSelectionChanged: (selection) {
          controller.setFilter(selection.first);
        },
      ),
    );
  }
}
