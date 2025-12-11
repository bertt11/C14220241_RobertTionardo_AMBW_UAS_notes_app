// lib/main.dart
import 'package:flutter/material.dart';
import 'screens/notes_screen.dart';
import 'services/storage_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const NotesApp());
}

class NotesApp extends StatefulWidget {
  const NotesApp({super.key});

  @override
  State<NotesApp> createState() => _NotesAppState();
}

class _NotesAppState extends State<NotesApp> {
  ThemeMode _themeMode = ThemeMode.system;
  bool loadingTheme = true;

  @override
  void initState() {
    super.initState();
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final s = await StorageService.loadThemeMode();
    setState(() {
      _themeMode = _stringToMode(s);
      loadingTheme = false;
    });
  }

  ThemeMode _stringToMode(String s) {
    switch (s) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'system':
      default:
        return ThemeMode.system;
    }
  }

  void _onThemeChanged(String s) {
    setState(() {
      _themeMode = _stringToMode(s);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (loadingTheme) {
      return const MaterialApp(home: Scaffold(body: Center(child: CircularProgressIndicator())));
    }
    return MaterialApp(
      title: 'Notes App',
      theme: ThemeData.light().copyWith(
        appBarTheme: const AppBarTheme(centerTitle: false),
      ),
      darkTheme: ThemeData.dark().copyWith(
        appBarTheme: const AppBarTheme(centerTitle: false),
      ),
      themeMode: _themeMode,
      home: NotesScreen(currentThemeMode: _themeMode, onThemeChanged: (s) {
        StorageService.saveThemeMode(s);
        _onThemeChanged(s);
      }),
      debugShowCheckedModeBanner: false,
    );
  }
}
