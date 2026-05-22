import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../services/navidrome_api.dart';
import '../services/audio_player_service.dart';
import '../theme/app_theme.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final NavidromeApi _api = NavidromeApi();
  final TextEditingController _controller = TextEditingController();
  List<Song> _results = [];
  bool _searching = false;

  Future<void> _search(String query) async {
    if (query.isEmpty) {
      setState(() {
        _results = [];
        _searching = false;
      });
      return;
    }
    setState(() => _searching = true);
    final results = await _api.search(query);
    if (mounted) {
      setState(() {
        _results = results;
        _searching = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      appBar: AppBar(
        title: TextField(
          controller: _controller,
          autofocus: true,
          style: const TextStyle(color: AppTheme.textPrimary),
          decoration: InputDecoration(
            hintText: '🔍 Search songs, artists...',
            hintStyle: const TextStyle(color: AppTheme.textSecondary),
            border: InputBorder.none,
            suffixIcon: _controller.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear, color: AppTheme.textSecondary),
                    onPressed: () {
                      _controller.clear();
                      _search('');
                    },
                  )
                : null,
          ),
          onChanged: _search,
        ),
        backgroundColor: AppTheme.bgDark,
      ),
      body: _searching
          ? const Center(child: CircularProgressIndicator(color: AppTheme.gold))
          : _results.isEmpty
              ? Center(
                  child: Text(
                    _controller.text.isEmpty ? 'Start typing to search' : 'No results',
                    style: const TextStyle(color: AppTheme.textSecondary),
                  ),
                )
              : ListView.builder(
                  itemCount: _results.length,
                  itemBuilder: (context, index) {
                    final song = _results[index];
                    return ListTile(
                      leading: const Icon(Icons.music_note, color: AppTheme.gold),
                      title: Text(song.title, style: const TextStyle(color: AppTheme.textPrimary)),
                      subtitle: Text('${song.artist} · ${song.album}', style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11)),
                      trailing: Text(song.durationFormatted, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                      onTap: () => context.read<AudioPlayerService>().playSong(song),
                    );
                  },
                ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
