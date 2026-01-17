import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/task_service.dart';
import '../services/statistics_service.dart';
import 'time_entry_dialog.dart';

class TaskList extends StatelessWidget {
  final List<Task> tasks;

  const TaskList({super.key, required this.tasks});

  @override
  Widget build(BuildContext context) {
    if (tasks.isEmpty) {
      return const Center(
        child: Text('No tasks yet. Add some tasks to get started!'),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        final task = tasks[index];
        return Dismissible(
          key: Key(task.id),
          direction: DismissDirection.endToStart,
          background: Container(
            color: Colors.red,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 16),
            child: const Icon(
              Icons.delete,
              color: Colors.white,
            ),
          ),
          confirmDismiss: (direction) async {
            return await showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Delete Task'),
                content: const Text('Are you sure you want to delete this task?'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Cancel'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text('Delete'),
                  ),
                ],
              ),
            );
          },
          onDismissed: (direction) {
            final taskService = Provider.of<TaskService>(context, listen: false);
            final deletedTask = task;
            taskService.deleteTask(task.id);
            
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('Task deleted'),
                duration: const Duration(seconds: 3),
                action: SnackBarAction(
                  label: 'Undo',
                  onPressed: () {
                    taskService.addTask(deletedTask);
                  },
                ),
              ),
            );
          },
          child: Card(
            margin: const EdgeInsets.symmetric(vertical: 4),
            child: ListTile(
              leading: Checkbox(
                value: task.isCompleted,
                onChanged: (value) {
                  var wasCompleted = task.isCompleted;
                  Provider.of<TaskService>(context, listen: false)
                      .toggleTaskCompletion(task.id);
                  if (wasCompleted == false && value == true) {
                    try {
                      Provider.of<StatisticsService>(context, listen: false).recordTask();
                    } catch (e) {
                      // ignore
                    }
                  }
                },
              ),
              title: Row(
                children: [
                  Expanded(
                    child: Text(
                      task.title,
                      style: TextStyle(
                        decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                      ),
                    ),
                  ),
                  if (task.dueDate != null)
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      margin: EdgeInsets.only(left: 4),
                      decoration: BoxDecoration(
                        color: task.dueDate!.isBefore(DateTime.now()) ? Colors.red : Colors.green,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        '${task.dueDate!.day}/${task.dueDate!.month}',
                        style: TextStyle(color: Colors.white, fontSize: 10),
                      ),
                    ),
                ],
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (task.description.isNotEmpty)
                    Text(
                      task.description,
                      style: TextStyle(
                        decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                      ),
                    ),
                  if (task.category != 'none' && task.category.isNotEmpty)
                    Padding(
                      padding: EdgeInsets.only(top: 4),
                      child: Row(
                        children: [
                          Icon(Icons.label, size: 12, color: Colors.grey),
                          SizedBox(width: 4),
                          Text(
                            task.category,
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  if (task.priority > 0)
                    Padding(
                      padding: EdgeInsets.only(top: 2),
                      child: Row(
                        children: [
                          Icon(
                            Icons.flag,
                            size: 12,
                            color: task.priority == 3 ? Colors.red : 
                                   task.priority == 2 ? Colors.orange :
                                   task.priority == 1 ? Colors.yellow[700] : Colors.grey,
                          ),
                          SizedBox(width: 4),
                          Text(
                            task.priority == 3 ? 'Urgent' :
                            task.priority == 2 ? 'High' :
                            task.priority == 1 ? 'Medium' : 'Low',
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  if (task.subtasks.isNotEmpty)
                    Padding(
                      padding: EdgeInsets.only(top: 4),
                      child: Builder(
                        builder: (ctx) {
                          var completed = 0;
                          for (var i = 0; i < task.subtasks.length; i++) {
                            if (i < task.subtaskCompleted.length && task.subtaskCompleted[i]) {
                              completed++;
                            }
                          }
                          return Text(
                            '$completed/${task.subtasks.length} subtasks',
                            style: TextStyle(fontSize: 11, color: Colors.blue),
                          );
                        },
                      ),
                    ),
                  if (task.totalTimeSpent > 0)
                    Padding(
                      padding: EdgeInsets.only(top: 4),
                      child: Row(
                        children: [
                          Icon(Icons.access_time, size: 12, color: Colors.grey),
                          SizedBox(width: 4),
                          Text(
                            task.formattedTimeSpent,
                            style: TextStyle(fontSize: 11, color: Colors.grey),
                          ),
                          if (task.isBillable && task.totalBillableAmount > 0) ...[
                            SizedBox(width: 8),
                            Text(
                              '• \$${task.totalBillableAmount.toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.green[700],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                ],
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: Icon(Icons.timer_outlined, size: 20),
                    tooltip: 'Log time',
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (ctx) => TimeEntryDialog(
                          taskTitle: task.title,
                          onSave: (durationSeconds, notes, isBillable, hourlyRate) {
                            final taskService = Provider.of<TaskService>(context, listen: false);
                            taskService.addTimeLog(
                              task.id,
                              durationSeconds,
                              notes: notes,
                              isBillable: isBillable,
                              hourlyRate: hourlyRate,
                            );
                          },
                        ),
                      );
                    },
                  ),
                  if (task.isImportant)
                    Icon(
                      Icons.star,
                      color: Colors.amber,
                    ),
                  IconButton(
                    icon: Icon(Icons.delete),
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Delete Task'),
                          content: const Text('Are you sure you want to delete this task?'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Cancel'),
                            ),
                            TextButton(
                              onPressed: () {
                                final taskService = Provider.of<TaskService>(context, listen: false);
                                final deletedTask = task;
                                taskService.deleteTask(task.id);
                                Navigator.pop(context);
                                
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: const Text('Task deleted'),
                                    duration: const Duration(seconds: 3),
                                    action: SnackBarAction(
                                      label: 'Undo',
                                      onPressed: () {
                                        taskService.addTask(deletedTask);
                                      },
                                    ),
                                  ),
                                );
                              },
                              child: const Text('Delete'),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
              onTap: () {
                _showTaskDetails(context, task);
              },
            ),
          ),
        );
      },
    );
  }

  void _showTaskDetails(BuildContext context, Task task) {
    final titleCtrl = TextEditingController(text: task.title);
    final descCtrl = TextEditingController(text: task.description);
    final catCtrl = TextEditingController(text: task.category == 'none' ? '' : task.category);
    final hourlyRateCtrl = TextEditingController(
      text: task.hourlyRate?.toString() ?? '',
    );
    var isImp = task.isImportant;
    var pri = task.priority;
    var due = task.dueDate;
    var isBillable = task.isBillable;
    final taskService = Provider.of<TaskService>(context, listen: false);
    final subtaskController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text('Task Details'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: titleCtrl,
                  decoration: InputDecoration(
                    labelText: 'Title',
                    hintText: 'Enter task title',
                  ),
                ),
                SizedBox(height: 8),
                TextField(
                  controller: descCtrl,
                  decoration: InputDecoration(
                    labelText: 'Description',
                    hintText: 'Enter task description',
                  ),
                  maxLines: 3,
                ),
                SizedBox(height: 8),
                TextField(
                  controller: catCtrl,
                  decoration: InputDecoration(
                    labelText: 'Category',
                    hintText: 'Work, Personal, etc',
                  ),
                ),
                SizedBox(height: 8),
                Row(
                  children: [
                    Checkbox(
                      value: isImp,
                      onChanged: (val) {
                        setState(() {
                          isImp = val ?? false;
                        });
                      },
                    ),
                    Text('Important Task'),
                  ],
                ),
                SizedBox(height: 8),
                Text('Priority:'),
                Row(
                  children: [
                    Radio(value: 0, groupValue: pri, onChanged: (val) {
                      setState(() {
                        pri = val ?? 0;
                      });
                    }),
                    Text('Low'),
                    Radio(value: 1, groupValue: pri, onChanged: (val) {
                      setState(() {
                        pri = val ?? 1;
                      });
                    }),
                    Text('Med'),
                    Radio(value: 2, groupValue: pri, onChanged: (val) {
                      setState(() {
                        pri = val ?? 2;
                      });
                    }),
                    Text('High'),
                    Radio(value: 3, groupValue: pri, onChanged: (val) {
                      setState(() {
                        pri = val ?? 3;
                      });
                    }),
                    Text('Urg'),
                  ],
                ),
                SizedBox(height: 8),
                Row(
                  children: [
                    Text(due == null ? 'No due date' : 'Due: ${due.toString().substring(0, 10)}'),
                    TextButton(
                      onPressed: () async {
                        var date = await showDatePicker(
                          context: ctx,
                          initialDate: due ?? DateTime.now(),
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(Duration(days: 365)),
                        );
                        setState(() {
                          due = date;
                        });
                      },
                      child: Text('Pick Date'),
                    ),
                    if (due != null)
                      TextButton(
                        onPressed: () {
                          setState(() {
                            due = null;
                          });
                        },
                        child: Text('Clear'),
                      ),
                  ],
                ),
                SizedBox(height: 16),
                Text('Subtasks:', style: TextStyle(fontWeight: FontWeight.bold)),
                Consumer<TaskService>(
                  builder: (ctx2, ts, _) {
                    var currentTask = ts.tasks.firstWhere((t) => t.id == task.id, orElse: () => task);
                    if (currentTask.subtasks.isEmpty) {
                      return Text('No subtasks', style: TextStyle(color: Colors.grey, fontSize: 12));
                    }
                    return Column(
                      children: currentTask.subtasks.asMap().entries.map((entry) {
                        var idx = entry.key;
                        var st = entry.value;
                        var isDone = idx < currentTask.subtaskCompleted.length && currentTask.subtaskCompleted[idx];
                        return Row(
                          children: [
                            Checkbox(
                              value: isDone,
                              onChanged: (val) {
                                taskService.toggleSubtask(task.id, idx);
                                setState(() {});
                              },
                            ),
                            Expanded(
                              child: Text(
                                st,
                                style: TextStyle(
                                  decoration: isDone ? TextDecoration.lineThrough : null,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: Icon(Icons.delete, size: 18),
                              onPressed: () {
                                taskService.deleteSubtask(task.id, idx);
                                setState(() {});
                              },
                            ),
                          ],
                        );
                      }).toList(),
                    );
                  },
                ),
                SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: subtaskController,
                        decoration: InputDecoration(
                          hintText: 'Add subtask',
                          isDense: true,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.add),
                      onPressed: () {
                        if (subtaskController.text.isNotEmpty) {
                          taskService.addSubtask(task.id, subtaskController.text);
                          subtaskController.clear();
                          setState(() {});
                        }
                      },
                    ),
                  ],
                ),
                SizedBox(height: 16),
                Divider(),
                Text('Time Tracking', style: TextStyle(fontWeight: FontWeight.bold)),
                SizedBox(height: 8),
                Consumer<TaskService>(
                  builder: (ctx2, ts, _) {
                    final currentTask = ts.tasks.firstWhere(
                      (t) => t.id == task.id,
                      orElse: () => task,
                    );
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Time Spent: ${currentTask.formattedTimeSpent}'),
                            ElevatedButton.icon(
                              icon: Icon(Icons.add, size: 16),
                              label: Text('Log Time'),
                              onPressed: () {
                                showDialog(
                                  context: ctx,
                                  builder: (dialogCtx) => TimeEntryDialog(
                                    taskTitle: currentTask.title,
                                    onSave: (durationSeconds, notes, billable, rate) {
                                      taskService.addTimeLog(
                                        task.id,
                                        durationSeconds,
                                        notes: notes,
                                        isBillable: billable || isBillable,
                                        hourlyRate: rate ?? currentTask.hourlyRate,
                                      );
                                      setState(() {});
                                    },
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                        SizedBox(height: 8),
                        CheckboxListTile(
                          title: Text('Billable hours'),
                          value: isBillable,
                          onChanged: (value) {
                            setState(() {
                              isBillable = value ?? false;
                            });
                          },
                          contentPadding: EdgeInsets.zero,
                        ),
                        if (isBillable) ...[
                          TextField(
                            controller: hourlyRateCtrl,
                            decoration: InputDecoration(
                              labelText: 'Hourly Rate',
                              prefixText: '\$',
                              keyboardType: TextInputType.numberWithOptions(decimal: true),
                            ),
                          ),
                        ],
                        if (currentTask.isBillable && currentTask.totalBillableAmount > 0) ...[
                          SizedBox(height: 8),
                          Container(
                            padding: EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.green[50],
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'Total Billable: \$${currentTask.totalBillableAmount.toStringAsFixed(2)}',
                              style: TextStyle(
                                color: Colors.green[900],
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                        if (currentTask.timeLogs.isNotEmpty) ...[
                          SizedBox(height: 16),
                          Text('Time Logs:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                          ...currentTask.timeLogs.map((log) {
                            final hours = log.durationSeconds ~/ 3600;
                            final minutes = (log.durationSeconds % 3600) ~/ 60;
                            return ListTile(
                              dense: true,
                              title: Text(
                                '${hours}h ${minutes}m',
                                style: TextStyle(fontSize: 12),
                              ),
                              subtitle: log.notes != null
                                  ? Text(log.notes!, style: TextStyle(fontSize: 11))
                                  : null,
                              trailing: log.isBillable && log.billableAmount > 0
                                  ? Text(
                                      '\$${log.billableAmount.toStringAsFixed(2)}',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Colors.green[700],
                                        fontWeight: FontWeight.w500,
                                      ),
                                    )
                                  : null,
                              contentPadding: EdgeInsets.zero,
                            );
                          }).toList(),
                        ],
                      ],
                    );
                  },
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
                if (titleCtrl.text.isNotEmpty) {
                  final cat = catCtrl.text.isEmpty ? 'none' : catCtrl.text;
                  final hourlyRate = hourlyRateCtrl.text.isNotEmpty
                      ? double.tryParse(hourlyRateCtrl.text)
                      : null;
                  
                  if (isBillable && hourlyRate != null) {
                    taskService.setTaskBillable(task.id, isBillable, hourlyRate);
                  }
                  
                  final updatedTask = task.copyWith(
                    title: titleCtrl.text,
                    description: descCtrl.text,
                    isImportant: isImp,
                    dueDate: due,
                    category: cat,
                    priority: pri,
                  );
                  taskService.updateTask(updatedTask);
                  Navigator.pop(context);
                }
              },
              child: Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
} 