import 'dart:convert';

class Song {
  final String id;
  final String title;
  final String artist;
  final String album;
  final String? artistId;
  final String? albumId;
  final String? coverArt;
  final int duration;
  final int track;
  final String? path;

  Song({
    required this.id,
    required this.title,
    this.artist = 'Unknown',
    this.album = 'Unknown',
    this.artistId,
    this.albumId,
    this.coverArt,
    this.duration = 0,
    this.track = 0,
    this.path,
  });

  factory Song.fromJson(Map<String, dynamic> json) {
    return Song(
      id: json['id'] ?? '',
      title: json['title'] ?? json['Title'] ?? '',
      artist: json['artist'] ?? json['Artist'] ?? 'Unknown',
      album: json['album'] ?? json['Album'] ?? 'Unknown',
      artistId: json['artistId'],
      albumId: json['albumId'],
      coverArt: json['coverArt'],
      duration: json['duration'] ?? 0,
      track: json['track'] ?? 0,
      path: json['path'],
    );
  }

  String get durationFormatted {
    final min = duration ~/ 60;
    final sec = duration % 60;
    return '${min.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}';
  }
}

class Album {
  final String id;
  final String name;
  final String artist;
  final String? artistId;
  final String? coverArt;
  final int songCount;
  final int duration;
  final int year;
  final String? created;
  List<Song> songs;

  Album({
    required this.id,
    required this.name,
    this.artist = 'Unknown',
    this.artistId,
    this.coverArt,
    this.songCount = 0,
    this.duration = 0,
    this.year = 0,
    this.created,
    this.songs = const [],
  });

  factory Album.fromJson(Map<String, dynamic> json) {
    final songList = <Song>[];
    if (json['song'] != null) {
      final songsJson = json['song'] as List;
      for (final s in songsJson) {
        songList.add(Song.fromJson(s));
      }
    }

    return Album(
      id: json['id'] ?? '',
      name: json['name'] ?? json['Name'] ?? json['title'] ?? '',
      artist: json['artist'] ?? json['Artist'] ?? 'Unknown',
      artistId: json['artistId'],
      coverArt: json['coverArt'],
      songCount: json['songCount'] ?? json['SongCount'] ?? songList.length,
      duration: json['duration'] ?? 0,
      year: json['year'] ?? json['Year'] ?? 0,
      created: json['created'],
      songs: songList,
    );
  }

  String get durationFormatted {
    final min = duration ~/ 60;
    final sec = duration % 60;
    return '${min}h ${sec}m';
  }
}

class Artist {
  final String id;
  final String name;
  final int albumCount;
  final String? coverArt;

  Artist({
    required this.id,
    required this.name,
    this.albumCount = 0,
    this.coverArt,
  });

  factory Artist.fromJson(Map<String, dynamic> json) {
    return Artist(
      id: json['id'] ?? '',
      name: json['name'] ?? json['Name'] ?? '',
      albumCount: json['albumCount'] ?? 0,
      coverArt: json['coverArt'],
    );
  }
}
