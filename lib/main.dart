import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/navidrome_api.dart';
import 'services/audio_player_service.dart';
import 'screens/library_screen.dart';
import 'screens/settings_screen.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _checkingConfig = true;
  bool _hasConfig = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final api = NavidromeApi();
    final hasConfig = await api.loadSavedConfig();
    if (mounted) {
      setState(() {
        _hasConfig = hasConfig;
        _checkingConfig = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AudioPlayerService()),
      ],
      child: MaterialApp(
        title: 'Kaiyak Music',
        theme: AppTheme.darkTheme,
        debugShowCheckedModeBanner: false,
        home: _checkingConfig
            ? const Scaffold(
                backgroundColor: AppTheme.bgDark,
                body: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('🎵', style: TextStyle(fontSize: 64)),
                      SizedBox(height: 16),
                      Text('Kaiyak Music', style: TextStyle(color: AppTheme.gold, fontSize: 24, fontWeight: FontWeight.bold)),
                      SizedBox(height: 16),
                      CircularProgressIndicator(color: AppTheme.gold),
                    ],
                  ),
                ),
              )
            : _hasConfig
                ? const LibraryScreen()
                : const SettingsScreen(),
      ),
    );
  }
}
