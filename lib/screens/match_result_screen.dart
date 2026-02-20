import 'dart:io';
import 'package:flutter/material.dart';

class MatchResultScreen extends StatelessWidget {
  final String registeredImage;
  final String currentImage;
  final String name;
  final double score;

  const MatchResultScreen({
    super.key,
    required this.registeredImage,
    required this.currentImage,
    required this.name,
    required this.score,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Match Result")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              "Matched: $name",
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            // Text("Score: ${score.toStringAsFixed(3)}"),
            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Column(
                  children: [
                    const Text("Registered"),
                    const SizedBox(height: 8),
                    Image.file(
                      File(registeredImage),
                      width: 150,
                      height: 200,
                      fit: BoxFit.cover,
                    ),
                  ],
                ),

                Column(
                  children: [
                    const Text("Current"),
                    const SizedBox(height: 8),
                    Image.file(
                      File(currentImage),
                      width: 150,
                      height: 200,
                      fit: BoxFit.cover,
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
