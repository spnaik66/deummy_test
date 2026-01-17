import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/pomodoro_service.dart';
import '../services/statistics_service.dart';

class PomodoroTimer extends StatefulWidget {
  const PomodoroTimer({super.key});

  @override
  State<PomodoroTimer> createState() => _PomodoroTimerState();
}

class _PomodoroTimerState extends State<PomodoroTimer> {
  int _prevCount = 0;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Pomodoro Timer',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16),
            Consumer<PomodoroService>(
              builder: (ctx, svc, child) {
                var mins = svc.remainingSeconds ~/ 60;
                var secs = svc.remainingSeconds % 60;
                var isBrk = svc.isBreak;
                var prog = svc.progress;
                var cnt = svc.completedCount;
                var auto = svc.autoStart;

                if (cnt > _prevCount) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    try {
                      var stats = Provider.of<StatisticsService>(context, listen: false);
                      stats.recordPomodoro(svc.workDuration);
                    } catch (e) {
                      // ignore
                    }
                  });
                  _prevCount = cnt;
                }

                return Column(
                  children: [
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 200,
                          height: 200,
                          child: CircularProgressIndicator(
                            value: prog,
                            strokeWidth: 12,
                            backgroundColor: Colors.grey[300],
                            valueColor: AlwaysStoppedAnimation<Color>(
                              isBrk ? Colors.green : Colors.blue,
                            ),
                          ),
                        ),
                        Column(
                          children: [
                            Text(
                              '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}',
                              style: TextStyle(
                                fontSize: 48,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              isBrk ? 'Break Time' : 'Work Time',
                              style: TextStyle(
                                fontSize: 16,
                                color: isBrk ? Colors.green : Colors.blue,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Completed: $cnt',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ElevatedButton(
                          onPressed: svc.isRunning ? svc.pauseTimer : svc.startTimer,
                          child: Text(svc.isRunning ? 'Pause' : 'Start'),
                        ),
                        SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: svc.resetTimer,
                          child: Text('Reset'),
                        ),
                        SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: svc.toggleBreak,
                          child: Text(isBrk ? 'Switch to Work' : 'Switch to Break'),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _TimeSetting(
                          label: 'Work Time',
                          initialValue: svc.workDuration ~/ 60,
                          onChanged: (val) => svc.setWorkDuration(val),
                        ),
                        _TimeSetting(
                          label: 'Break Time',
                          initialValue: svc.breakDuration ~/ 60,
                          onChanged: (val) => svc.setBreakDuration(val),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Checkbox(
                          value: auto,
                          onChanged: (val) {
                            svc.setAutoStart(val ?? false);
                          },
                        ),
                        Text('Auto-start next session'),
                        SizedBox(width: 16),
                        ElevatedButton(
                          onPressed: () {
                            svc.resetCounter();
                          },
                          child: Text('Reset Counter'),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Column(
                          children: [
                            Text('Long break after:'),
                            SizedBox(height: 4),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: Icon(Icons.remove),
                                  onPressed: () {
                                    if (svc.longBreakAfter > 1) {
                                      svc.setLongBreakAfter(svc.longBreakAfter - 1);
                                    }
                                  },
                                ),
                                Text('${svc.longBreakAfter} sessions'),
                                IconButton(
                                  icon: Icon(Icons.add),
                                  onPressed: () {
                                    if (svc.longBreakAfter < 20) {
                                      svc.setLongBreakAfter(svc.longBreakAfter + 1);
                                    }
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                        Column(
                          children: [
                            Text('Long break:'),
                            SizedBox(height: 4),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: Icon(Icons.remove),
                                  onPressed: () {
                                    var cur = svc.longBreakDuration ~/ 60;
                                    if (cur > 1) {
                                      svc.setLongBreakDuration(cur - 1);
                                    }
                                  },
                                ),
                                Text('${svc.longBreakDuration ~/ 60} min'),
                                IconButton(
                                  icon: Icon(Icons.add),
                                  onPressed: () {
                                    var cur = svc.longBreakDuration ~/ 60;
                                    if (cur < 120) {
                                      svc.setLongBreakDuration(cur + 1);
                                    }
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _TimeSetting extends StatelessWidget {
  final String label;
  final int initialValue;
  final Function(int) onChanged;

  const _TimeSetting({
    required this.label,
    required this.initialValue,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label),
        const SizedBox(height: 8),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.remove),
              onPressed: () {
                if (initialValue > 1) {
                  onChanged(initialValue - 1);
                }
              },
            ),
            Text(
              '$initialValue min',
              style: const TextStyle(fontSize: 16),
            ),
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () {
                if (initialValue < 60) {
                  onChanged(initialValue + 1);
                }
              },
            ),
          ],
        ),
      ],
    );
  }
} 