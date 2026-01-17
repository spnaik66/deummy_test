import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/pomodoro_service.dart';

class PomodoroTimer extends StatelessWidget {
  const PomodoroTimer({super.key});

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
            const SizedBox(height: 16),
            Consumer<PomodoroService>(
              builder: (context, service, child) {
                final minutes = service.remainingSeconds ~/ 60;
                final seconds = service.remainingSeconds % 60;
                final isBreak = service.isBreak;

                return Column(
                  children: [
                    Text(
                      '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}',
                      style: const TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isBreak ? 'Break Time' : 'Work Time',
                      style: TextStyle(
                        fontSize: 16,
                        color: isBreak ? Colors.green : Colors.blue,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ElevatedButton(
                          onPressed: service.isRunning ? service.pauseTimer : service.startTimer,
                          child: Text(service.isRunning ? 'Pause' : 'Start'),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: service.resetTimer,
                          child: const Text('Reset'),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: service.toggleBreak,
                          child: Text(isBreak ? 'Switch to Work' : 'Switch to Break'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _TimeSetting(
                          label: 'Work Time',
                          initialValue: service.workDuration ~/ 60,
                          onChanged: (value) => service.setWorkDuration(value),
                        ),
                        _TimeSetting(
                          label: 'Break Time',
                          initialValue: service.breakDuration ~/ 60,
                          onChanged: (value) => service.setBreakDuration(value),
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