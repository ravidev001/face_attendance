import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:test_app/services/image_match_api.dart';

class ImageMatchScreen extends StatefulWidget {
  const ImageMatchScreen({super.key});

  @override
  State<ImageMatchScreen> createState() => _ImageMatchScreenState();
}

class _ImageMatchScreenState extends State<ImageMatchScreen> {
  File? _image;
  bool _loading = false;
  String _result = '';

  final ImagePicker _picker = ImagePicker();

  // 📷 Camera picker
  Future<void> pickFromCamera() async {
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 85,
    );

    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
        _result = '';
      });
    }
  }

  // 🖼 Gallery picker
  Future<void> pickFromGallery() async {
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );

    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
        _result = '';
      });
    }
  }

  Future<void> uploadImage() async {
    if (_image == null) return;

    setState(() => _loading = true);

    try {
      final response = await ImageMatchApi.matchImage(_image!);

      setState(() {
        _result = response['result'].toString();
      });
    } catch (e) {
      setState(() {
        _result = 'Error: ${e.toString()}';
      });
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Image Match')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (_image != null) Image.file(_image!, height: 200),

              const SizedBox(height: 20),

              // 📷 Camera button
              ElevatedButton(
                onPressed: pickFromCamera,
                child: const Text('Pick From Camera'),
              ),

              const SizedBox(height: 10),

              // 🖼 Gallery button
              ElevatedButton(
                onPressed: pickFromGallery,
                child: const Text('Pick From Gallery'),
              ),

              const SizedBox(height: 10),

              ElevatedButton(
                onPressed: _loading ? null : uploadImage,
                child: _loading
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Upload & Match'),
              ),

              const SizedBox(height: 20),

              Text(_result, style: const TextStyle(fontSize: 16)),
            ],
          ),
        ),
      ),
    );
  }
}
