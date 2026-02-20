import 'package:flutter/material.dart';
import 'package:test_app/screens/auto_attendance_screen.dart';
import 'package:test_app/screens/register_userlist.dart';
import 'register_screen.dart';
import 'attendance_screen.dart';
import 'report_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Center(child: const Text("Face Attendance"))),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              child: const Text("Register Face"),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const RegisterScreen()),
                );
              },
            ),
            SizedBox(height: 10),
            ElevatedButton(
              child: const Text("Mark Attendance"),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        const AttendanceScreen
                        // AutoAttendanceScreen
                        (),
                  ),
                );
              },
            ),
            SizedBox(height: 10),
            ElevatedButton(
              child: const Text("View Report"),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ReportScreen()),
                );
              },
            ),
            SizedBox(height: 10),
            ElevatedButton(
              child: const Text("Register User"),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const UserListScreen()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
