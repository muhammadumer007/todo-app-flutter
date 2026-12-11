import 'package:material_ui/material_ui.dart';

import '../models/todo_item.dart';

typedef TodoSheetResult = ({
  String name,
  String description,
  String priority,
  bool isComplete,
});

Future<TodoSheetResult?> showAddTodoSheet(
  BuildContext context, {
  TodoItem? initialItem,
}) {
  return showModalBottomSheet<TodoSheetResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) => _AddTodoSheet(initialItem: initialItem),
  );
}

class _AddTodoSheet extends StatefulWidget {
  const _AddTodoSheet({this.initialItem});

  final TodoItem? initialItem;

  @override
  State<_AddTodoSheet> createState() => _AddTodoSheetState();
}

class _AddTodoSheetState extends State<_AddTodoSheet> {
  static const List<String> _presets = ['Low', 'Normal', 'High'];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _priorityController;
  late bool _isComplete;

  bool get _isEditing => widget.initialItem != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.initialItem?.name ?? '',
    );
    _descriptionController = TextEditingController(
      text: widget.initialItem?.description ?? '',
    );
    _priorityController = TextEditingController(
      text: widget.initialItem?.priority ?? 'Normal',
    );
    _isComplete = widget.initialItem?.isComplete ?? false;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priorityController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    Navigator.of(context).pop((
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim(),
      priority: _priorityController.text.trim().isEmpty
          ? 'Normal'
          : _priorityController.text.trim(),
      isComplete: _isComplete,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, bottomInset + 20),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _isEditing ? 'Edit Todo' : 'New Todo',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                autofocus: true,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: 'Name',
                  hintText: 'Enter todo name',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descriptionController,
                minLines: 2,
                maxLines: 3,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: 'Description',
                  hintText: 'Enter description',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _priorityController,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submit(),
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: 'Priority',
                  hintText: 'e.g. Low, Normal, High, priority 1',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: [
                  for (final preset in _presets)
                    ChoiceChip(
                      label: Text(preset),
                      selected: _priorityController.text.trim().toLowerCase() ==
                          preset.toLowerCase(),
                      onSelected: (_) {
                        setState(() {
                          _priorityController.text = preset;
                        });
                      },
                    ),
                ],
              ),
              if (_isEditing) ...[
                const SizedBox(height: 8),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Completed'),
                  value: _isComplete,
                  onChanged: (value) {
                    setState(() => _isComplete = value);
                  },
                ),
              ],
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: _submit,
                      child: Text(_isEditing ? 'Save Changes' : 'Add Todo'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
