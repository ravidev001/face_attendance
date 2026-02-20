import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:test_app/model/taskModel.dart';

class ApiService {
  static const baseUrl = "http://10.0.2.2:8000/api";

  static Future<List<Task>> getTasks() async {
    final res = await http.get(Uri.parse("$baseUrl/tasks"));

    final data = jsonDecode(res.body)['tasks'] ?? jsonDecode(res.body)['data'];

    return List.from(data).map((e) => Task.fromJson(e)).toList();
  }

  static Future<void> addTask(String title, String desc) async {
    await http.post(
      Uri.parse("$baseUrl/tasks"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "title": title,
        "descruiption": desc,
        "is_completed": false,
      }),
    );
  }

  // static Future<void> changeStatus(int id, bool status) async {
  //   await http.patch(
  //     Uri.parse("$baseUrl/tasks/$id"),
  //     headers: {"Content-Type": "application/json"},
  //     body: jsonEncode({"is_completed": status}),
  //   );
  // }
  static Future<bool> changeStatus(int id, bool status) async {
  final res = await http.patch(
    Uri.parse("$baseUrl/tasks/$id"),
    headers: {"Content-Type": "application/json"},
    body: jsonEncode({
      "is_completed": status,
    }),
  );

  return res.statusCode == 200;
}

}
