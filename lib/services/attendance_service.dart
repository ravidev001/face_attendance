import 'package:test_app/core/database/database_helper.dart';


class AttendanceService {
  Future<void> markAttendance(int userId) async {
    final db = await DatabaseHelper().database;
    DateTime now = DateTime.now();

    await db.insert('attendance', {
      'user_id': userId,
      'date': now.toString().split(' ')[0],
      'time': now.toString().split(' ')[1],
      'status': 'Present'
    });
  }
}
