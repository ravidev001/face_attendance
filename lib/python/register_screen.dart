// // ignore_for_file: use_build_context_synchronously

// import 'dart:convert';
// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'package:image_picker/image_picker.dart';

// // 1. IF USING ANDROID EMULATOR: Use "http://10.0.2.2"
// // 2. IF USING PHYSICAL DEVICE: Use your PC IP (192.168.x.x) and ensure
// //    the server is running with: php artisan serve --host=0.0.0.0
// const String baseUrl = "http://10.0.2.2:8000/api";

// class RegisterScreen extends StatefulWidget {
//   const RegisterScreen({super.key});

//   @override
//   State<RegisterScreen> createState() => _RegisterScreenState();
// }

// class _RegisterScreenState extends State<RegisterScreen> {
//   final nameController = TextEditingController();
//   final emailController = TextEditingController();
//   final ImagePicker picker = ImagePicker();

//   File? selectedImage;
//   bool isLoading = false;

//   Future<void> _pickImage(ImageSource source) async {
//     try {
//       final picked = await picker.pickImage(
//         source: source,
//         imageQuality: 50,
//       ); // Compressed for faster upload
//       if (picked != null) {
//         setState(() => selectedImage = File(picked.path));
//       }
//     } catch (e) {
//       debugPrint("Error picking image: $e");
//     }
//   }

//   Future<void> registerUser() async {
//     if (selectedImage == null ||
//         nameController.text.isEmpty ||
//         emailController.text.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text("Please fill all fields and select an image"),
//         ),
//       );
//       return;
//     }

//     setState(() => isLoading = true);

//     try {
//       var uri = Uri.parse("$baseUrl/register-face");
//       var request = http.MultipartRequest("POST", uri);

//       // Add Headers (Crucial for some backends)
//       request.headers.addAll({
//         "Accept": "application/json",
//         "Content-Type": "multipart/form-data",
//       });

//       request.fields.addAll({
//         "name": nameController.text.trim(),
//         "email": emailController.text.trim(),
//       });

//       request.files.add(
//         await http.MultipartFile.fromPath("image", selectedImage!.path),
//       );

//       // Use a timeout to prevent infinite hanging
//       var streamedResponse = await request.send().timeout(
//         const Duration(seconds: 10),
//       );
//       var response = await http.Response.fromStream(streamedResponse);

//       if (response.statusCode == 200 || response.statusCode == 201) {
//         var data = jsonDecode(response.body);
//         _showSnackBar(
//           data['message'] ?? "Registered Successfully!",
//           Colors.green,
//         );

//         setState(() {
//           selectedImage = null;
//           nameController.clear();
//           emailController.clear();
//         });
//       } else {
//         debugPrint("Server Error: ${response.body}");
//         _showSnackBar(
//           "Server Error (${response.statusCode}): ${response.body}",
//           Colors.red,
//         );
//       }
//     } on SocketException {
//       _showSnackBar(
//         "Network Error: Check if server is running at $baseUrl",
//         Colors.red,
//       );
//     } catch (e) {
//       _showSnackBar("Error: $e", Colors.red);
//     } finally {
//       if (mounted) setState(() => isLoading = false);
//     }
//   }

//   void _showSnackBar(String message, Color color) {
//     ScaffoldMessenger.of(
//       context,
//     ).showSnackBar(SnackBar(content: Text(message), backgroundColor: color));
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text("Register User")),
//       body: Stack(
//         children: [
//           Padding(
//             padding: const EdgeInsets.all(20),
//             child: SingleChildScrollView(
//               child: Column(
//                 children: [
//                   TextField(
//                     controller: nameController,
//                     decoration: const InputDecoration(
//                       labelText: "Name",
//                       border: UnderlineInputBorder(),
//                     ),
//                   ),
//                   const SizedBox(height: 10),
//                   TextField(
//                     controller: emailController,
//                     decoration: const InputDecoration(
//                       labelText: "Email",
//                       border: UnderlineInputBorder(),
//                     ),
//                   ),
//                   const SizedBox(height: 20),
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                     children: [
//                       ElevatedButton.icon(
//                         onPressed: () => _pickImage(ImageSource.camera),
//                         icon: const Icon(Icons.camera_alt),
//                         label: const Text("Camera"),
//                       ),
//                       ElevatedButton.icon(
//                         onPressed: () => _pickImage(ImageSource.gallery),
//                         icon: const Icon(Icons.photo),
//                         label: const Text("Gallery"),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 20),
//                   if (selectedImage != null)
//                     Image.file(selectedImage!, height: 180),
//                   const SizedBox(height: 20),
//                   SizedBox(
//                     width: double.infinity,
//                     child: ElevatedButton(
//                       onPressed: isLoading ? null : registerUser,
//                       style: ElevatedButton.styleFrom(
//                         padding: const EdgeInsets.all(15),
//                       ),
//                       child: const Text("Register"),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//           if (isLoading)
//             const Opacity(
//               opacity: 0.5,
//               child: ModalBarrier(dismissible: false, color: Colors.black),
//             ),
//           if (isLoading) const Center(child: CircularProgressIndicator()),
//         ],
//       ),
//     );
//   }
// }

// ignore_for_file: use_build_context_synchronously

import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

// const String baseUrl = "http://172.17.0.62/api";
const String baseUrl = "http://10.0.2.2:8000/api";

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final ImagePicker picker = ImagePicker();

  File? selectedImage;
  bool isLoading = false;

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picked = await picker.pickImage(source: source, imageQuality: 50);
      if (picked != null) {
        setState(() => selectedImage = File(picked.path));
      }
    } catch (e) {
      debugPrint("Error picking image: $e");
    }
  }

  Future<void> registerUser() async {
    if (selectedImage == null ||
        nameController.text.isEmpty ||
        emailController.text.isEmpty) {
      _showSnackBar(
        "Please fill all fields and select an image",
        Colors.orange,
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      var uri = Uri.parse("$baseUrl/register-face");
      var request = http.MultipartRequest("POST", uri);

      request.headers.addAll({
        "Accept": "application/json",
        "Content-Type": "multipart/form-data",
      });

      request.fields.addAll({
        "name": nameController.text.trim(),
        "email": emailController.text.trim(),
      });

      request.files.add(
        await http.MultipartFile.fromPath("image", selectedImage!.path),
      );

      var streamedResponse = await request.send().timeout(
        const Duration(seconds: 15),
      );
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200 || response.statusCode == 201) {
        var data = jsonDecode(response.body);
        _showSnackBar(
          data['message'] ?? "Registered Successfully!",
          Colors.green,
        );
        setState(() {
          selectedImage = null;
          nameController.clear();
          emailController.clear();
        });
      } else {
        _showSnackBar("Error: ${response.statusCode}", Colors.red);
      }
    } catch (e) {
      _showSnackBar("Connection Error", Colors.red);
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).primaryColor;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          "Face Registration",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black87,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Create Profile",
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const Text(
                  "Fill in details and upload a clear face photo",
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 30),

                // Input Card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      _buildTextField(
                        controller: nameController,
                        label: "Full Name",
                        icon: Icons.person_outline,
                      ),
                      const SizedBox(height: 20),
                      _buildTextField(
                        controller: emailController,
                        label: "Email Address",
                        icon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),

                // Image Selection Area
                const Text(
                  "Face Identity",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 15),
                GestureDetector(
                  onTap: () => _showPickerOptions(),
                  child: Container(
                    height: 200,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.grey[300]!, width: 2),
                      image: selectedImage != null
                          ? DecorationImage(
                              image: FileImage(selectedImage!),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: selectedImage == null
                        ? Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.add_a_photo_outlined,
                                size: 50,
                                color: Colors.grey[600],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                "Tap to upload photo",
                                style: TextStyle(color: Colors.grey[600]),
                              ),
                            ],
                          )
                        : Align(
                            alignment: Alignment.bottomRight,
                            child: Container(
                              margin: const EdgeInsets.all(10),
                              padding: const EdgeInsets.all(8),
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.edit,
                                size: 20,
                                color: Colors.blue,
                              ),
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 40),

                // Register Button
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : registerUser,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      elevation: 2,
                    ),
                    child: const Text(
                      "Complete Registration",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          if (isLoading)
            Container(
              color: Colors.white.withOpacity(0.8),
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 20),
                    Text(
                      "Uploading Identity...",
                      style: TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 22),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        filled: true,
        fillColor: Colors.grey[100],
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
    );
  }

  void _showPickerOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Take Photo'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from Gallery'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }
}
