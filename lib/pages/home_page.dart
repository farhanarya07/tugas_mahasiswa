import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/note_model.dart';
import '../services/local_storage_service.dart';
import 'note_form_page.dart';

class HomePage extends StatefulWidget {
  final bool isDarkMode;
  final Function(bool) onThemeChanged;

  const HomePage({
    super.key,
    required this.isDarkMode,
    required this.onThemeChanged,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Note> _notes = [];
  bool _isLoading = true;
  String _selectedCategory = 'Semua';
  final List<String> _categories = ['Semua', 'Kuliah', 'Organisasi', 'Pribadi', 'Lain-lain'];

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  Future<void> _loadNotes() async {
    final loadedNotes = await LocalStorageService.loadNotes();
    setState(() {
      _notes = loadedNotes;
      _isLoading = false;
    });
  }

  Future<void> _saveNotes() async {
    await LocalStorageService.saveNotes(_notes);
  }

  void _addNote() async {
    final result = await Navigator.push<Note>(
      context,
      MaterialPageRoute(builder: (context) => const NoteFormPage()),
    );

    if (result != null) {
      setState(() {
        _notes.add(result);
      });
      await _saveNotes();
    }
  }

  void _editNote(int index, Note note) async {
    final result = await Navigator.push<Note>(
      context,
      MaterialPageRoute(
        builder: (context) => NoteFormPage(existingNote: note),
      ),
    );

    if (result != null) {
      setState(() {
        // Cari note berdasarkan ID unik untuk update, lebih aman dari index
        final originalNoteIndex = _notes.indexWhere((n) => n.id == result.id);
        if (originalNoteIndex != -1) {
          _notes[originalNoteIndex] = result;
        }
      });
      await _saveNotes();
    }
  }

  void _deleteNote(int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Catatan'),
        content: const Text('Apakah Anda yakin ingin menghapus catatan ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () async {
              setState(() {
                _notes.removeAt(index);
              });
              await _saveNotes();
              Navigator.pop(context);
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  IconData _getIconForCategory(String category) {
    switch (category) {
      case 'Kuliah':
        return Icons.school;
      case 'Organisasi':
        return Icons.groups;
      case 'Pribadi':
        return Icons.person;
      default:
        return Icons.label_outline;
    }
  }

  List<Note> get _filteredNotes {
    if (_selectedCategory == 'Semua') {
      return _notes;
    }
    return _notes.where((note) => note.category == _selectedCategory).toList();
  }

  @override
  Widget build(BuildContext context) {
    // Filtered notes untuk ditampilkan
    final displayedNotes = _filteredNotes;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Catatan Tugas Mahasiswa'),
        actions: [
          IconButton(
            icon: Icon(widget.isDarkMode ? Icons.dark_mode : Icons.light_mode),
            onPressed: () => widget.onThemeChanged(!widget.isDarkMode),
          )
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: DropdownButton<String>(
              value: _selectedCategory,
              isExpanded: true,
              onChanged: (String? newValue) {
                setState(() {
                  _selectedCategory = newValue!;
                });
              },
              items: _categories.map<DropdownMenuItem<String>>((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: displayedNotes.isEmpty
                ? const Center(
              child: Text(
                'Tidak ada catatan.\nTekan tombol + untuk menambah.',
                textAlign: TextAlign.center,
              ),
            )
                : ListView.builder(
              itemCount: displayedNotes.length,
              itemBuilder: (context, index) {
                final note = displayedNotes[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Icon(_getIconForCategory(note.category), size: 20),
                    ),
                    title: Text(note.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(
                      '${note.content.split('\n').first}\n${DateFormat('d MMM y').format(note.createdAt)}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                      onPressed: () {
                        // Cari index asli di _notes sebelum menghapus
                        final originalIndex = _notes.indexOf(note);
                        if(originalIndex != -1) {
                          _deleteNote(originalIndex);
                        }
                      },
                    ),
                    onTap: () {
                      final originalIndex = _notes.indexOf(note);
                      if(originalIndex != -1) {
                        _editNote(originalIndex, note);
                      }
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addNote,
        tooltip: 'Tambah Catatan',
        child: const Icon(Icons.add),
      ),
    );
  }
}
