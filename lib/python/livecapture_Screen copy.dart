import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:http/http.dart' as http;
import 'package:test_app/python/result_screen.dart';
// Make sure this import matches your file structure
// import 'result_screen.dart';

// const String baseUrl = "http://172.17.0.62/api";
const String baseUrl = "http://10.0.2.2:8000/api";

class LiveBlinkCaptureScreen extends StatefulWidget {
  const LiveBlinkCaptureScreen({super.key});

  @override
  State<LiveBlinkCaptureScreen> createState() => _LiveBlinkCaptureScreenState();
}

class _LiveBlinkCaptureScreenState extends State<LiveBlinkCaptureScreen> {
  CameraController? _controller;
  late FaceDetector _faceDetector;
  bool isLoading = false;

  bool _isBusy = false;
  bool _isCapturing = false; // New flag to prevent duplicate capture triggers

  bool wasEyeClosed = false;
  String message = "Align your face";

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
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

    _faceDetector = FaceDetector(
      options: FaceDetectorOptions(
        performanceMode: FaceDetectorMode.fast,
        enableClassification: true,
      ),
    );

    // Start the live detection stream
    await _controller!.startImageStream(_processImage);
    if (mounted) setState(() {});
  }

  Future<void> _processImage(CameraImage image) async {
    // If we are already processing a frame or currently capturing a photo, skip
    if (_isBusy || _isCapturing) return;
    _isBusy = true;

    try {
      final inputImage = _inputImageFromCameraImage(image);
      if (inputImage == null) {
        _isBusy = false;
        return;
      }

      final faces = await _faceDetector.processImage(inputImage);

      if (faces.isEmpty) {
        setState(() => message = "No face detected");
      } else if (faces.length > 1) {
        setState(() => message = "Multiple faces! Use one.");
      } else {
        final face = faces.first;

        // 1. Position Check
        bool straight =
            (face.headEulerAngleY ?? 0).abs() < 15 &&
            (face.headEulerAngleZ ?? 0).abs() < 15;

        // 2. Proximity Check
        bool bigEnough = face.boundingBox.width > 150;

        if (!straight) {
          setState(() => message = "Look straight at the camera");
        } else if (!bigEnough) {
          setState(() => message = "Move closer");
        } else {
          // 3. Blink Logic
          double leftEye = face.leftEyeOpenProbability ?? 1.0;
          double rightEye = face.rightEyeOpenProbability ?? 1.0;

          if (leftEye < 0.2 && rightEye < 0.2) {
            wasEyeClosed = true;
            setState(() => message = "Good! Now open your eyes");
          }

          // Capture trigger: Eyes were closed and are now open
          if (wasEyeClosed && leftEye > 0.6 && rightEye > 0.6) {
            wasEyeClosed = false; // Reset blink state
            _isCapturing = true; // Block further stream processing
            setState(() => message = "Blink detected! Capturing...");
            await _captureAndUpload();
          } else if (!wasEyeClosed) {
            setState(() => message = "Blink once to capture");
          }
        }
      }
    } catch (e) {
      debugPrint("Error processing image: $e");
    } finally {
      _isBusy = false;
    }
  }

  // Helper to convert CameraImage to InputImage (ML Kit)
  InputImage? _inputImageFromCameraImage(CameraImage image) {
    final sensorOrientation = _controller!.description.sensorOrientation;
    InputImageRotation? rotation;
    if (Platform.isAndroid) {
      var rotations = {
        0: InputImageRotation.rotation0deg,
        90: InputImageRotation.rotation90deg,
        180: InputImageRotation.rotation180deg,
        270: InputImageRotation.rotation270deg,
      };
      rotation = rotations[sensorOrientation];
    }

    if (rotation == null) return null;

    final WriteBuffer allBytes = WriteBuffer();
    for (final Plane plane in image.planes) {
      allBytes.putUint8List(plane.bytes);
    }
    final bytes = allBytes.done().buffer.asUint8List();

    return InputImage.fromBytes(
      bytes: bytes,
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: rotation,
        format: InputImageFormat.nv21,
        bytesPerRow: image.planes[0].bytesPerRow,
      ),
    );
  }

  Future<void> _captureAndUpload() async {
    try {
      // IMPORTANT: Stop stream before taking a picture
      await _controller!.stopImageStream();

      // Give the hardware a tiny moment to breathe
      await Future.delayed(const Duration(milliseconds: 200));

      final XFile file = await _controller!.takePicture();
      await _sendToServer(File(file.path));
    } catch (e) {
      debugPrint("Capture failed: $e");
      _reset();
    }
  }

  // Future<void> _sendToServer(File imageFile) async {
  //   try {
  //     var request = http.MultipartRequest(
  //       "POST",
  //       Uri.parse("$baseUrl/verify-face"),
  //     );
  //     request.headers.addAll({"Accept": "application/json"});
  //     request.files.add(
  //       await http.MultipartFile.fromPath("image", imageFile.path),
  //     );

  //     var streamedResponse = await request.send().timeout(
  //       const Duration(seconds: 20),
  //     );
  //     var response = await http.Response.fromStream(streamedResponse);

  //     if (response.statusCode == 200 && mounted) {
  //       final data = jsonDecode(response.body);
  //       // Navigate to result
  //       // Navigator.pushReplacement(...)
  //       setState(() => message = "Success!");
  //     } else {
  //       _reset();
  //     }
  //   } catch (_) {
  //     _reset();
  //   }
  // }

  Future<void> _sendToServer(File imageFile) async {
    try {
      File capturedImage = imageFile;

      setState(() => isLoading = true);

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
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  ResultScreen(result: data, capturedImage: imageFile),
            ),
          ).then((_) => _reset()); // This ensures it resets if they come back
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
        duration: const Duration(seconds: 5),
      ),
    );
  }

  Future<void> _reset() async {
    if (!mounted) return;
    wasEyeClosed = false;
    _isCapturing = false;
    _isBusy = false;
    setState(() => message = "Try again. Blink to capture.");

    if (!_controller!.value.isStreamingImages) {
      await _controller!.startImageStream(_processImage);
    }
  }

  @override
  void dispose() {
    _faceDetector.close();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_controller == null || !_controller!.value.isInitialized) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      body: Stack(
        children: [
          CameraPreview(_controller!),
          // Overlay UI
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
              color: Colors.black54,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_isCapturing)
                    const CircularProgressIndicator(color: Colors.white),
                  const SizedBox(height: 10),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
