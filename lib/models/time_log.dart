/// Represents a single time entry logged for a task
class TimeLog {
  final String id;
  final String taskId;
  final DateTime startTime;
  final DateTime? endTime;
  final int durationSeconds;
  final String? notes;
  final bool isBillable;
  final double? hourlyRate;

  const TimeLog({
    required this.id,
    required this.taskId,
    required this.startTime,
    this.endTime,
    required this.durationSeconds,
    this.notes,
    this.isBillable = false,
    this.hourlyRate,
  });

  /// Calculate billable amount for this time log
  double get billableAmount {
    if (!isBillable || hourlyRate == null) return 0.0;
    final hours = durationSeconds / 3600.0;
    return hours * hourlyRate!;
  }

  /// Create a copy of this TimeLog with updated fields
  TimeLog copyWith({
    String? id,
    String? taskId,
    DateTime? startTime,
    DateTime? endTime,
    int? durationSeconds,
    String? notes,
    bool? isBillable,
    double? hourlyRate,
  }) {
    return TimeLog(
      id: id ?? this.id,
      taskId: taskId ?? this.taskId,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      notes: notes ?? this.notes,
      isBillable: isBillable ?? this.isBillable,
      hourlyRate: hourlyRate ?? this.hourlyRate,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'taskId': taskId,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
      'durationSeconds': durationSeconds,
      'notes': notes,
      'isBillable': isBillable,
      'hourlyRate': hourlyRate,
    };
  }

  factory TimeLog.fromJson(Map<String, dynamic> json) {
    return TimeLog(
      id: json['id'] as String,
      taskId: json['taskId'] as String,
      startTime: DateTime.parse(json['startTime'] as String),
      endTime: json['endTime'] != null 
          ? DateTime.parse(json['endTime'] as String)
          : null,
      durationSeconds: json['durationSeconds'] as int,
      notes: json['notes'] as String?,
      isBillable: json['isBillable'] as bool? ?? false,
      hourlyRate: json['hourlyRate'] != null 
          ? (json['hourlyRate'] as num).toDouble()
          : null,
    );
  }
}