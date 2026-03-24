import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:emotion_music_app/services/api_service.dart';


class CameraScreen extends StatefulWidget {
  const CameraScreen({Key? key}) : super(key: key);

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  CameraController? _controller;
  bool _isCameraReady = false;
  bool _isDetecting = false;

  @override
  void initState() {
    super.initState();
    print("📸 CameraScreen initState()");
    _initCamera();
  }

  // -------------------------------------------------------
  // Initialize Camera
  // -------------------------------------------------------
  Future<void> _initCamera() async {
    try {
      print("📸 Initializing camera...");

      final cameras = await availableCameras();

      final frontCamera = cameras.firstWhere(
        (cam) => cam.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );

      _controller = CameraController(
        frontCamera,
        ResolutionPreset.medium,
        enableAudio: false,
      );

      await _controller!.initialize();

      print("📸 Camera initialized");

      if (mounted) {
        setState(() => _isCameraReady = true);
      }
    } catch (e) {
      print("❌ Camera initialization error: $e");
    }
  }

  // -------------------------------------------------------
  // Capture → Send to API → Get Emotion
  // -------------------------------------------------------
  Future<void> _captureAndDetect() async {
    print("🔥 CAPTURE BUTTON PRESSED");

    if (_controller == null || !_controller!.value.isInitialized) {
      print("❌ Camera not ready");
      return;
    }

    try {
      setState(() => _isDetecting = true);

      print("📷 Taking picture...");
      final XFile image = await _controller!.takePicture();
      print("📷 Picture taken: ${image.path}");

      await _controller!.pausePreview();
      print("⏸ Camera preview paused");

      print("🌐 CALLING detectEmotion API...");

      final String? emotion =
          await ApiService.detectEmotion(File(image.path));

      if (emotion == null) {
        print("❌ API returned NULL. Emotion not detected.");
        return;
      }

      print("✅ EMOTION RECEIVED FROM API: $emotion");

      if (mounted) {
        Navigator.pop(context, emotion.toLowerCase());
      }

    } catch (e) {
      print("❌ Emotion detection error: $e");
    } finally {
      if (mounted) {
        setState(() => _isDetecting = false);
      }
      print("🔁 Detection cycle finished");
    }
  }

  @override
  void dispose() {
    print("🧹 Disposing camera");
    _controller?.dispose();
    super.dispose();
  }

  // -------------------------------------------------------
  // UI
  // -------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Detect Emotion")),
      body: Column(
        children: [
          Expanded(
            child: _isCameraReady
                ? CameraPreview(_controller!)
                : const Center(child: CircularProgressIndicator()),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: _isDetecting ? null : _captureAndDetect,
            icon: const Icon(Icons.camera_alt),
            label: Text(
              _isDetecting ? "Detecting..." : "Capture Emotion",
            ),
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }
}
