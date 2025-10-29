class Task {
  
  Task({
    this.id,
    required this.title,
    required this.description,
    this.completed = false,
    this.userId = 1,
  });
  final int? id;
  final String title;
  final String description;
  final bool completed;
  final int userId;
  
  Task copyWith({
    int? id,
    String? title,
    String? description,
    bool? completed,
    int? userId,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      completed: completed ?? this.completed,
      userId: userId ?? this.userId,
    );
  }
}
