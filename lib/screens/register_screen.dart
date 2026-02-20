// ignore_for_file: unused_element

import 'dart:convert';
import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../core/database/database_helper.dart';
import '../services/face_detection_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController controller = TextEditingController();
  final ImagePicker picker = ImagePicker();

  // ===============================
  // COMMON SAVE FUNCTION
  // ===============================
  Future<void> _processAndSave(File tempFile) async {
    final faceData = await FaceDetectionService().extractFaceData(tempFile);

    if (faceData == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("No Face Found")));
      return;
    }

    final directory = await getApplicationDocumentsDirectory();

    final newPath =
        "${directory.path}/${DateTime.now().millisecondsSinceEpoch}.jpg";

    final savedImage = await tempFile.copy(newPath);

    final db = await DatabaseHelper().database;
    await db.insert('users', {
      'name': controller.text.trim(),
      'face_data': jsonEncode(faceData),
      'image_path': savedImage.path,
    });
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Registered Successfully")));
    controller.clear();
  }

  // ===============================
  // OPEN FRONT CAMERA ONLY
  // ===============================
  Future<void> _openFrontCamera() async {
    if (controller.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Enter Name First")));
      return;
    }

    final cameras = await availableCameras();

    final frontCamera = cameras.firstWhere(
      (camera) => camera.lensDirection == CameraLensDirection.front,
    );

    final controllerCamera = CameraController(
      frontCamera,
      ResolutionPreset.medium,
      enableAudio: false,
    );

    await controllerCamera.initialize();

    final picture = await controllerCamera.takePicture();

    await controllerCamera.dispose();

    File file = File(picture.path);

    await _processAndSave(file);
  }

  // ===============================
  // GALLERY PICK
  // ===============================
  Future<void> _pickFromGallery() async {
    if (controller.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Enter Name First")));
      return;
    }

    final image = await picker.pickImage(source: ImageSource.gallery);

    if (image == null) return;

    File file = File(image.path);

    await _processAndSave(file);
  }

  // ===============================
  // OPTIONS SHEET
  // ===============================
  void _showOptions() {
    showModalBottomSheet(
      context: context,
      builder: (_) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text("Open Front Camera"),
                onTap: () {
                  Navigator.pop(context);
                  _openFrontCamera();
                },
              ),

              ListTile(
                leading: const Icon(Icons.photo),
                title: const Text("Select from Gallery"),
                onTap: () {
                  Navigator.pop(context);
                  _pickFromGallery();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Register User")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                labelText: "Enter Name",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 30),
            ElevatedButton.icon(
              onPressed: () {
                _pickFromGallery();
              },
              // _showOptions,
              icon: const Icon(Icons.add_a_photo),
              label: const Text("Select Image"),
            ),
          ],
        ),
      ),
    );
  }
}
