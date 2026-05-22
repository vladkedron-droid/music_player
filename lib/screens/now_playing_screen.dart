import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/audio_player_service.dart';
import '../theme/app_theme.dart';

class NowPlayingScreen extends StatelessWidget {
  const NowPlayingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AudioPlayerService>(
      builder: (context, player, _) {
        final song = player.currentSong;
        if (song == null) {
          return Scaffold(
            backgroundColor: AppTheme.bgDark,
            appBar: AppBar(title: const Text('Now Playing'), backgroundColor: AppTheme.bgDark),
            body: const Center(child: Text('No song playing', style: TextStyle(color: AppTheme.textSecondary))),
          );
        }

        final pos = player.position;
        final dur = player.duration;
        final sliderValue = dur.inMilliseconds > 0
            ? (pos.inMilliseconds / dur.inMilliseconds).toDouble()
            : 0.0;

        return Scaffold(
          backgroundColor: AppTheme.bgDark,
          appBar: AppBar(
            title: const Text('Now Playing'),
            backgroundColor: AppTheme.bgDark,
          ),
          body: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Album art placeholder
                Container(
                  width: 280,
                  height: 280,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: AppTheme.cardDark,
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.gold.withValues(alpha: 0.1),
                        blurRadius: 30,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Icon(Icons.music_note, size: 80, color: AppTheme.gold),
                  ),
                ),
                const SizedBox(height: 40),

                // Song info
                Text(
                  song.title,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Text(
                  song.artist,
                  style: const TextStyle(fontSize: 16, color: AppTheme.gold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  song.album,
                  style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),

                // Progress slider
                SliderTheme(
                  data: SliderThemeData(
                    activeTrackColor: AppTheme.gold,
                    inactiveTrackColor: AppTheme.borderDark,
                    thumbColor: AppTheme.gold,
                    overlayColor: AppTheme.gold.withValues(alpha: 0.2),
                  ),
                  child: Slider(
                    value: sliderValue.clamp(0.0, 1.0),
                    onChanged: (value) {
                      final newPos = Duration(milliseconds: (dur.inMilliseconds * value).toInt());
                      player.seek(newPos);
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${pos.inMinutes.toString().padLeft(2, '0')}:${(pos.inSeconds % 60).toString().padLeft(2, '0')}',
                        style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                      ),
                      Text(
                        '${dur.inMinutes.toString().padLeft(2, '0')}:${(dur.inSeconds % 60).toString().padLeft(2, '0')}',
                        style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Controls
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: Icon(
                        player.isShuffled ? Icons.shuffle_on : Icons.shuffle,
                        color: player.isShuffled ? AppTheme.gold : AppTheme.textSecondary,
                        size: 28,
                      ),
                      onPressed: () => player.shuffle(),
                    ),
                    const SizedBox(width: 20),
                    IconButton(
                      icon: const Icon(Icons.skip_previous, color: AppTheme.textPrimary, size: 36),
                      onPressed: () => player.previous(),
                    ),
                    const SizedBox(width: 20),
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppTheme.gold,
                      ),
                      child: IconButton(
                        icon: Icon(
                          player.isPlaying ? Icons.pause : Icons.play_arrow,
                          color: AppTheme.bgDark,
                          size: 36,
                        ),
                        onPressed: () => player.togglePlay(),
                        iconSize: 36,
                      ),
                    ),
                    const SizedBox(width: 20),
                    IconButton(
                      icon: const Icon(Icons.skip_next, color: AppTheme.textPrimary, size: 36),
                      onPressed: () => player.next(),
                    ),
                    const SizedBox(width: 20),
                    IconButton(
                      icon: Icon(
                        Icons.repeat,
                        color: player.isRepeating ? AppTheme.gold : AppTheme.textSecondary,
                        size: 28,
                      ),
                      onPressed: () => player.toggleRepeat(),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Queue
                if (player.queue.length > 1)
                  Text(
                    '${player.currentIndex + 1} of ${player.queue.length}',
                    style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
