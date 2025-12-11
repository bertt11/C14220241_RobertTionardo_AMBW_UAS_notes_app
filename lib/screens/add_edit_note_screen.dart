// lib/screens/add_edit_note_screen.dart
import 'package:flutter/material.dart';
import '../models/note.dart';

class AddEditNoteScreen extends StatefulWidget {
  final Note? note;
  const AddEditNoteScreen({super.key, this.note});

  @override
  State<AddEditNoteScreen> createState() => _AddEditNoteScreenState();
}

class _AddEditNoteScreenState extends State<AddEditNoteScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleC;
  late TextEditingController _contentC;
  late DateTime _createdAt;
  bool get isEditing => widget.note != null;

  @override
  void initState() {
    super.initState();
    _titleC = TextEditingController(text: widget.note?.title ?? '');
    _contentC = TextEditingController(text: widget.note?.content ?? '');
    _createdAt = widget.note?.createdAt ?? DateTime.now();
  }

  @override
  void dispose() {
    _titleC.dispose();
    _contentC.dispose();
    super.dispose();
  }

  void _save() {
    if (_formKey.currentState?.validate() ?? false) {
      final newNote = Note(
        title: _titleC.text.trim(),
        content: _contentC.text.trim(),
        createdAt: _createdAt,
      );
      Navigator.of(context).pop(newNote);
    }
  }

  String _formatDate(DateTime dt) {
    String dd = dt.day.toString().padLeft(2,'0');
    String mm = dt.month.toString().padLeft(2,'0');
    String yyyy = dt.year.toString();
    String hh = dt.hour.toString().padLeft(2,'0');
    String min = dt.minute.toString().padLeft(2,'0');
    return '$dd/$mm/$yyyy $hh:$min';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Note' : 'Add Note'),
        automaticallyImplyLeading: true,
      ),

      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Text(
                'Created: ${_formatDate(_createdAt)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _titleC,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Please enter a title' : null,
              ),
              const SizedBox(height: 12),

              Expanded(
                child: TextFormField(
                  controller: _contentC,
                  decoration: const InputDecoration(
                    labelText: 'Content',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.multiline,
                  maxLines: null,
                  expands: true,
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Please enter content' : null,
                ),
              ),
            ],
          ),
        ),
      ),

      //SAVE BUTTON
      bottomSheet: Container(
        padding: const EdgeInsets.all(16),
        width: double.infinity,
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 10,
              offset: const Offset(0, -2),
            )
          ],
        ),
        child: ElevatedButton(
          onPressed: _save,
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: Text(
            isEditing ? 'Save Changes' : 'Save Note',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}
