import 'package:flutter/material.dart';

class AboutUsScreen extends StatelessWidget {
  const AboutUsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // Dark background
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text(
          'About Us',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text(
                "🎶 Emotion-Based Music Player",
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.deepPurpleAccent,
                ),
              ),
              SizedBox(height: 20),

              Text(
                "The Emotion-Based Music Player is an intelligent mobile application "
                "designed to detect a user's facial emotion through the device camera "
                "and recommend songs that align with the detected mood. "
                "It aims to make music listening more personal, emotional, and engaging.",
                style: TextStyle(
                  fontSize: 16,
                  height: 1.5,
                  color: Colors.white70,
                ),
              ),
              SizedBox(height: 20),

              Text(
                "✨ Key Features:",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 10),
              Text(
                "• Real-time emotion detection using camera input\n"
                "• Automatic song recommendation based on emotion\n"
                "• Option to manually browse or create playlists\n"
                "• SQLite database for offline playlist management\n"
                "• Clean and minimal user interface for smooth navigation",
                style: TextStyle(
                  fontSize: 15,
                  height: 1.4,
                  color: Colors.white70,
                ),
              ),
              SizedBox(height: 20),

              Text(
                "🧠 Technologies Used:",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 10),
              Text(
                "• Flutter for cross-platform mobile app development\n"
                "• Python (FastAPI) backend for emotion analysis\n"
                "• Machine Learning model for emotion recognition\n"
                "• SQLite database for storing user data and playlists",
                style: TextStyle(
                  fontSize: 15,
                  height: 1.4,
                  color: Colors.white70,
                ),
              ),
              SizedBox(height: 20),

              Text(
                "🚀 Vision and Future Scope:",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 10),
              Text(
                "In the future, this project can be extended by integrating cloud-based "
                "music APIs such as Spotify or YouTube Music to automatically stream songs "
                "matching the user's emotions. Additionally, emotion tracking history and "
                "personalized AI recommendations can enhance the user experience further.",
                style: TextStyle(
                  fontSize: 15,
                  height: 1.4,
                  color: Colors.white70,
                ),
              ),
              SizedBox(height: 20),

              Text(
                "👩‍💻 Developed By:",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 10),
              Text(
                "Sneha Padhy\n"
                "BSc – Information Technology\n"
                "Project Submission: 2026",
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.white70,
                ),
              ),
              SizedBox(height: 30),

              Center(
                child: Text(
                  "© 2025 Emotion-Based Music Player | All Rights Reserved",
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}