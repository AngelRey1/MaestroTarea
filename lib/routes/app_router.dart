
import 'package:flutter/material.dart';
import 'package:smart_task_manager/tasks/tasks_page.dart';

class AppRouter {
  static const String home = '/';
  static const String tasks = '/tasks';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case home:
        return MaterialPageRoute(builder: (_) => const TasksPage());
      case tasks:
        return MaterialPageRoute(builder: (_) => const TasksPage());
      default:
        return MaterialPageRoute(builder: (_) => const TasksPage());
    }
  }
}
