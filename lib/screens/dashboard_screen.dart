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
import 'statistics_screen.dart';
import 'settings_screen.dart';
import '../services/statistics_service.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Productivity Dashboard'),
        actions: [
          IconButton(
            icon: Icon(Icons.bar_chart),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (ctx) => StatisticsScreen()),
              );
            },
          ),
          IconButton(
            icon: Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (ctx) => SettingsScreen()),
              );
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
              Consumer<TaskService>(
              builder: (context, taskService, child) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      decoration: InputDecoration(
                        hintText: 'Search tasks...',
                        prefixIcon: Icon(Icons.search),
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (value) {
                        taskService.setSearchQuery(value);
                      },
                    ),
                    SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButton<String>(
                            value: taskService.filterCategory,
                            isExpanded: true,
                            items: ['all', ...taskService.categories].map((cat) {
                              return DropdownMenuItem(
                                value: cat,
                                child: Text(cat == 'all' ? 'All Categories' : cat),
                              );
                            }).toList(),
                            onChanged: (value) {
                              if (value != null) {
                                taskService.setFilterCategory(value);
                              }
                            },
                          ),
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: DropdownButton<int>(
                            value: taskService.filterPriority == -1 ? null : taskService.filterPriority,
                            isExpanded: true,
                            hint: Text('Priority'),
                            items: [
                              DropdownMenuItem(value: 0, child: Text('Low')),
                              DropdownMenuItem(value: 1, child: Text('Medium')),
                              DropdownMenuItem(value: 2, child: Text('High')),
                              DropdownMenuItem(value: 3, child: Text('Urgent')),
                            ],
                            onChanged: (value) {
                              taskService.setFilterPriority(value ?? -1);
                            },
                          ),
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: DropdownButton<String>(
                            value: taskService.sortBy,
                            isExpanded: true,
                            items: [
                              DropdownMenuItem(value: 'date', child: Text('Date')),
                              DropdownMenuItem(value: 'priority', child: Text('Priority')),
                              DropdownMenuItem(value: 'name', child: Text('Name')),
                            ],
                            onChanged: (value) {
                              if (value != null) {
                                taskService.setSortBy(value);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
            SizedBox(height: 24),
            Text(
              'Important Tasks',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Consumer<TaskService>(
              builder: (context, taskService, child) {
                var importantTasks = taskService.importantTasks;
                return TaskList(tasks: importantTasks);
              },
            ),
            SizedBox(height: 24),
            Text(
              'All Tasks',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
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
    var titleController = TextEditingController();
    var descController = TextEditingController();
    var categoryController = TextEditingController();
    var isImportant = false;
    var priority = 0;
    DateTime? selectedDate;
    var taskService = Provider.of<TaskService>(context, listen: false);

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text('Add New Task'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: InputDecoration(
                    labelText: 'Title',
                    hintText: 'Enter task title',
                  ),
                ),
                SizedBox(height: 8),
                TextField(
                  controller: descController,
                  decoration: InputDecoration(
                    labelText: 'Description',
                    hintText: 'Enter task description',
                  ),
                  maxLines: 3,
                ),
                SizedBox(height: 8),
                TextField(
                  controller: categoryController,
                  decoration: InputDecoration(
                    labelText: 'Category',
                    hintText: 'Work, Personal, etc',
                  ),
                ),
                SizedBox(height: 8),
                Row(
                  children: [
                    Checkbox(
                      value: isImportant,
                      onChanged: (val) {
                        setState(() {
                          isImportant = val ?? false;
                        });
                      },
                    ),
                    Text('Important Task'),
                  ],
                ),
                SizedBox(height: 8),
                Row(
                  children: [
                    Text('Priority: '),
                    Radio(value: 0, groupValue: priority, onChanged: (val) {
                      setState(() {
                        priority = val ?? 0;
                      });
                    }),
                    Text('Low'),
                    Radio(value: 1, groupValue: priority, onChanged: (val) {
                      setState(() {
                        priority = val ?? 1;
                      });
                    }),
                    Text('Med'),
                    Radio(value: 2, groupValue: priority, onChanged: (val) {
                      setState(() {
                        priority = val ?? 2;
                      });
                    }),
                    Text('High'),
                    Radio(value: 3, groupValue: priority, onChanged: (val) {
                      setState(() {
                        priority = val ?? 3;
                      });
                    }),
                    Text('Urg'),
                  ],
                ),
                SizedBox(height: 8),
                Row(
                  children: [
                    Text(selectedDate == null ? 'No due date' : 'Due: ${selectedDate!.toString().substring(0, 10)}'),
                    TextButton(
                      onPressed: () async {
                        var date = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(Duration(days: 365)),
                        );
                        setState(() {
                          selectedDate = date;
                        });
                      },
                      child: Text('Pick Date'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                if (titleController.text.isNotEmpty) {
                  var cat = categoryController.text.isEmpty ? 'none' : categoryController.text;
                  taskService.addTask(Task(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    title: titleController.text,
                    description: descController.text,
                    isImportant: isImportant,
                    createdAt: DateTime.now(),
                    dueDate: selectedDate,
                    category: cat,
                    priority: priority,
                    subtasks: [],
                    subtaskCompleted: [],
                  ));
                  Navigator.pop(context);
                }
              },
              child: Text('Add'),
            ),
          ],
        ),
      ),
    );
  }
} 