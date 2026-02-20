import 'dart:io';
import 'package:flutter/material.dart';

class ResultScreen extends StatelessWidget {
  final Map<String, dynamic> result;
  final File capturedImage;

  const ResultScreen({
    super.key,
    required this.result,
    required this.capturedImage,
  });

  @override
  Widget build(BuildContext context) {
    bool matched = result['match'] == true;

    return Scaffold(
      appBar: AppBar(title: const Text("Verification Result")),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Text(
                matched ? "MATCHED" : "NOT MATCHED",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: matched ? Colors.green : Colors.red,
                ),
              ),
              const SizedBox(height: 20),
              const Text("Captured Image"),
              Image.file(capturedImage, height: 200),
              const SizedBox(height: 20),
              if (matched) ...[
                const Text("Registered Image"),
                Image.network(
                  // "http://172.17.0.62/${result['user']['image_path']}",
                  "http://10.0.2.2:8000/${result['user']['image_path']}",
                  height: 200,
                ),
                const SizedBox(height: 10),
                Text(
                  "Name: ${result['user']['name']}",
                  style: TextStyle(fontSize: 24),
                ),

                const SizedBox(height: 10),
                Text(
                  "Email: ${result['user']['email']}",
                  style: TextStyle(fontSize: 24),
                ),

                // const SizedBox(height: 10),
                // Text(
                //   "Similarity: ${result['similarity'].toStringAsFixed(2)}",
                //   style: TextStyle(fontSize: 24),
                // ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
