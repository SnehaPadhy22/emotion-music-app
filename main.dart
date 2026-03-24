import 'package:flutter/material.dart';
import 'package:just_audio_background/just_audio_background.dart';

// Screen imports
import 'screens/welcome_screen.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/home_screen.dart';
import 'screens/camera_screen.dart';
import 'screens/playlist_screen.dart';
import 'screens/music_player_screen.dart';
import 'screens/change_password_screen.dart'; // ✅ added so settings can open it
import 'auth_database.dart'; // ✅ DB access for session handling if needed

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.sneha.moodmusic.audio',
    androidNotificationChannelName: 'MoodMusic Playback Controls',
    androidNotificationIcon: 'mipmap/ic_launcher',
    androidShowNotificationBadge: true,
    androidNotificationOngoing: true,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MoodMusic',
      debugShowCheckedModeBanner: false,
      initialRoute: '/',

      routes: {
        '/': (context) => const WelcomePage(),
        '/login': (context) => const LoginScreen(),
        '/signup': (context) => const SignupScreen(),
        '/home': (context) => const HomeScreen(
              userName: "",
              userEmail: "",
            ), // ⚠ Dummy default needed for const
        '/camera': (context) => const CameraScreen(),
        '/playlist': (context) => const PlaylistScreen(),
        '/player': (context) => const MusicPlayerScreen(
              title: "",
              artist: "",
              url: "",
              playlist: [],
              initialIndex: 0,
            ), // ✅ Route added but without breaking constructor
        '/change-password': (context) => const ChangePasswordScreen(userEmail: ""),
      },

      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      themeMode: ThemeMode.light,
    );
  }
}
