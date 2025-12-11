// lib/screens/notes_screen.dart
import 'package:flutter/material.dart';
import '../models/note.dart';
import '../services/storage_service.dart';
import 'add_edit_note_screen.dart';
import 'settings_screen.dart';

class NotesScreen extends StatefulWidget {
  final ThemeMode currentThemeMode;
  final Function(String) onThemeChanged;

  const NotesScreen({super.key, required this.currentThemeMode, required this.onThemeChanged});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  List<Note> notes = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  Future<void> _loadNotes() async {
    setState(() => loading = true);
    notes = await StorageService.loadNotes();
    notes.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    setState(() => loading = false);
  }

  Future<void> _saveNotes() async {
    await StorageService.saveNotes(notes);
  }

  String _formatDate(DateTime dt) {
    String dd = dt.day.toString().padLeft(2, '0');
    String mm = dt.month.toString().padLeft(2, '0');
    String yyyy = dt.year.toString();
    String hh = dt.hour.toString().padLeft(2, '0');
    String min = dt.minute.toString().padLeft(2, '0');
    return '$dd/$mm/$yyyy $hh:$min';
  }

  void _addNote() async {
    final result = await Navigator.push<Note>(
      context,
      MaterialPageRoute(builder: (_) => const AddEditNoteScreen()),
    );
    if (!mounted) return;
    if (result != null) {
      notes.insert(0, result);
      await _saveNotes();
      setState(() {});
    }
  }

  void _editNote(int index) async {
    final note = notes[index];
    final result = await Navigator.push<Note>(
      context,
      MaterialPageRoute(builder: (_) => AddEditNoteScreen(note: note)),
    );
    if (!mounted) return;
    if (result != null) {
      notes[index] = result;
      await _saveNotes();
      setState(() {});
    }
  }

  void _deleteNote(int index) async {
    final removed = notes.removeAt(index);
    await _saveNotes();
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Deleted "${removed.title}"')),
    );
  }

  Widget _buildBubbleCard(BuildContext context, Note n, int index) {
  final theme = Theme.of(context);
  final brightness = theme.brightness;

  // Gradients for light & dark (choose palettes that keep good contrast)
  final gradientsLight = [
    LinearGradient(colors: [Colors.white, Colors.blue.shade50]),
    LinearGradient(colors: [Colors.white, Colors.pink.shade50]),
    LinearGradient(colors: [Colors.white, Colors.teal.shade50]),
    LinearGradient(colors: [Colors.white, Colors.orange.shade50]),
    LinearGradient(colors: [Colors.white, Colors.purple.shade50]),
  ];

  final gradientsDark = [
    LinearGradient(colors: [Colors.indigo.shade700, Colors.indigo.shade400]),
    LinearGradient(colors: [Colors.pink.shade700, Colors.pink.shade400]),
    LinearGradient(colors: [Colors.teal.shade700, Colors.teal.shade400]),
    LinearGradient(colors: [Colors.orange.shade700, Colors.orange.shade400]),
    LinearGradient(colors: [Colors.purple.shade700, Colors.purple.shade400]),
  ];

  final gradient = (brightness == Brightness.dark)
      ? gradientsDark[index % gradientsDark.length]
      : gradientsLight[index % gradientsLight.length];

  // Text color depends on brightness and gradient:
  final titleColor = (brightness == Brightness.dark) ? Colors.white : Colors.black87;
  final bodyColor = (brightness == Brightness.dark) ? Colors.white70 : Colors.black54;

  // Slight tilt/offset for 3D stack feel (based on index)
  final tilt = (index % 5) - 2; // -2..2
  final dx = tilt * 2.0;
  final dy = (index % 3) * 2.0;

  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    child: Transform(
      transform: Matrix4.identity()
        ..translate(dx, dy)
        ..rotateZ(tilt * 0.003),
      child: Stack(
        children: [
          // Soft shadow / floating effect
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(brightness == Brightness.dark ? 0.4 : 0.12),
                  blurRadius: 12,
                  offset: Offset(0, 8),
                ),
                BoxShadow(
                  color: Colors.black.withOpacity(brightness == Brightness.dark ? 0.2 : 0.06),
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
          ),

          // Main bubble card
          Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () {
                _editNote(index);
              },
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: gradient,
                  borderRadius: BorderRadius.circular(18),
                  // subtle inner glow for 3D feel
                  boxShadow: [
                    BoxShadow(
                      color: (brightness == Brightness.dark ? Colors.white : Colors.black).withOpacity(0.03),
                      blurRadius: 2,
                      offset: const Offset(-1, -1),
                      spreadRadius: 0.5,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    // Circular leading (could be initials)
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: (brightness == Brightness.dark)
                            ? Colors.white12
                            : Colors.black12,
                        border: Border.all(color: Colors.white24, width: 1),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        (n.title.isEmpty ? 'N' : n.title[0].toUpperCase()),
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: titleColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    // Title + preview + date
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            n.title.isEmpty ? '(No title)' : n.title,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: titleColor,
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            n.content.length > 120 ? '${n.content.substring(0, 120)}...' : n.content,
                            style: theme.textTheme.bodyMedium?.copyWith(color: bodyColor),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _formatDate(n.createdAt),
                            style: theme.textTheme.bodySmall?.copyWith(color: bodyColor),
                          ),
                        ],
                      ),
                    ),

                    // Delete button (clear visible)
                    const SizedBox(width: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: (brightness == Brightness.dark) ? Colors.white24 : Colors.black26,
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        color: (brightness == Brightness.dark) ? Colors.white : Colors.black,
                        tooltip: 'Delete',
                        onPressed: () {
                          // show confirmation dialog that adapts to theme
                          showDialog(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              backgroundColor: theme.dialogTheme.backgroundColor,
                              title: Text('Confirm Delete', style: theme.textTheme.titleMedium),
                              content: Text('Hapus note "${n.title}"?', style: theme.textTheme.bodyMedium),
                              actions: [
                                TextButton(onPressed: () => Navigator.of(ctx).pop(), child: Text('Batal', style: theme.textTheme.labelLarge)),
                                TextButton(
                                  onPressed: () {
                                    Navigator.of(ctx).pop();
                                    _deleteNote(index);
                                  },
                                  child: Text('Hapus', style: theme.textTheme.labelLarge?.copyWith(color: Colors.red)),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}


  @override
  Widget build(BuildContext context) {
    // Quick isDark for switch state
    final isDark = widget.currentThemeMode == ThemeMode.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notes'),
        actions: [
          // Quick toggle
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Row(
              children: [
                const Icon(Icons.light_mode, size: 18),
                Switch(
                  value: isDark,
                  onChanged: (value) async {
                    final mode = value ? 'dark' : 'light';
                    await StorageService.saveThemeMode(mode);
                    widget.onThemeChanged(mode);
                    if (!mounted) return;
                    setState(() {});
                  },
                ),
                const Icon(Icons.dark_mode, size: 18),
              ],
            ),
          ),

          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SettingsScreen(
                    currentMode: widget.currentThemeMode,
                    onModeChanged: widget.onThemeChanged,
                  ),
                ),
              );
              if (!mounted) return;
              setState(() {}); // refresh after settings
            },
            tooltip: 'Settings',
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : notes.isEmpty
              ? const Center(child: Text('No notes. Tap + to add.'))
              : ListView.builder(
                  padding: const EdgeInsets.only(top: 12, bottom: 92),
                  itemCount: notes.length,
                  itemBuilder: (context, index) {
                    final n = notes[index];
                    return _buildBubbleCard(context, n, index);
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addNote,
        tooltip: 'Add Note',
        child: const Icon(Icons.add),
      ),
    );
  }
}
