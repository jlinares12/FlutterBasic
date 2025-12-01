import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

import '../auth_routes/sign_in_route.dart';
import '../auth_service.dart';

class TaskList extends StatefulWidget {
  const TaskList({super.key});

  @override
  State<TaskList> createState() => _TaskListState();
}

class _TaskListState extends State<TaskList> {
  final TextEditingController _taskController = TextEditingController();
  final User? currentUser = FirebaseAuth.instance.currentUser;

  // Reference to the Realtime Database
  late final DatabaseReference _tasksRef;

  // Stream for the builder to listen to
  late final Stream<DatabaseEvent> _tasksStream;

  @override
  void initState() {
    super.initState();
    if (currentUser != null) {
      _tasksRef = FirebaseDatabase.instance.ref('users/${currentUser!.uid}/tasks');
      // Initialize the stream
      _tasksStream = _tasksRef.onValue;
    }
  }

  // 1. Add Task
  void _addTask(String title) {
    if (title.isNotEmpty && currentUser != null) {
      _tasksRef.push().set({
        'title': title,
        'isCompleted': false,
        'timestamp': ServerValue.timestamp,
      });
      _taskController.clear();
    }
  }

  // 2. Update Task
  void _toggleTask(String key, bool currentStatus) {
    _tasksRef.child(key).update({'isCompleted': !currentStatus});
  }

  // 3. Delete Task
  void _deleteTask(String key) {
    _tasksRef.child(key).remove();
  }

  void _showAddTaskDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add New Task'),
          content: TextField(
            controller: _taskController,
            decoration: const InputDecoration(hintText: "Enter task name"),
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _taskController.clear();
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                _addTask(_taskController.text);
                Navigator.of(context).pop();
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    void performSignOut() async {
      try {
        await authService.value.signOut();
        if (context.mounted){
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => const LoginPage()),
                (route) => false,
          );
        }
      } on FirebaseAuthException catch (e) {
        debugPrint(e.message);
      }
    }

    void confirmSignOut() {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text("Logout"),
            content: const Text("Are you sure you want to log out?"),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text("Cancel"),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  performSignOut();
                },
                child: const Text("Log Out", style: TextStyle(color: Colors.red)),
              ),
            ],
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(
          backgroundColor: Colors.deepOrange,
          title: const Text('Task List'),
          actions: [IconButton(
            icon: const Icon(Icons.logout),
            onPressed: confirmSignOut,
          )]
      ),
      body: StreamBuilder<DatabaseEvent>(
        stream: _tasksStream,
        builder: (context, snapshot) {
          // 1. Check for connection errors
          if (snapshot.hasError) {
            return const Center(child: Text('Something went wrong'));
          }

          // 2. Show loading while waiting for first data
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // 3. Check if data exists and is not empty
          if (!snapshot.hasData || snapshot.data!.snapshot.value == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.checklist, size: 80, color: Colors.grey[400]),
                  const SizedBox(height: 20),
                  Text(
                    "No tasks yet. Add one!",
                    style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                  ),
                ],
              ),
            );
          }

          Map<dynamic, dynamic> data = snapshot.data!.snapshot.value as Map<dynamic, dynamic>;
          List<Map<String, dynamic>> tasks = [];

          data.forEach((key, value) {
            final currentTask = Map<String, dynamic>.from(value);
            currentTask['key'] = key; // Store the key for updating/deleting
            tasks.add(currentTask);
          });

          return ListView.builder(
            itemCount: tasks.length,
            itemBuilder: (context, index) {
              final task = tasks[index];
              final String title = task['title'] ?? 'Untitled';
              final bool isCompleted = task['isCompleted'] ?? false;
              final String key = task['key'];

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  leading: Checkbox(
                    value: isCompleted,
                    onChanged: (bool? value) {
                      _toggleTask(key, isCompleted);
                    },
                    activeColor: Colors.deepOrange,
                  ),
                  title: Text(
                    title,
                    style: TextStyle(
                      decoration: isCompleted
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                      color: isCompleted ? Colors.grey : Colors.black,
                    ),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.redAccent),
                    onPressed: () => _deleteTask(key),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddTaskDialog,
        backgroundColor: Colors.deepOrange,
        child: const Icon(Icons.add),
      ),
    );
  }

  @override
  void dispose() {
    _taskController.dispose();
    super.dispose();
  }
}
