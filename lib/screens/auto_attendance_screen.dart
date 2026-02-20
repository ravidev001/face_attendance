import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

import '../core/database/database_helper.dart';
import '../services/face_detection_service.dart';
import '../services/face_matching_service.dart';
import '../services/attendance_service.dart';
import 'match_result_screen.dart';

class AutoAttendanceScreen extends StatefulWidget {
  const AutoAttendanceScreen({super.key});

  @override
  State<AutoAttendanceScreen> createState() => _AutoAttendanceScreenState();
}

class _AutoAttendanceScreenState extends State<AutoAttendanceScreen> {
  CameraController? _controller;
  bool isProcessing = false;
  bool attendanceMarked = false;

  final faceDetector = FaceDetector(
    options: FaceDetectorOptions(
      enableLandmarks: true,
      performanceMode: FaceDetectorMode.accurate,
    ),
  );

  @override
  void initState() {
    super.initState();
    initCamera();
  }

  Future<void> initCamera() async {
    final cameras = await availableCameras();

    final frontCamera = cameras.firstWhere(
      (camera) => camera.lensDirection == CameraLensDirection.front,
    );

    _controller = CameraController(
      frontCamera,
      ResolutionPreset.medium,
      enableAudio: false,
    );

    await _controller!.initialize();

    if (!mounted) return;
    setState(() {});

    startAutoCapture();
  }

  /// 🔥 NEW SAFE METHOD (NO STREAM)
  void startAutoCapture() {
    Timer.periodic(const Duration(seconds: 2), (timer) async {
      if (isProcessing ||
          attendanceMarked ||
          !_controller!.value.isInitialized) {
        return;
      }

      isProcessing = true;

      try {
        final picture = await _controller!.takePicture();

        File file = File(picture.path);

        final inputImage = InputImage.fromFilePath(file.path);

        final faces = await faceDetector.processImage(inputImage);

        if (faces.isNotEmpty) {
          attendanceMarked = true;

          await matchAndMark(file);

          timer.cancel();
        }
      } catch (e) {
        print("Error: $e");
      }

      isProcessing = false;
    });
  }

  Future<void> matchAndMark(File file) async {
    final currentFace = await FaceDetectionService().extractFaceData(file);

    if (currentFace == null) {
      attendanceMarked = false;
      return;
    }

    final db = await DatabaseHelper().database;
    final users = await db.query('users');

    double minDifference = double.infinity;
    Map<String, dynamic>? bestUser;

    for (var user in users) {
      Map<String, double> stored = Map<String, double>.from(
        jsonDecode(user['face_data'] as String),
      );

      double diff = FaceMatchingService().calculateDifference(
        stored,
        currentFace,
      );

      if (diff < minDifference) {
        minDifference = diff;
        bestUser = user;
      }
    }

    double threshold = 0.18;

    if (bestUser != null && minDifference < threshold) {
      await AttendanceService().markAttendance(bestUser['id'] as int);

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => MatchResultScreen(
            registeredImage: bestUser!['image_path'],
            currentImage: file.path,
            name: bestUser['name'],
            score: minDifference,
          ),
        ),
      );
    } else {
      attendanceMarked = false;
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    faceDetector.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_controller == null || !_controller!.value.isInitialized) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Auto Attendance")),
      body: CameraPreview(_controller!),
    );
  }
}
