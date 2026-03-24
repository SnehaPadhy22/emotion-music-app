import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../database_helper.dart';

class AddSongScreen extends StatefulWidget {
  const AddSongScreen({Key? key}) : super(key: key);

  @override
  State<AddSongScreen> createState() => _AddSongScreenState();
}

class _AddSongScreenState extends State<AddSongScreen> {
  final _titleCtrl = TextEditingController();
  final _artistCtrl = TextEditingController();
  final _urlCtrl = TextEditingController();
  bool _isLocal = false;
  String? _pickedPath;

  // 🎵 Default Emotion
  String _selectedEmotion = "happy";

  // -------------------------------------------------------
  // PICK LOCAL FILE
  // -------------------------------------------------------
  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['mp3', 'wav', 'm4a', 'aac', 'ogg'],
    );

    if (result != null && result.files.single.path != null) {
      setState(() {
        _pickedPath = result.files.single.path!.trim();
        _urlCtrl.text = _pickedPath!;
        _isLocal = true;
      });
    }
  }

  // -------------------------------------------------------
  // EMOTION NORMALIZER (extra moods mapped to valid 4 moods)
  // -------------------------------------------------------
  String normalizeEmotion(String e) {
    switch (e) {
      case "angry":
        return "neutral"; // playlist me exist nahi hoga otherwise
      case "surprised":
        return "happy"; // best match
      default:
        return e;
    }
  }

  // -------------------------------------------------------
  // SAVE SONG
  // -------------------------------------------------------
  Future<void> _save() async {
    final title = _titleCtrl.text.trim();
    final artist = _artistCtrl.text.trim().isEmpty ? "Unknown" : _artistCtrl.text.trim();
    final url = _urlCtrl.text.trim();

    if (title.isEmpty || url.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Title and URL/path required')),
      );
      return;
    }

    final emotionFinal = normalizeEmotion(_selectedEmotion);

    final song = {
      'title': title,
      'artist': artist,
      'url': url,
      'is_local': _isLocal ? 1 : 0,
      'emotion': emotionFinal,
      'isFav': 0, // ❤️ default not favorite
    };

    await DatabaseHelper().insertSong(song);
    Navigator.of(context).pop(true);
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _artistCtrl.dispose();
    _urlCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Song')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _titleCtrl,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            const SizedBox(height: 8),

            TextField(
              controller: _artistCtrl,
              decoration: const InputDecoration(labelText: 'Artist'),
            ),
            const SizedBox(height: 8),

            TextField(
              controller: _urlCtrl,
              decoration: const InputDecoration(
                labelText: 'MP3 URL or local path',
                hintText: 'http://... or /storage/emulated/0/Music/song.mp3',
              ),
            ),

            const SizedBox(height: 12),

            const Text("Select Mood Emotion:", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(12),
              ),
              child: DropdownButton<String>(
                value: _selectedEmotion,
                underline: const SizedBox(),
                isExpanded: true,
                items: const [
                  DropdownMenuItem(value: "happy", child: Text("😊 Happy")),
                  DropdownMenuItem(value: "sad", child: Text("😢 Sad")),
                  DropdownMenuItem(value: "angry", child: Text("😡 Angry")),
                  DropdownMenuItem(value: "calm", child: Text("😌 Calm")),
                  DropdownMenuItem(value: "surprised", child: Text("😲 Surprised")),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _selectedEmotion = v);
                },
              ),
            ),

            const SizedBox(height: 18),

            Row(
              children: [
                ElevatedButton.icon(
                  icon: const Icon(Icons.folder_open),
                  label: const Text('Pick Local File'),
                  onPressed: _pickFile,
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  icon: const Icon(Icons.save),
                  label: const Text('Save'),
                  onPressed: _save,
                ),
              ],
            ),

            const SizedBox(height: 10),
            if (_pickedPath != null)
              Text('Picked: $_pickedPath'),
          ],
        ),
      ),
    );
  }
}
