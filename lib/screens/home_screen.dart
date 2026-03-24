import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../audio/audio_service.dart';
import 'playlist_screen.dart';
import 'camera_screen.dart';
import 'settings_screen.dart';
import 'music_player_screen.dart';

class HomeScreen extends StatefulWidget {
  final String? userName;
  final String userEmail;

  const HomeScreen({
    super.key,
    required this.userName,
    required this.userEmail,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _feedbackShown = false;
  final TextEditingController _feedbackController = TextEditingController();
  double _rating = 0;

  final AudioService _audioService = AudioService();

  @override
  void initState() {
    super.initState();
    _restoreFeedbackState();
  }

  Future<void> _restoreFeedbackState() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _feedbackShown = prefs.getBool("feedback_shown") ?? false;
    });
  }

  Future<void> _persistFeedbackShown() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool("feedback_shown", true);
  }

  String _timeGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return "Good Morning";
    if (hour < 17) return "Good Afternoon";
    return "Good Evening";
  }

  Future<void> _showFeedbackDialog() async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            "⭐ We value your feedback",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RatingBar.builder(
                allowHalfRating: true,
                minRating: 1,
                itemCount: 5,
                itemSize: 32,
                itemBuilder: (_, __) =>
                    const Icon(Icons.star, color: Colors.amber),
                onRatingUpdate: (rating) => _rating = rating,
              ),
              const SizedBox(height: 15),
              TextField(
                controller: _feedbackController,
                maxLines: 2,
                decoration: InputDecoration(
                  hintText: "Your feedback...",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                _persistFeedbackShown();
                Navigator.pop(context);
              },
              child: const Text("Submit"),
            )
          ],
        );
      },
    );
  }

  Future<bool> _onWillPop() async {
    final isFirstRoute = ModalRoute.of(context)?.isFirst ?? false;

    if (isFirstRoute && !_feedbackShown) {
      await _showFeedbackDialog();
      setState(() => _feedbackShown = true);
      return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).textTheme.bodyLarge?.color;
    final subtitleColor =
        Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7);

    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,

        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: const Text(
            "Emotion Music App",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ),

        body: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "${_timeGreeting()}, ${widget.userName ?? ''}",
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      "Enjoy your music your way 🎧",
                      style: TextStyle(color: subtitleColor),
                    ),
                    const SizedBox(height: 30),

                    _homeCard(
                      icon: Icons.library_music,
                      title: "View Playlist",
                      subtitle: "Browse all songs",
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const PlaylistScreen(),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 16),

                    _homeCard(
                      icon: Icons.favorite,
                      title: "Favourite Songs",
                      subtitle: "Your liked music collection",
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                const PlaylistScreen(isFavorite: true),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 16),

                    _homeCard(
                      icon: Icons.camera_alt,
                      title: "Detect Emotion",
                      subtitle: "Capture mood & play music",
                      onTap: () async {
                        // Navigate to camera screen and wait for emotion result
                        final String? detectedEmotion = await Navigator.push<String>(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const CameraScreen(),
                          ),
                        );

                        // If emotion was detected, navigate to playlist with that emotion
                        if (detectedEmotion != null && mounted) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => PlaylistScreen(emotion: detectedEmotion),
                            ),
                          );
                        }
                      },
                    ),

                    const SizedBox(height: 16),

                    _homeCard(
                      icon: Icons.settings,
                      title: "Settings",
                      subtitle: "App preferences",
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const SettingsScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),

            // 🎵 MINI PLAYER
            ValueListenableBuilder<int>(
              valueListenable: _audioService.currentIndexNotifier,
              builder: (_, index, __) {
                if (index == -1) return const SizedBox();

                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MusicPlayerScreen(
                          playlist: _audioService.currentPlaylist,
                          initialIndex: index,
                        ),
                      ),
                    );
                  },
                  child: Container(
                    height: 70,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      boxShadow: const [
                        BoxShadow(
                          blurRadius: 6,
                          offset: Offset(0, -2),
                          color: Colors.black12,
                        )
                      ],
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.music_note_rounded),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _audioService.currentTitle ?? "",
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                              Text(
                                _audioService.currentArtist ?? "",
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(color: subtitleColor),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: Icon(
                            _audioService.player.playing
                                ? Icons.pause
                                : Icons.play_arrow,
                          ),
                          onPressed: () {
                            _audioService.player.playing
                                ? _audioService.pause()
                                : _audioService.play();
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _homeCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    final subtitleColor =
        Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7);

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor:
                    Theme.of(context).colorScheme.primary.withOpacity(0.1),
                child: Icon(
                  icon,
                  size: 28,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(width: 20),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(color: subtitleColor),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }
}
