import 'package:flutter/material.dart';

enum TaskFilter { all, pending, completed }

class TaskFilterBar extends StatelessWidget {
  const TaskFilterBar({
    super.key,
    required this.selected,
    required this.onSelected,
  });
  final TaskFilter selected;
  final ValueChanged<TaskFilter> onSelected;
  @override
  Widget build(BuildContext context) => SegmentedButton<TaskFilter>(
    segments: const [
      ButtonSegment(value: TaskFilter.all, label: Text('All')),
      ButtonSegment(value: TaskFilter.pending, label: Text('Pending')),
      ButtonSegment(value: TaskFilter.completed, label: Text('Completed')),
    ],
    selected: {selected},
    onSelectionChanged: (selection) => onSelected(selection.first),
    style: ButtonStyle(
      visualDensity: VisualDensity.comfortable,
      side: WidgetStatePropertyAll(
        BorderSide(color: Colors.white.withValues(alpha: .12)),
      ),
      backgroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? Theme.of(context).colorScheme.primary
            : const Color(0xFF1B1E25),
      ),
      foregroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? const Color(0xFF121522)
            : const Color(0xFFCDD1DD),
      ),
    ),
  );
}
