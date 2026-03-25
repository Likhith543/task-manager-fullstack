import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Task Manager',
      debugShowCheckedModeBanner: false,
      home: TaskScreen(),
    );
  }
}

class TaskScreen extends StatefulWidget {
  @override
  _TaskScreenState createState() => _TaskScreenState();
}

class _TaskScreenState extends State<TaskScreen> {
  List tasks = [];
  bool isLoading = false;

  final String baseUrl = "http://127.0.0.1:8000";

  final titleController = TextEditingController();
  final descController = TextEditingController();

  String selectedStatus = "To-Do";

  @override
  void initState() {
    super.initState();
    fetchTasks();
  }

  Future<void> fetchTasks() async {
    final response = await http.get(Uri.parse('$baseUrl/tasks'));
    final data = json.decode(response.body);

    setState(() {
      tasks = data;
    });
  }

  Future<void> addTask() async {
    setState(() => isLoading = true);

    await http.post(
      Uri.parse('$baseUrl/tasks'),
      headers: {"Content-Type": "application/json"},
      body: json.encode({
        "title": titleController.text,
        "description": descController.text,
        "due_date": "2026-03-25T10:00:00",
        "status": selectedStatus,
        "blocked_by": null
      }),
    );

    titleController.clear();
    descController.clear();
    selectedStatus = "To-Do";

    await fetchTasks();
    setState(() => isLoading = false);
  }

  Future<void> deleteTask(String id) async {
    await http.delete(Uri.parse('$baseUrl/tasks/$id'));
    await fetchTasks();
  }

  void showAddDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Add Task"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: InputDecoration(labelText: "Title"),
              ),
              TextField(
                controller: descController,
                decoration: InputDecoration(labelText: "Description"),
              ),
              DropdownButtonFormField(
                value: selectedStatus,
                items: ["To-Do", "In Progress", "Done"]
                    .map((status) => DropdownMenuItem(
                          value: status,
                          child: Text(status),
                        ))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    selectedStatus = value.toString();
                  });
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () async {
                await addTask();
                Navigator.pop(context);
              },
              child: Text("Save"),
            ),
          ],
        );
      },
    );
  }

  // 🔥 BLOCKED LOGIC
  bool isBlocked(task) {
    if (task["blocked_by"] == null) return false;

    final blockedTask = tasks.firstWhere(
      (t) => t["id"] == task["blocked_by"],
      orElse: () => null,
    );

    return blockedTask != null && blockedTask["status"] != "Done";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Task Manager")),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : tasks.isEmpty
              ? Center(child: Text("No tasks found"))
              : ListView.builder(
                  itemCount: tasks.length,
                  itemBuilder: (context, index) {
                    final task = tasks[index];
                    final blocked = isBlocked(task);

                    return Card(
                      color: blocked ? Colors.grey[300] : Colors.white,
                      margin: EdgeInsets.all(10),
                      child: ListTile(
                        title: Text(task["title"] ?? ""),
                        subtitle: Text(task["status"] ?? ""),

                        trailing: IconButton(
                          icon: Icon(Icons.delete, color: Colors.red),
                          onPressed: blocked
                              ? null
                              : () {
                                  deleteTask(task["id"]);
                                },
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: showAddDialog,
        child: Icon(Icons.add),
      ),
    );
  }
}