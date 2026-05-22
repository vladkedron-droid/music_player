import 'package:flutter/material.dart';
import '../services/navidrome_api.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _urlController = TextEditingController();
  final _userController = TextEditingController();
  final _passController = TextEditingController();
  final NavidromeApi _api = NavidromeApi();
  bool _saving = false;
  String? _status;

  @override
  void initState() {
    super.initState();
    _urlController.text = _api.baseUrl;
    _userController.text = _api.username;
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _status = null;
    });

    final ok = await _api.configure(
      _urlController.text.trim(),
      _userController.text.trim(),
      _passController.text,
    );

    if (mounted) {
      setState(() {
        _saving = false;
        _status = ok ? '✅ Connected!' : '❌ Connection failed';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: AppTheme.bgDark,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Server Connection', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
            const SizedBox(height: 16),

            TextField(
              controller: _urlController,
              decoration: const InputDecoration(
                labelText: 'Server URL',
                hintText: 'https://your-server.trycloudflare.com',
                labelStyle: TextStyle(color: AppTheme.textSecondary),
              ),
              style: const TextStyle(color: AppTheme.textPrimary),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _userController,
              decoration: const InputDecoration(
                labelText: 'Username',
                labelStyle: TextStyle(color: AppTheme.textSecondary),
              ),
              style: const TextStyle(color: AppTheme.textPrimary),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _passController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Password',
                hintText: 'Enter password',
                labelStyle: TextStyle(color: AppTheme.textSecondary),
                hintStyle: TextStyle(color: AppTheme.textSecondary),
              ),
              style: const TextStyle(color: AppTheme.textPrimary),
              onSubmitted: (_) => _save(),
            ),
            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saving ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.gold,
                  foregroundColor: AppTheme.bgDark,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(_saving ? 'Connecting...' : 'Connect'),
              ),
            ),

            if (_status != null) ...[
              const SizedBox(height: 12),
              Text(_status!, style: TextStyle(
                color: _status!.startsWith('✅') ? AppTheme.green : AppTheme.red,
                fontSize: 14,
              )),
            ],

            const Spacer(),

            // Info
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.cardDark,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.borderDark),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Connected to:', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                  SizedBox(height: 4),
                  Text('Navidrome (Subsonic API)', style: TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold)),
                  SizedBox(height: 8),
                  Text('• Stream your music library', style: TextStyle(color: AppTheme.textSecondary, fontSize: 11)),
                  Text('• No songs stored on phone', style: TextStyle(color: AppTheme.textSecondary, fontSize: 11)),
                  Text('• Works over WiFi or mobile data', style: TextStyle(color: AppTheme.textSecondary, fontSize: 11)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _urlController.dispose();
    _userController.dispose();
    _passController.dispose();
    super.dispose();
  }
}
