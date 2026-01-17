class Task {
  String title;
  bool isCompleted;
  bool isImportant;

  Task({required this.title, this.isCompleted = false, this.isImportant = false});

  Map<String, dynamic> toJson() => {
    'title': title,
    'isCompleted': isCompleted,
    'isImportant': isImportant,
  };

  factory Task.fromJson(Map<String, dynamic> json) => Task(
    title: json['title'],
    isCompleted: json['isCompleted'],
    isImportant: json['isImportant'],
  );
}