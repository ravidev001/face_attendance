// ignore_for_file: use_build_context_synchronously

import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'result_screen.dart';

// Use 10.0.2.2 for Android Emulator, or your Local IP (192.168.x.x) for physical devices
const String baseUrl = "http://10.0.2.2:8000/api";

class VerifyScreen extends StatefulWidget {
  const VerifyScreen({super.key});

  @override
  State<VerifyScreen> createState() => _VerifyScreenState();
}

class _VerifyScreenState extends State<VerifyScreen> {
  bool isLoading = false;

  Future<void> captureAndVerify() async {
    
    final picker = ImagePicker();

    try {
      // 1. Pick Image
      final picked = await picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 50, // Higher compression for faster face matching
        maxWidth: 600, // Facial recognition doesn't need 4k images
      );

      if (picked == null) return;

      File capturedImage = File(picked.path);

      setState(() => isLoading = true);

      // 2. Prepare Request
      var uri = Uri.parse("$baseUrl/verify-face");
      var request = http.MultipartRequest("POST", uri);

      // Add common headers
      request.headers.addAll({"Accept": "application/json"});

      request.files.add(
        await http.MultipartFile.fromPath("image", capturedImage.path),
      );

      // 3. Send with Timeout
      // Face recognition can take time, but we shouldn't wait forever
      var streamedResponse = await request.send().timeout(
        const Duration(seconds: 20),
      );

      var response = await http.Response.fromStream(streamedResponse);

      // 4. Handle Response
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
        // Handle specific server errors (404, 500, etc)
        _showError("Server Error (${response.statusCode}): ${response.body}");
      }
    } on SocketException {
      _showError("Connection refused. Is the server running at $baseUrl?");
    } on PathNotFoundException {
      _showError("Could not find the captured image file.");
    } catch (e) {
      _showError("An unexpected error occurred: $e");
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
        duration: const Duration(seconds: 5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Note: PopScope prevents the user from going back while uploading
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
                        "Processing Face...",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        "Comparing with database",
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
