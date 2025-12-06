import 'package:shared_preferences/shared_preferences.dart';
import '../models/note_model.dart';

class LocalStorageService {
  static const String _notesKey = 'notes';
  static const String _themeKey = 'isDarkMode';

  // Menyimpan daftar catatan ke SharedPreferences
  static Future<void> saveNotes(List<Note> notes) async {
    final prefs = await SharedPreferences.getInstance();
    final String notesJson = noteListToJson(notes); // Gunakan helper dari model
    await prefs.setString(_notesKey, notesJson);
  }

  // Memuat daftar catatan dari SharedPreferences
  static Future<List<Note>> loadNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final String? notesJson = prefs.getString(_notesKey);
    if (notesJson == null) {
      return []; // Kembalikan list kosong jika tidak ada data
    }
    return noteListFromJson(notesJson); // Gunakan helper dari model
  }

  // Menyimpan status tema (Dark Mode)
  static Future<void> saveTheme(bool isDarkMode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_themeKey, isDarkMode);
  }

  // Memuat status tema (Dark Mode)
  static Future<bool> loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_themeKey) ?? false; // Default ke false (Light Mode)
  }
}
