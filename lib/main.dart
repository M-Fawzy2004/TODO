import 'package:flutter/material.dart';
import 'models/task.dart';
import 'widgets/task_card.dart';
import 'widgets/task_filter.dart';
import 'widgets/task_form_sheet.dart';

void main() => runApp(const TaskManagerApp());

class TaskManagerApp extends StatelessWidget {
  const TaskManagerApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Taskly',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF8B9CFF),
        brightness: Brightness.dark,
        surface: const Color(0xFF1B1E25),
      ),
      scaffoldBackgroundColor: const Color(0xFF111318),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF111318),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF242833),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    ),
    home: const TaskHomePage(),
  );
}

class TaskHomePage extends StatefulWidget {
  const TaskHomePage({super.key});
  @override
  State<TaskHomePage> createState() => _TaskHomePageState();
}

class _TaskHomePageState extends State<TaskHomePage> {
  final List<Task> _tasks = [];
  TaskFilter _selectedFilter = TaskFilter.all;
  List<Task> get _visibleTasks => _tasks
      .where(
        (task) => switch (_selectedFilter) {
          TaskFilter.all => true,
          TaskFilter.pending => !task.isCompleted,
          TaskFilter.completed => task.isCompleted,
        },
      )
      .toList();
  String get _emptyMessage => switch (_selectedFilter) {
    TaskFilter.all => 'No tasks yet',
    TaskFilter.pending => 'No pending tasks',
    TaskFilter.completed => 'No completed tasks',
  };
  Future<void> _openTaskForm([Task? task]) async {
    final result = await showModalBottomSheet<Task>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => TaskFormSheet(task: task),
    );
    if (result == null || !mounted) return;
    setState(() {
      if (task == null) {
        _tasks.add(result);
      } else {
        final index = _tasks.indexWhere((item) => item.id == result.id);
        if (index != -1) {
          _tasks[index] = result;
        }
      }
    });
  }

  void _toggleTask(Task task) => setState(() {
    final i = _tasks.indexWhere((item) => item.id == task.id);
    _tasks[i] = task.copyWith(isCompleted: !task.isCompleted);
  });
  Future<void> _confirmDelete(Task task) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Task?'),
        content: const Text('Are you sure you want to delete this task?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (result == true && mounted) {
      setState(() => _tasks.removeWhere((item) => item.id == task.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final tasks = _visibleTasks;
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 72,
        title: const Text(
          'Taskly',
          style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: -.5),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openTaskForm,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add task'),
      ),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Task Management',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -.8,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Stay focused on what matters today.',
                style: TextStyle(color: Color(0xFFAAAFBD)),
              ),
              const SizedBox(height: 28),
              TaskFilterBar(
                selected: _selectedFilter,
                onSelected: (filter) =>
                    setState(() => _selectedFilter = filter),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: tasks.isEmpty
                    ? _EmptyTaskState(message: _emptyMessage)
                    : ListView.separated(
                        itemCount: tasks.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (_, index) {
                          final task = tasks[index];
                          return TaskCard(
                            task: task,
                            onToggle: () => _toggleTask(task),
                            onEdit: () => _openTaskForm(task),
                            onDelete: () => _confirmDelete(task),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyTaskState extends StatelessWidget {
  const _EmptyTaskState({required this.message});
  final String message;
  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            color: Color(0xFF1B1E25),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.checklist_rounded, size: 32),
        ),
        const SizedBox(height: 16),
        Text(
          message,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        const Text(
          'Add a task to get started.',
          style: TextStyle(color: Color(0xFFAAAFBD)),
        ),
      ],
    ),
  );
}
