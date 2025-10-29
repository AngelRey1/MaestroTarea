import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_task_manager/features/tasks/presentation/pages/create_task_page.dart';
import 'package:smart_task_manager/features/tasks/presentation/pages/task_details_page.dart';
import 'package:smart_task_manager/features/tasks/presentation/providers/tasks_provider.dart';
import 'package:smart_task_manager/features/tasks/presentation/widgets/task_card.dart';

class TasksPage extends ConsumerStatefulWidget {
  const TasksPage({super.key});

  @override
  ConsumerState<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends ConsumerState<TasksPage> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    // Load tasks with pagination when page is first opened
    Future.microtask(
      () => ref.read(tasksProvider.notifier).loadTasksPaginated(refresh: true),
    );
    
    // Add scroll listener for infinite scroll
    _scrollController.addListener(_onScroll);
  }
  
  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }
  
  void _onScroll() {
    if (_scrollController.position.pixels >= 
        _scrollController.position.maxScrollExtent - 200) {
      // Load more when user is near the bottom
      ref.read(tasksProvider.notifier).loadTasksPaginated();
    }
  }

  @override
  Widget build(BuildContext context) {
    final tasksState = ref.watch(tasksProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Search tasks...',
                  border: InputBorder.none,
                  hintStyle: TextStyle(color: Colors.grey),
                ),
                style: const TextStyle(color: Colors.black87, fontSize: 16),
                onChanged: (value) {
                  // Debounce search with 300ms delay
                  Future.delayed(const Duration(milliseconds: 300), () {
                    if (value == _searchController.text) {
                      ref.read(tasksProvider.notifier).searchTasks(value);
                    }
                  });
                },
              )
            : const Text(
                'Smart Task Manager',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                _isSearching = !_isSearching;
                if (!_isSearching) {
                  _searchController.clear();
                  ref.read(tasksProvider.notifier).clearSearch();
                }
              });
            },
          ),
        ],
      ),
      body: tasksState.isLoading && tasksState.displayTasks.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : tasksState.error != null && tasksState.displayTasks.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 64,
                        color: Colors.red,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        tasksState.error!,
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.red,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: () {
                          ref.read(tasksProvider.notifier).loadTasksPaginated(refresh: true);
                        },
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : tasksState.displayTasks.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _isSearching ? Icons.search_off : Icons.task_outlined,
                            size: 80,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _isSearching ? 'No tasks found' : 'No tasks yet',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[600],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _isSearching 
                                ? 'Try searching with different keywords'
                                : 'Tap the + button to create your first task',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: () async {
                        await ref.read(tasksProvider.notifier).loadTasksPaginated(refresh: true);
                      },
                      child: ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.all(24),
                        itemCount: tasksState.displayTasks.length + (tasksState.isLoadingMore && !_isSearching ? 1 : 0),
                        itemBuilder: (context, index) {
                          // Show loading indicator at the bottom (only when not searching)
                          if (index == tasksState.displayTasks.length && !_isSearching) {
                            return const Padding(
                              padding: EdgeInsets.all(16),
                              child: Center(
                                child: CircularProgressIndicator(),
                              ),
                            );
                          }
                          
                          final task = tasksState.displayTasks[index];
                          return TaskCard(
                            task: task,
                            onTap: () {
                              if (task.id != null) {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute<void>(
                                    builder: (context) => TaskDetailsPage(
                                      taskId: task.id!,
                                    ),
                                  ),
                                );
                              }
                            },
                          );
                        },
                      ),
                    ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (context) => const CreateTaskPage(),
            ),
          );
          // Reload tasks after returning from create page
          if (mounted) {
            await ref.read(tasksProvider.notifier).loadTasksPaginated(refresh: true);
          }
        },
        backgroundColor: const Color(0xFF667eea),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'New Task',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
