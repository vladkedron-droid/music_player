import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../services/navidrome_api.dart';
import '../services/audio_player_service.dart';
import '../theme/app_theme.dart';

class AlbumScreen extends StatefulWidget {
  final Album album;
  const AlbumScreen({super.key, required this.album});

  @override
  State<AlbumScreen> createState() => _AlbumScreenState();
}

class _AlbumScreenState extends State<AlbumScreen> {
  final NavidromeApi _api = NavidromeApi();
  Album? _album;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadAlbum();
  }

  Future<void> _loadAlbum() async {
    final full = await _api.getAlbum(widget.album.id);
    if (mounted) {
      setState(() {
        _album = full ?? widget.album;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final album = _album ?? widget.album;

    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      appBar: AppBar(
        title: Text(album.name),
        backgroundColor: AppTheme.bgDark,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.gold))
          : Column(
              children: [
                // Album header
                Container(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          color: AppTheme.cardDark,
                        ),
                        child: album.coverArt != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: Image.network(
                                  _api.getCoverArtUrl(album.coverArt!),
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => const Icon(Icons.album, size: 48, color: AppTheme.textSecondary),
                                ),
                              )
                            : const Icon(Icons.album, size: 48, color: AppTheme.textSecondary),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(album.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
                            const SizedBox(height: 4),
                            Text(album.artist, style: const TextStyle(color: AppTheme.gold, fontSize: 14)),
                            const SizedBox(height: 4),
                            Text('${album.songCount} songs · ${album.durationFormatted}', style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                            const SizedBox(height: 10),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  if (album.songs.isNotEmpty) {
                                    context.read<AudioPlayerService>().playAlbum(album.songs);
                                  }
                                },
                                icon: const Icon(Icons.play_arrow),
                                label: const Text('Play All'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.gold,
                                  foregroundColor: AppTheme.bgDark,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                // Song list
                Expanded(
                  child: album.songs.isEmpty
                      ? const Center(child: Text('No songs', style: TextStyle(color: AppTheme.textSecondary)))
                      : ListView.builder(
                          itemCount: album.songs.length,
                          itemBuilder: (context, index) {
                            final song = album.songs[index];
                            return _SongTile(
                              song: song,
                              index: index,
                              onTap: () => context.read<AudioPlayerService>().playAlbum(album.songs, startIndex: index),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}

class _SongTile extends StatelessWidget {
  final Song song;
  final int index;
  final VoidCallback onTap;

  const _SongTile({required this.song, required this.index, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final player = context.watch<AudioPlayerService>();
    final isCurrent = player.currentSong?.id == song.id;

    return ListTile(
      leading: Text(
        '${index + 1}',
        style: TextStyle(
          color: isCurrent ? AppTheme.gold : AppTheme.textSecondary,
          fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      title: Text(
        song.title,
        style: TextStyle(
          color: isCurrent ? AppTheme.gold : AppTheme.textPrimary,
          fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      subtitle: song.artist != '-'
          ? Text(song.artist, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11))
          : null,
      trailing: Text(
        song.durationFormatted,
        style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
      ),
      onTap: onTap,
    );
  }
}
