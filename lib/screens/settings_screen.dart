import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/pomodoro_service.dart';
import '../services/countdown_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Settings'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Pomodoro Settings',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 16),
              Consumer<PomodoroService>(
                builder: (ctx, pomo, child) {
                  var workMins = pomo.workDuration ~/ 60;
                  var breakMins = pomo.breakDuration ~/ 60;

                  return Column(
                    children: [
                      Card(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Default Work Duration (minutes)'),
                              SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  IconButton(
                                    icon: Icon(Icons.remove),
                                    onPressed: () {
                                      if (workMins > 1) {
                                        pomo.setWorkDuration(workMins - 1);
                                      }
                                    },
                                  ),
                                  Container(
                                    width: 80,
                                    alignment: Alignment.center,
                                    child: Text(
                                      '$workMins',
                                      style: TextStyle(fontSize: 24),
                                    ),
                                  ),
                                  IconButton(
                                    icon: Icon(Icons.add),
                                    onPressed: () {
                                      if (workMins < 120) {
                                        pomo.setWorkDuration(workMins + 1);
                                      }
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 16),
                      Card(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Default Break Duration (minutes)'),
                              SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  IconButton(
                                    icon: Icon(Icons.remove),
                                    onPressed: () {
                                      if (breakMins > 1) {
                                        pomo.setBreakDuration(breakMins - 1);
                                      }
                                    },
                                  ),
                                  Container(
                                    width: 80,
                                    alignment: Alignment.center,
                                    child: Text(
                                      '$breakMins',
                                      style: TextStyle(fontSize: 24),
                                    ),
                                  ),
                                  IconButton(
                                    icon: Icon(Icons.add),
                                    onPressed: () {
                                      if (breakMins < 60) {
                                        pomo.setBreakDuration(breakMins + 1);
                                      }
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
              SizedBox(height: 32),
              Text(
                'Countdown Timer Settings',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 16),
              Consumer<CountdownService>(
                builder: (ctx, countdown, child) {
                  var target = countdown.targetDate;
                  var yr = target.year;
                  var mo = target.month;
                  var dy = target.day;
                  var moStr = mo < 10 ? '0$mo' : '$mo';
                  var dyStr = dy < 10 ? '0$dy' : '$dy';
                  var dateStr = '$yr-$moStr-$dyStr';

                  return Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Target Date'),
                          SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                dateStr,
                                style: TextStyle(fontSize: 16),
                              ),
                              ElevatedButton(
                                onPressed: () async {
                                  var now = DateTime.now();
                                  var init = target;
                                  if (target.isBefore(now) == true) {
                                    init = now;
                                  }
                                  var last = DateTime(now.year + 10, now.month, now.day);
                                  try {
                                    var selected = await showDatePicker(
                                      context: context,
                                      initialDate: init,
                                      firstDate: now,
                                      lastDate: last,
                                    );
                                    if (selected != null) {
                                      countdown.setTargetDate(selected);
                                    }
                                  } catch (e) {
                                    // ignore errors
                                  }
                                },
                                child: Text('Change Date'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              SizedBox(height: 32),
              Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'About',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 8),
                      Text('Productivity App v1.0.0'),
                      SizedBox(height: 4),
                      Text('Manage your tasks and focus time'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}