import 'package:flutter/material.dart';
import 'package:test_app/model/taskModel.dart';
import 'package:test_app/screens/addtask.dart';
import 'package:test_app/services/apiServices.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  late Future<List<Task>> tasks;

  @override
  void initState() {
    super.initState();
    load();
  }

  void load() {
    tasks = ApiService.getTasks();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Center(child: Text("Task Manager"))),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => AddTaskScreen()),
          );
          setState(load);
        },
      ),
      body: FutureBuilder<List<Task>>(
        future: tasks,
        builder: (_, snap) {
          if (!snap.hasData) return Center(child: CircularProgressIndicator());

          return ListView.builder(
            itemCount: snap.data!.length,
            itemBuilder: (_, i) {
              final t = snap.data![i];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 08),
                child: Card(
                  elevation: 05,
                  child: CheckboxListTile(
                    title: Text(t.title),
                    subtitle: Text(t.descruiption),
                    value: t.isCompleted,
                    onChanged: (value) async {
                      if (value == null) return;

                      showDialog(
                        context: context,
                        barrierDismissible: false,
                        builder: (_) =>
                            Center(child: CircularProgressIndicator()),
                      );

                      bool ok = await ApiService.changeStatus(t.id, value);

                      Navigator.pop(context); // remove loader

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            ok ? "Status updated" : "Update failed",
                          ),
                        ),
                      );

                      if (ok) {
                        setState(load);
                      }
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
