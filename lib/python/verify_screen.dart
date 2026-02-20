// ignore_for_file: use_build_context_synchronously

import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'result_screen.dart';

const String baseUrl = "http://172.17.0.62/api";

// const String baseUrl = "http://10.0.2.2:8000/api";

class VerifyScreen extends StatefulWidget {
  const VerifyScreen({super.key});

  @override
  State<VerifyScreen> createState() => _VerifyScreenState();
}

class _VerifyScreenState extends State<VerifyScreen> {
  bool isLoading = false;

  late final FaceDetector _faceDetector;

  @override
  void initState() {
    super.initState();

    _faceDetector = FaceDetector(
      options: FaceDetectorOptions(
        performanceMode: FaceDetectorMode.accurate,
        enableLandmarks: true,
        enableClassification: true, // Needed for eye detection
        enableTracking: true,
      ),
    );
  }

  @override
  void dispose() {
    _faceDetector.close();
    super.dispose();
  }

  // 🔥 FACE VALIDATION FUNCTION
  Future<bool> validateFace(File imageFile) async {
    final inputImage = InputImage.fromFile(imageFile);
    final faces = await _faceDetector.processImage(inputImage);

    // 1️⃣ No face
    if (faces.isEmpty) {
      _showError("No face detected. Please try again.");
      return false;
    }

    // 2️⃣ Multiple faces
    if (faces.length > 1) {
      _showError("Multiple faces detected. Only one person allowed.");
      return false;
    }

    final face = faces.first;

    // 3️⃣ Eyes open check
    if ((face.leftEyeOpenProbability ?? 0) < 0.6 ||
        (face.rightEyeOpenProbability ?? 0) < 0.6) {
      _showError("Please keep both eyes open.");
      return false;
    }

    // 4️⃣ Head straight check
    if ((face.headEulerAngleY ?? 0).abs() > 15 ||
        (face.headEulerAngleZ ?? 0).abs() > 15) {
      _showError("Please look straight at the camera.");
      return false;
    }

    // 5️⃣ Face size check (avoid partial face)
    final boundingBox = face.boundingBox;

    if (boundingBox.width < 150 || boundingBox.height < 150) {
      _showError("Move closer. Face too small or not fully visible.");
      return false;
    }

    return true;
  }

  Future<void> captureAndVerify() async {
    final picker = ImagePicker();

    try {
      final picked = await picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 70,
        maxWidth: 800,
      );

      if (picked == null) return;

      File capturedImage = File(picked.path);

      setState(() => isLoading = true);

      // 🔥 VALIDATE FACE FIRST
      bool isValid = await validateFace(capturedImage);

      if (!isValid) {
        setState(() => isLoading = false);
        return;
      }

      // ✅ If face valid → send to backend
      var uri = Uri.parse("$baseUrl/verify-face");
      var request = http.MultipartRequest("POST", uri);

      request.headers.addAll({"Accept": "application/json"});

      request.files.add(
        await http.MultipartFile.fromPath("image", capturedImage.path),
      );

      var streamedResponse = await request.send().timeout(
        const Duration(seconds: 20),
      );

      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  ResultScreen(result: data, capturedImage: capturedImage),
            ),
          );
        }
      } else {
        _showError("Server Error (${response.statusCode}): ${response.body}");
      }
    } catch (e) {
      _showError("Error: $e");
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !isLoading,
      child: Scaffold(
        appBar: AppBar(title: const Text("Verify User")),
        body: Stack(
          children: [
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.face, size: 100, color: Colors.blueGrey),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: isLoading ? null : captureAndVerify,
                    icon: const Icon(Icons.camera_alt),
                    label: const Text("Capture & Verify"),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 30,
                        vertical: 15,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            if (isLoading)
              Container(
                color: Colors.black.withOpacity(0.7),
                child: const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(color: Colors.white),
                      SizedBox(height: 20),
                      Text(
                        "Validating & Processing Face...",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        "Please wait",
                        style: TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
