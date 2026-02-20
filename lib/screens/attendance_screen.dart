// ignore_for_file: use_build_context_synchronously

import 'dart:convert';
import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import '../core/database/database_helper.dart';
import '../services/face_detection_service.dart';
import '../services/face_matching_service.dart';
import '../services/attendance_service.dart';
import 'match_result_screen.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});
  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  CameraController? _controller;
  bool isCameraReady = false;
  bool isProcessing = false;

  final double threshold = 0.08;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    final cameras = await availableCameras();

    final frontCamera = cameras.firstWhere(
      (camera) => camera.lensDirection == CameraLensDirection.front,
    );

    _controller = CameraController(
      frontCamera,
      ResolutionPreset.high, // 🔥 Better accuracy
      enableAudio: false,
    );

    await _controller!.initialize();

    if (!mounted) return;

    setState(() {
      isCameraReady = true;
    });
  }

  Future<void> _captureAndMatch() async {

    if (isProcessing) return;
    setState(() {
      isProcessing = true;
    });


    try {
      final picture = await _controller!.takePicture();
      File file = File(picture.path);

      final currentFace = await FaceDetectionService().extractFaceData(file);

      if (currentFace == null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("No Face Found")));
        return;
      }

      final db = await DatabaseHelper().database;
      final users = await db.query('users');

      if (users.isEmpty) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("No Registered Users")));
        return;
      }

      double minDifference = double.infinity;
      Map<String, dynamic>? bestMatchUser;

      for (var user in users) {
        Map<String, double> stored = Map<String, double>.from(
          jsonDecode(user['face_data'] as String),
        );

        double diff = FaceMatchingService().calculateDifference(
          stored,
          currentFace,
        );

        // 🔥 Debug for tuning
        debugPrint("Checking ${user['name']} → Diff: $diff");

        if (diff < minDifference) {
          minDifference = diff;
          bestMatchUser = user;
        }
      }

      debugPrint("Best Match Diff: $minDifference");

      if (bestMatchUser != null && minDifference < threshold) {
        await AttendanceService().markAttendance(bestMatchUser['id'] as int);

        String registeredPath = bestMatchUser['image_path'] as String;

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => MatchResultScreen(
              registeredImage: registeredPath,
              currentImage: file.path,
              name: bestMatchUser!['name'],
              score: minDifference,
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Face Not Matched")));
      }
    } catch (e) {
      debugPrint("Error: $e");
    }

    setState(() {
      isProcessing = false;
    });
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Attendance (Front Camera)")),
      body: isCameraReady
          ? Stack(
              children: [
                CameraPreview(_controller!),

                // Capture Button
                Positioned(
                  bottom: 40,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: FloatingActionButton(
                      onPressed: isProcessing ? null : _captureAndMatch,
                      child: isProcessing
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Icon(Icons.camera),
                    ),
                  ),
                ),
              ],
            )
          : const Center(child: CircularProgressIndicator()),
    );
  }
}
