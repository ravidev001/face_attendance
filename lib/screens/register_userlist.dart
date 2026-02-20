import 'dart:io';
import 'package:flutter/material.dart';
import 'package:test_app/core/database/database_helper.dart';

class UserListScreen extends StatefulWidget {
  const UserListScreen({super.key});

  @override
  State<UserListScreen> createState() => _UserListScreenState();
}

class _UserListScreenState extends State<UserListScreen> {
  List<Map<String, dynamic>> users = [];

  @override
  void initState() {
    super.initState();
    loadUsers();
  }

  Future<void> loadUsers() async {
    final db = await DatabaseHelper().database;

    users = await db.rawQuery('''
      SELECT * FROM users
    ''');

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Registered Users"), centerTitle: true),
      body: users.isEmpty
          ? const Center(
              child: Text("No Users Found", style: TextStyle(fontSize: 16)),
            )
          : ListView.builder(
              itemCount: users.length,
              itemBuilder: (_, i) {
                final user = users[i];

                return Card(
                  elevation: 6,
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      radius: 28,
                      backgroundImage: File(user['image_path']).existsSync()
                          ? FileImage(File(user['image_path']))
                          : null,
                      child: !File(user['image_path']).existsSync()
                          ? const Icon(Icons.person)
                          : null,
                    ),
                    title: Text(
                      user['name'] ?? '',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text("ID: ${user['id']}"),
                  ),
                );
              },
            ),
    );
  }
}
