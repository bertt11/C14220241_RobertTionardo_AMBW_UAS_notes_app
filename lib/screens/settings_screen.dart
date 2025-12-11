// lib/screens/settings_screen.dart
import 'package:flutter/material.dart';
import '../services/storage_service.dart';

class SettingsScreen extends StatefulWidget {
  final ThemeMode currentMode;
  final Function(String) onModeChanged;

  const SettingsScreen({super.key, required this.currentMode, required this.onModeChanged});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _selected = 'system';
  bool _isDark = false;

  @override
  void initState() {
    super.initState();
    _selected = _modeToString(widget.currentMode);
    _isDark = (_selected == 'dark') || (widget.currentMode == ThemeMode.system && WidgetsBinding.instance.window.platformBrightness == Brightness.dark);
  }

  String _modeToString(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
      default:
        return 'system';
    }
  }

  Future<void> _setModeAndSave(String mode) async {
    setState(() {
      _selected = mode;
      _isDark = (mode == 'dark');
    });
    await StorageService.saveThemeMode(mode);
    widget.onModeChanged(mode);
  }

  void _onDropdownChanged(String? val) {
    if (val == null) return;
    _setModeAndSave(val);
  }

  void _onSwitchChanged(bool value) {
    // Quick toggle: if true -> dark, false -> light
    final newMode = value ? 'dark' : 'light';
    _setModeAndSave(newMode);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Theme Mode', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),

            Row(
              children: [
                const Expanded(child: Text('Pick mode (System/Light/Dark):')),
                DropdownButton<String>(
                  value: _selected,
                  items: const [
                    DropdownMenuItem(value: 'system', child: Text('System')),
                    DropdownMenuItem(value: 'light', child: Text('Light')),
                    DropdownMenuItem(value: 'dark', child: Text('Dark')),
                  ],
                  onChanged: _onDropdownChanged,
                ),
              ],
            ),

            const SizedBox(height: 20),

            SwitchListTile(
              title: const Text('Quick toggle Light / Dark'),
              subtitle: const Text('Geser untuk cepat beralih antara Light dan Dark mode'),
              value: _isDark,
              onChanged: (v) {
                _onSwitchChanged(v);
              },
            ),

            const SizedBox(height: 8),
            const Text(
              'Keterangan: Switch melakukan toggle cepat (meng-set Light atau Dark). ',
              style: TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
