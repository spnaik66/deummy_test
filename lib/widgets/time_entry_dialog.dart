import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Dialog for manually entering time spent on a task
class TimeEntryDialog extends StatefulWidget {
  final String taskTitle;
  final Function(int durationSeconds, String? notes, bool isBillable, double? hourlyRate) onSave;

  const TimeEntryDialog({
    super.key,
    required this.taskTitle,
    required this.onSave,
  });

  @override
  State<TimeEntryDialog> createState() => _TimeEntryDialogState();
}

class _TimeEntryDialogState extends State<TimeEntryDialog> {
  final _hoursController = TextEditingController(text: '0');
  final _minutesController = TextEditingController(text: '0');
  final _notesController = TextEditingController();
  bool _isBillable = false;
  final _hourlyRateController = TextEditingController();

  @override
  void dispose() {
    _hoursController.dispose();
    _minutesController.dispose();
    _notesController.dispose();
    _hourlyRateController.dispose();
    super.dispose();
  }

  int _parseTimeInput() {
    final hours = int.tryParse(_hoursController.text) ?? 0;
    final minutes = int.tryParse(_minutesController.text) ?? 0;
    return (hours * 3600) + (minutes * 60);
  }

  void _saveTimeEntry() {
    final durationSeconds = _parseTimeInput();
    if (durationSeconds <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid time duration')),
      );
      return;
    }

    final notes = _notesController.text.trim().isEmpty 
        ? null 
        : _notesController.text.trim();
    
    final hourlyRate = _isBillable && _hourlyRateController.text.isNotEmpty
        ? double.tryParse(_hourlyRateController.text)
        : null;

    widget.onSave(durationSeconds, notes, _isBillable, hourlyRate);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Log Time: ${widget.taskTitle}'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _hoursController,
                    decoration: const InputDecoration(
                      labelText: 'Hours',
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextField(
                    controller: _minutesController,
                    decoration: const InputDecoration(
                      labelText: 'Minutes',
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                hintText: 'What did you work on?',
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            CheckboxListTile(
              title: const Text('Billable hours'),
              value: _isBillable,
              onChanged: (value) {
                setState(() {
                  _isBillable = value ?? false;
                });
              },
            ),
            if (_isBillable) ...[
              const SizedBox(height: 8),
              TextField(
                controller: _hourlyRateController,
                decoration: const InputDecoration(
                  labelText: 'Hourly Rate',
                  prefixText: '\$',
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _saveTimeEntry,
          child: const Text('Save'),
        ),
      ],
    );
  }
}