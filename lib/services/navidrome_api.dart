import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';

class NavidromeApi {
  String _baseUrl = '';
  String _username = '';
  String _password = '';
  String _client = 'kaiyak-music';

  static final NavidromeApi _instance = NavidromeApi._();
  factory NavidromeApi() => _instance;
  NavidromeApi._();

  bool get isConfigured => _baseUrl.isNotEmpty;

  String get baseUrl => _baseUrl;
  String get username => _username;

  String _getAuthParams() {
    final pwdHex = _password;
    return 'u=${Uri.encodeComponent(_username)}&p=${Uri.encodeComponent(pwdHex)}&c=$_client&f=json&v=1.16.1';
  }

  String _apiUrl(String endpoint) {
    return '$_baseUrl/rest/$endpoint.view?${_getAuthParams()}';
  }

  String getStreamUrl(String songId) {
    return '$_baseUrl/rest/stream.view?id=$songId&${_getAuthParams()}';
  }

  String getCoverArtUrl(String coverArtId) {
    return '$_baseUrl/rest/getCoverArt.view?id=$coverArtId&${_getAuthParams()}';
  }

  Future<bool> configure(String baseUrl, String username, String password) async {
    _baseUrl = baseUrl.replaceAll(RegExp(r'/+$'), '');
    _username = username;
    _password = password;

    try {
      final response = await http.get(
        Uri.parse(_apiUrl('ping')),
      ).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('server_url', _baseUrl);
        await prefs.setString('username', _username);
        await prefs.setString('password', _password);
        return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> loadSavedConfig() async {
    final prefs = await SharedPreferences.getInstance();
    _baseUrl = prefs.getString('server_url') ?? '';
    _username = prefs.getString('username') ?? '';
    _password = prefs.getString('password') ?? '';
    return _baseUrl.isNotEmpty;
  }

  Future<List<Album>> getAlbums({int size = 50, int offset = 0}) async {
    try {
      final url = '${_apiUrl('getAlbumList2')}'
          '&type=newest&size=$size&offset=$offset';
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final list = data['subsonic-response']['albumList2']['album'] as List?;
        if (list != null) {
          return list.map((j) => Album.fromJson(j)).toList();
        }
      }
    } catch (_) {}
    return [];
  }

  Future<List<Artist>> getArtists() async {
    try {
      final url = _apiUrl('getArtists');
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final indexes = data['subsonic-response']['artists']['index'] as List?;
        if (indexes != null) {
          final artists = <Artist>[];
          for (final index in indexes) {
            final list = index['artist'] as List?;
            if (list != null) {
              for (final a in list) {
                artists.add(Artist.fromJson(a));
              }
            }
          }
          return artists;
        }
      }
    } catch (_) {}
    return [];
  }

  Future<Album?> getAlbum(String id) async {
    try {
      final url = '${_apiUrl('getAlbum')}&id=$id';
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final album = data['subsonic-response']['album'];
        if (album != null) {
          return Album.fromJson(album);
        }
      }
    } catch (_) {}
    return null;
  }

  Future<List<Album>> getArtistAlbums(String artistId) async {
    try {
      final url = '${_apiUrl('getArtist')}&id=$artistId';
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final list = data['subsonic-response']['artist']['album'] as List?;
        if (list != null) {
          return list.map((j) => Album.fromJson(j)).toList();
        }
      }
    } catch (_) {}
    return [];
  }

  Future<List<Song>> search(String query, {int count = 30}) async {
    if (query.isEmpty) return [];
    try {
      final url = '${_apiUrl('search3')}&query=${Uri.encodeComponent(query)}&songCount=$count';
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final list = data['subsonic-response']['searchResult3']['song'] as List?;
        if (list != null) {
          return list.map((j) => Song.fromJson(j)).toList();
        }
      }
    } catch (_) {}
    return [];
  }

  Future<List<Song>> getRandomSongs({int size = 20}) async {
    try {
      final url = '${_apiUrl('getRandomSongs')}&size=$size';
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final list = data['subsonic-response']['randomSongs']['song'] as List?;
        if (list != null) {
          return list.map((j) => Song.fromJson(j)).toList();
        }
      }
    } catch (_) {}
    return [];
  }
}
