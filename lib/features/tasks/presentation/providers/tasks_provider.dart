import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_task_manager/core/network/dio_client.dart';
import 'package:smart_task_manager/core/network/network_exceptions.dart';
import 'package:smart_task_manager/features/tasks/data/datasources/tasks_local_datasource.dart';
import 'package:smart_task_manager/features/tasks/data/datasources/tasks_remote_datasource.dart';
import 'package:smart_task_manager/features/tasks/data/repositories/tasks_repository_impl.dart';
import 'package:smart_task_manager/features/tasks/domain/entities/task.dart';
import 'package:smart_task_manager/features/tasks/domain/usecases/create_task.dart';
import 'package:smart_task_manager/features/tasks/domain/usecases/delete_task.dart';
import 'package:smart_task_manager/features/tasks/domain/usecases/get_task_details.dart';
import 'package:smart_task_manager/features/tasks/domain/usecases/update_task.dart';

// Global variable to store local data source instance
TasksLocalDataSource? _localDataSourceInstance;

// Provider for DioClient
final dioClientProvider = Provider<DioClient>((ref) {
  return DioClient();
});

// Provider for TasksRemoteDataSource
final tasksRemoteDataSourceProvider = Provider<TasksRemoteDataSource>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  return TasksRemoteDataSource(dioClient);
});

// Provider for TasksLocalDataSource - initialized lazily
final tasksLocalDataSourceProvider = Provider<TasksLocalDataSource>((ref) {
  if (_localDataSourceInstance == null) {
    throw StateError('TasksLocalDataSource not initialized. Call initializeLocalDataSource first.');
  }
  return _localDataSourceInstance!;
});

// Function to initialize local data source
Future<void> initializeLocalDataSource() async {
  _localDataSourceInstance = await TasksLocalDataSource.create();
}

// Provider for TasksRepository
final tasksRepositoryProvider = Provider<TasksRepositoryImpl>((ref) {
  final remoteDataSource = ref.watch(tasksRemoteDataSourceProvider);
  final localDataSource = ref.watch(tasksLocalDataSourceProvider);
  return TasksRepositoryImpl(remoteDataSource, localDataSource);
});

// Provider for CreateTask use case
final createTaskUseCaseProvider = Provider<CreateTask>((ref) {
  final repository = ref.watch(tasksRepositoryProvider);
  return CreateTask(repository);
});

// Provider for GetTaskDetails use case
final getTaskDetailsUseCaseProvider = Provider<GetTaskDetails>((ref) {
  final repository = ref.watch(tasksRepositoryProvider);
  return GetTaskDetails(repository);
});

// Provider for UpdateTask use case
final updateTaskUseCaseProvider = Provider<UpdateTask>((ref) {
  final repository = ref.watch(tasksRepositoryProvider);
  return UpdateTask(repository);
});

// Provider for DeleteTask use case
final deleteTaskUseCaseProvider = Provider<DeleteTask>((ref) {
  final repository = ref.watch(tasksRepositoryProvider);
  return DeleteTask(repository);
});

// State for tasks list
class TasksState {

  TasksState({
    this.tasks = const [],
    this.filteredTasks = const [],
    this.isLoading = false,
    this.isLoadingMore = false,
    this.error,
    this.currentPage = 1,
    this.hasMoreData = true,
    this.searchQuery = '',
  });
  final List<Task> tasks;
  final List<Task> filteredTasks;
  final bool isLoading;
  final bool isLoadingMore;
  final String? error;
  final int currentPage;
  final bool hasMoreData;
  final String searchQuery;

  TasksState copyWith({
    List<Task>? tasks,
    List<Task>? filteredTasks,
    bool? isLoading,
    bool? isLoadingMore,
    String? error,
    int? currentPage,
    bool? hasMoreData,
    String? searchQuery,
  }) {
    return TasksState(
      tasks: tasks ?? this.tasks,
      filteredTasks: filteredTasks ?? this.filteredTasks,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      error: error,
      currentPage: currentPage ?? this.currentPage,
      hasMoreData: hasMoreData ?? this.hasMoreData,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
  
  // Get display tasks (filtered if search is active, otherwise all tasks)
  List<Task> get displayTasks => searchQuery.isEmpty ? tasks : filteredTasks;
}

// Tasks Notifier
class TasksNotifier extends StateNotifier<TasksState> {
  TasksNotifier(
    this._createTask,
    this._getTaskDetails,
    this._updateTask,
    this._deleteTask,
    this._repository,
  ) : super(TasksState());

  final CreateTask _createTask;
  final GetTaskDetails _getTaskDetails;
  final UpdateTask _updateTask;
  final DeleteTask _deleteTask;
  final TasksRepositoryImpl _repository;

  Future<void> createTask(String title, String description, bool completed) async {
    state = state.copyWith(isLoading: true);
    try {
      final task = await _createTask(title, description);
      
      // Add to the beginning of the list for better visibility
      state = state.copyWith(
        tasks: [task, ...state.tasks],
        isLoading: false,
      );
      
      // Update search results if active
      if (state.searchQuery.isNotEmpty) {
        _filterTasks(state.searchQuery);
      }
    } on NetworkException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
      rethrow;
    }
  }

  Future<Task> getTaskDetails(int taskId) async {
    state = state.copyWith(isLoading: true);
    try {
      final task = await _getTaskDetails(taskId);
      state = state.copyWith(isLoading: false);
      return task;
    } on NetworkException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
      rethrow;
    }
  }

  Future<void> loadAllTasks() async {
    state = state.copyWith(isLoading: true);
    try {
      final tasks = await _repository.getAllTasks();
      state = state.copyWith(tasks: tasks, isLoading: false);
    } on NetworkException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
    }
  }
  
  // Load tasks from local cache only (no server fetch)
  Future<void> loadFromCache() async {
    state = state.copyWith(isLoading: true);
    try {
      final cachedTasks = await _repository.getCachedTasks();
      state = state.copyWith(
        tasks: cachedTasks,
        isLoading: false,
        currentPage: 1,
        hasMoreData: false, // No pagination for cached tasks
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        tasks: [], // Start with empty list if no cache
      );
    }
  }
  
  // Load tasks with pagination
  Future<void> loadTasksPaginated({bool refresh = false}) async {
    if (refresh) {
      state = state.copyWith(
        isLoading: true,
        currentPage: 1,
        hasMoreData: true,
      );
    } else {
      if (!state.hasMoreData || state.isLoadingMore) return;
      state = state.copyWith(isLoadingMore: true);
    }

    try {
      final newTasks = await _repository.getTasksPaginated(
        refresh ? 1 : state.currentPage,
        10, // Limit per page (as specified in Extension Challenge 5)
      );

      if (refresh) {
        state = state.copyWith(
          tasks: newTasks,
          isLoading: false,
          currentPage: 2,
          hasMoreData: newTasks.length >= 10,
        );
      } else {
        state = state.copyWith(
          tasks: [...state.tasks, ...newTasks],
          isLoadingMore: false,
          currentPage: state.currentPage + 1,
          hasMoreData: newTasks.length >= 10,
        );
      }
    } on NetworkException catch (e) {
      state = state.copyWith(
        isLoading: false,
        isLoadingMore: false,
        error: e.message,
      );
    }
  }
  
  Future<void> updateTask(int taskId, String title, String description, bool completed) async {
    // Optimistic update: update UI immediately
    final originalTasks = [...state.tasks];
    final updatedTasksOptimistic = state.tasks.map((task) {
      if (task.id == taskId) {
        return task.copyWith(
          title: title,
          description: description,
          completed: completed,
        );
      }
      return task;
    }).toList();
    
    state = state.copyWith(
      tasks: updatedTasksOptimistic,
      isLoading: true,
    );
    
    try {
      final updatedTask = await _updateTask(taskId, title, description, completed);
      final updatedTasks = state.tasks.map((task) {
        if (task.id == taskId) return updatedTask;
        return task;
      }).toList();
      state = state.copyWith(tasks: updatedTasks, isLoading: false);
      
      // Update search results if active
      if (state.searchQuery.isNotEmpty) {
        _filterTasks(state.searchQuery);
      }
    } on NetworkException catch (e) {
      // Revert to original state on error
      state = state.copyWith(
        tasks: originalTasks,
        isLoading: false,
        error: e.message,
      );
      rethrow;
    }
  }
  
  Future<void> deleteTask(int taskId) async {
    // Optimistic update: remove from UI immediately
    final originalTasks = [...state.tasks];
    final updatedTasksOptimistic = state.tasks.where((task) => task.id != taskId).toList();
    
    state = state.copyWith(
      tasks: updatedTasksOptimistic,
      isLoading: true,
    );
    
    try {
      await _deleteTask(taskId);
      state = state.copyWith(isLoading: false);
      
      // Reapply search filter if active
      if (state.searchQuery.isNotEmpty) {
        _filterTasks(state.searchQuery);
      }
    } on NetworkException catch (e) {
      // Revert to original state on error
      state = state.copyWith(
        tasks: originalTasks,
        isLoading: false,
        error: e.message,
      );
      rethrow;
    }
  }
  
  // Search tasks locally by title
  void searchTasks(String query) {
    state = state.copyWith(searchQuery: query);
    _filterTasks(query);
  }
  
  void _filterTasks(String query) {
    if (query.isEmpty) {
      state = state.copyWith(filteredTasks: []);
      return;
    }
    
    final filtered = state.tasks.where((task) {
      return task.title.toLowerCase().contains(query.toLowerCase());
    }).toList();
    
    state = state.copyWith(filteredTasks: filtered);
  }
  
  // Clear search
  void clearSearch() {
    state = state.copyWith(searchQuery: '', filteredTasks: []);
  }
}

// Provider for TasksNotifier
final tasksProvider = StateNotifierProvider<TasksNotifier, TasksState>((ref) {
  final createTask = ref.watch(createTaskUseCaseProvider);
  final getTaskDetails = ref.watch(getTaskDetailsUseCaseProvider);
  final updateTask = ref.watch(updateTaskUseCaseProvider);
  final deleteTask = ref.watch(deleteTaskUseCaseProvider);
  final repository = ref.watch(tasksRepositoryProvider);
  return TasksNotifier(createTask, getTaskDetails, updateTask, deleteTask, repository);
});
