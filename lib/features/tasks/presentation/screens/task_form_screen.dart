import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/task_entity.dart';
import '../providers/task_controller.dart';

class TaskFormScreen extends ConsumerStatefulWidget {
  final String userId;
  final TaskEntity? task;

  const TaskFormScreen({super.key, required this.userId, this.task});

  @override
  ConsumerState<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends ConsumerState<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;

  DateTime? _dueDate;
  TaskPriority _priority = TaskPriority.medium;

  bool _isSaving = false;

  bool get _isEditing => widget.task != null;

  @override
  void initState() {
    super.initState();

    _titleController = TextEditingController(text: widget.task?.title ?? '');

    _descriptionController = TextEditingController(
      text: widget.task?.description ?? '',
    );

    _dueDate = widget.task?.dueDate;

    _priority = widget.task?.priority ?? TaskPriority.medium;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final today = DateUtils.dateOnly(DateTime.now());

    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? today,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (selectedDate != null && mounted) {
      setState(() {
        _dueDate = selectedDate;
      });
    }
  }

  Future<void> _saveTask() async {
    if (_isSaving) return;

    if (!_formKey.currentState!.validate()) return;

    if (_dueDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a due date.')),
      );
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _isSaving = true;
    });

    final now = DateTime.now();

    final task = TaskEntity(
      id: widget.task?.id ?? '',
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      dueDate: _dueDate!,
      priority: _priority,
      isCompleted: widget.task?.isCompleted ?? false,
      createdAt: widget.task?.createdAt ?? now,
      updatedAt: now,
    );

    try {
      final controller = ref.read(taskControllerProvider);

      final result = _isEditing
          ? await controller.updateTask(widget.userId, task)
          : await controller.createTask(widget.userId, task);

      if (!mounted) return;

      Navigator.of(context).pop(result);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString()),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isSaving,

      child: Scaffold(
        appBar: AppBar(title: Text(_isEditing ? 'Edit Task' : 'Create Task')),

        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),

              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),

                child: Form(
                  key: _formKey,

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,

                    children: [
                      Text(
                        _isEditing ? 'Update your task' : 'Plan your next task',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),

                      const SizedBox(height: 8),

                      const Text('Add the details and set your priority.'),

                      const SizedBox(height: 28),

                      TextFormField(
                        controller: _titleController,
                        enabled: !_isSaving,
                        maxLength: 100,

                        decoration: const InputDecoration(
                          labelText: 'Task title',
                          prefixIcon: Icon(Icons.title_rounded),
                        ),

                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter a task title.';
                          }

                          return null;
                        },
                      ),

                      const SizedBox(height: 16),

                      TextFormField(
                        controller: _descriptionController,
                        enabled: !_isSaving,
                        minLines: 3,
                        maxLines: 5,
                        maxLength: 1000,

                        decoration: const InputDecoration(
                          labelText: 'Description',
                          alignLabelWithHint: true,
                        ),
                      ),

                      const SizedBox(height: 16),

                      OutlinedButton.icon(
                        onPressed: _isSaving ? null : _selectDate,

                        icon: const Icon(Icons.calendar_today_outlined),

                        label: Text(
                          _dueDate == null
                              ? 'Select due date'
                              : DateFormat('dd MMM yyyy').format(_dueDate!),
                        ),

                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 54),
                        ),
                      ),

                      const SizedBox(height: 24),

                      const Text(
                        'Priority',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      const SizedBox(height: 12),

                      Wrap(
                        spacing: 12,
                        runSpacing: 8,
                        children: TaskPriority.values
                            .map(
                              (priority) => ChoiceChip(
                                label: Text(
                                  priority.name[0].toUpperCase() +
                                      priority.name.substring(1),
                                ),

                                selected: _priority == priority,

                                onSelected: _isSaving
                                    ? null
                                    : (_) {
                                        setState(() {
                                          _priority = priority;
                                        });
                                      },
                              ),
                            )
                            .toList(),
                      ),

                      const SizedBox(height: 32),

                      ElevatedButton(
                        onPressed: _isSaving ? null : _saveTask,

                        child: _isSaving
                            ? const SizedBox(
                                height: 22,
                                width: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(_isEditing ? 'Save Changes' : 'Create Task'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
