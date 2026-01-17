import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/task_service.dart';
import '../services/pomodoro_service.dart';
import '../services/motivational_service.dart';
import '../widgets/motivational_banner.dart';
import '../widgets/pomodoro_timer.dart';
import '../widgets/task_list.dart';
import '../widgets/sticky_note.dart';
import '../widgets/countdown_timer.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Productivity Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              // TODO: Implement settings
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const CountdownTimer(),
              const SizedBox(height: 24),
              const MotivationalBanner(),
              const SizedBox(height: 24),
              const PomodoroTimer(),
              const SizedBox(height: 24),
              const StickyNoteWidget(),
              const SizedBox(height: 24),
              const Text(
                'Important Tasks',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Consumer<TaskService>(
                builder: (context, taskService, child) {
                  final importantTasks = taskService.importantTasks;
                  return TaskList(tasks: importantTasks);
                },
              ),
              const SizedBox(height: 24),
              const Text(
                'All Tasks',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Consumer<TaskService>(
                builder: (context, taskService, child) {
                  return TaskList(tasks: taskService.tasks);
                },
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showAddTaskDialog(context);
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddTaskDialog(BuildContext context) {
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();
    bool isImportant = false;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New Task'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: 'Title',
                hintText: 'Enter task title',
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description',
                hintText: 'Enter task description',
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Checkbox(
                  value: isImportant,
                  onChanged: (value) {
                    isImportant = value ?? false;
                  },
                ),
                const Text('Important Task'),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (titleController.text.isNotEmpty) {
                final taskService = Provider.of<TaskService>(context, listen: false);
                taskService.addTask(Task(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  title: titleController.text,
                  description: descriptionController.text,
                  isImportant: isImportant,
                  createdAt: DateTime.now(),
                ));
                Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
} 