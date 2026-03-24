import 'dart:io';
import 'package:flutter/material.dart';

class EmotionDetectionScreen extends StatelessWidget {
  final String emotion;
  final String imagePath;

  const EmotionDetectionScreen({
    Key? key,
    required this.emotion,
    required this.imagePath,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Emotion Detection")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "Detected Emotion:",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              emotion,
              style: const TextStyle(fontSize: 28, color: Colors.blue),
            ),
            const SizedBox(height: 30),
            if (imagePath.isNotEmpty)
              Column(
                children: [
                  Text(
                    "Your Photo:",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Image.file(
                    File(imagePath),
                    height: 300,
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
