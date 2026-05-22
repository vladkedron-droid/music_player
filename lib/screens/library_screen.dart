import 'package:flutter/material.dart';
import '../services/navidrome_api.dart';
import '../services/audio_player_service.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import 'album_screen.dart';
import 'now_playing_screen.dart';
import 'search_screen.dart';
import 'settings_screen.dart';
import 'package:provider/provider.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final NavidromeApi _api = NavidromeApi();
  List<Album> _albums = [];
  List<Artist> _artists = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    final albums = await _api.getAlbums();
    final artists = await _api.getArtists();
    if (mounted) {
      setState(() {
        _albums = albums;
        _artists = artists;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      appBar: AppBar(
        title: const Text('🎵 Music Library'),
        backgroundColor: AppTheme.bgDark,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, color: AppTheme.textSecondary),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())),
          ),
          IconButton(
            icon: const Icon(Icons.search, color: AppTheme.textSecondary),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SearchScreen())),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppTheme.gold,
          labelColor: AppTheme.gold,
          unselectedLabelColor: AppTheme.textSecondary,
          tabs: const [
            Tab(text: 'Albums'),
            Tab(text: 'Artists'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildAlbumList(),
          _buildArtistList(),
        ],
      ),
      bottomNavigationBar: const _NowPlayingBar(),
    );
  }

  Widget _buildAlbumList() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator(color: AppTheme.gold));
    }
    if (_albums.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('📀', style: TextStyle(fontSize: 64)),
            const SizedBox(height: 16),
            const Text('No albums found', style: TextStyle(color: AppTheme.textSecondary)),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _loadData,
              child: const Text('🔄 Refresh', style: TextStyle(color: AppTheme.gold)),
            ),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _loadData,
      color: AppTheme.gold,
      child: GridView.builder(
        padding: const EdgeInsets.all(12),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.85,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
        ),
        itemCount: _albums.length,
        itemBuilder: (context, index) {
          final album = _albums[index];
          return _AlbumCard(
            album: album,
            api: _api,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => AlbumScreen(album: album)),
            ),
          );
        },
      ),
    );
  }

  Widget _buildArtistList() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator(color: AppTheme.gold));
    }
    if (_artists.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('🎤', style: TextStyle(fontSize: 64)),
            const SizedBox(height: 16),
            const Text('No artists found', style: TextStyle(color: AppTheme.textSecondary)),
            TextButton(
              onPressed: _loadData,
              child: const Text('🔄 Refresh', style: TextStyle(color: AppTheme.gold)),
            ),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _loadData,
      color: AppTheme.gold,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _artists.length,
        itemBuilder: (context, index) {
          final artist = _artists[index];
          return ListTile(
            leading: CircleAvatar(
              backgroundColor: AppTheme.cardDark,
              child: Text(artist.name.isNotEmpty ? artist.name[0].toUpperCase() : '?',
                  style: const TextStyle(color: AppTheme.gold)),
            ),
            title: Text(artist.name, style: const TextStyle(color: AppTheme.textPrimary)),
            subtitle: Text('${artist.albumCount} albums', style: const TextStyle(color: AppTheme.textSecondary)),
            trailing: const Icon(Icons.chevron_right, color: AppTheme.textSecondary),
            onTap: () async {
              final albums = await _api.getArtistAlbums(artist.id);
              if (mounted && albums.isNotEmpty) {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => AlbumScreen(album: albums.first)),
                );
              }
            },
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}

class _AlbumCard extends StatelessWidget {
  final Album album;
  final NavidromeApi api;
  final VoidCallback onTap;

  const _AlbumCard({required this.album, required this.api, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
                  color: AppTheme.cardDark,
                ),
                child: album.coverArt != null
                    ? ClipRRect(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
                        child: Image.network(
                          api.getCoverArtUrl(album.coverArt!),
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Center(
                            child: Icon(Icons.music_note, size: 48, color: AppTheme.textSecondary),
                          ),
                        ),
                      )
                    : const Center(
                        child: Icon(Icons.album, size: 48, color: AppTheme.textSecondary),
                      ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    album.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    album.artist,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NowPlayingBar extends StatelessWidget {
  const _NowPlayingBar();

  @override
  Widget build(BuildContext context) {
    return Consumer<AudioPlayerService>(
      builder: (context, player, _) {
        if (player.currentSong == null) return const SizedBox.shrink();
        return GestureDetector(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NowPlayingScreen())),
          child: Container(
            height: 64,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: const BoxDecoration(
              color: AppTheme.cardDark,
              border: Border(top: BorderSide(color: AppTheme.borderDark)),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: AppTheme.borderDark,
                  ),
                  child: const Icon(Icons.music_note, color: AppTheme.gold),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        player.currentSong!.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                      Text(
                        player.currentSong!.artist,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(
                    player.isPlaying ? Icons.pause : Icons.play_arrow,
                    color: AppTheme.gold,
                  ),
                  onPressed: () => player.togglePlay(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
