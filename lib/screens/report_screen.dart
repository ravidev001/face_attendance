import 'package:flutter/material.dart';
import 'package:test_app/core/database/database_helper.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  List<Map<String, dynamic>> data = [];

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final db = await DatabaseHelper().database;
    data = await db.rawQuery('''
      SELECT attendance.*, users.name
      FROM attendance
      JOIN users ON users.id = attendance.user_id
    ''');
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Center(child: const Text("Report"))),
      body: ListView.builder(
        itemCount: data.length,
        itemBuilder: (_, i) {
          return Card(
            elevation: 10,
            child: ListTile(
              title: Text(data[i]['name']),
              subtitle: Text("${data[i]['date']} ${data[i]['time']}"),
            ),
          );
        },
      ),
    );
  }
}
