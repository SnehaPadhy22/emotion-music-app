import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'login_screen.dart';
import 'change_password_screen.dart';
import 'about_us_screen.dart';
import '../theme/theme_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _autoEmotionDetection = true;
  String _selectedGenre = 'Pop';

  Future<void> _logout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool("logged_in", false);

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  void _openPrivacyPolicy(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Privacy Policy'),
        content: const Text(
          'Your data is used only for emotion-based music recommendations.\n\n'
          'We respect your privacy and do not share your information with third parties.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _openAboutUs(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AboutUsScreen()),
    );
  }

  void _openChangePassword(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString("email") ?? "";

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChangePasswordScreen(userEmail: email),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = context.watch<ThemeProvider>().themeMode == ThemeMode.dark;
    final sectionColor =
        theme.textTheme.bodyMedium?.color?.withOpacity(0.6);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Settings'),
      ),

      body: ListView(
        children: [
          _buildSectionTitle("Account", sectionColor),

          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text("About Us"),
            onTap: () => _openAboutUs(context),
          ),

          ListTile(
            leading: const Icon(Icons.password),
            title: const Text("Change Password"),
            onTap: () => _openChangePassword(context),
          ),

          ListTile(
            leading: const Icon(Icons.logout, color: Colors.redAccent),
            title: const Text("Logout"),
            onTap: () => _logout(context),
          ),

          const Divider(),

          _buildSectionTitle("Music Preferences", sectionColor),

          ListTile(
            leading: const Icon(Icons.music_note_outlined),
            title: const Text("Preferred Genre"),
            trailing: DropdownButton<String>(
              value: _selectedGenre,
              underline: const SizedBox(),
              items: ['Pop', 'Rock', 'Calm', 'Sad', 'Romantic']
                  .map(
                    (genre) => DropdownMenuItem(
                      value: genre,
                      child: Text(genre),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                setState(() {
                  _selectedGenre = value!;
                });
              },
            ),
          ),

          SwitchListTile(
            secondary: const Icon(Icons.camera_alt_outlined),
            title: const Text("Auto Emotion Detection"),
            value: _autoEmotionDetection,
            onChanged: (value) {
              setState(() {
                _autoEmotionDetection = value;
              });
            },
          ),

          const Divider(),

          _buildSectionTitle("Appearance", sectionColor),

          // 🌙 DARK MODE SWITCH
          SwitchListTile(
            secondary: const Icon(Icons.dark_mode_outlined),
            title: const Text("Dark Mode"),
            value: isDark,
            onChanged: (value) {
              context.read<ThemeProvider>().toggleTheme(value);
            },
          ),

          const Divider(),

          _buildSectionTitle("Information", sectionColor),

          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: const Text("Privacy Policy"),
            onTap: () => _openPrivacyPolicy(context),
          ),

          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, Color? color) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Text(
        title,
        style: TextStyle(
          color: color,
          fontSize: 15,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
