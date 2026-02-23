import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/note.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  static const String _storagePrefix = 'campus_notes_db_v2_';

  factory DatabaseService() => _instance;

  DatabaseService._internal();

  String _getUserKey(String email) {
    // Stringent normalization for key stability
    return '$_storagePrefix${email.toLowerCase().trim().replaceAll(RegExp(r'[^a-z0-9]'), '_')}';
  }

  Future<List<Note>> getNotes(String email) async {
    final prefs = await SharedPreferences.getInstance();
    final String key = _getUserKey(email);
    final String? notesJson = prefs.getString(key);
    
    if (notesJson == null) {
      print('DB: No notes found for $email');
      return [];
    }
    
    try {
      final List<dynamic> decoded = json.decode(notesJson);
      final List<Note> notes = decoded.map((item) => Note.fromMap(item)).toList();
      notes.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      print('DB: Loaded ${notes.length} notes for $email');
      return notes;
    } catch (e) {
      print('DB Error loading: $e');
      return [];
    }
  }

  Future<void> insertNote(Note note, String email) async {
    final prefs = await SharedPreferences.getInstance();
    final String key = _getUserKey(email);
    
    final List<Note> notes = await getNotes(email);
    // Ensure ID is present
    final Note newNote = note.id == null 
        ? note.copyWith(id: DateTime.now().millisecondsSinceEpoch) 
        : note;
        
    notes.insert(0, newNote);
    
    final String encoded = json.encode(notes.map((e) => e.toMap()).toList());
    final bool success = await prefs.setString(key, encoded);
    
    if (success) {
      print('DB: Successfully saved note for $email');
    } else {
      print('DB: FAILED to save note for $email');
    }
  }

  Future<void> updateNote(Note note, String email) async {
    final prefs = await SharedPreferences.getInstance();
    final String key = _getUserKey(email);
    
    final List<Note> notes = await getNotes(email);
    final index = notes.indexWhere((element) => element.id == note.id);
    
    if (index != -1) {
      notes[index] = note;
      await prefs.setString(key, json.encode(notes.map((e) => e.toMap()).toList()));
      print('DB: Updated note for $email');
    }
  }

  Future<void> deleteNote(int id, String email) async {
    final prefs = await SharedPreferences.getInstance();
    final String key = _getUserKey(email);
    
    final List<Note> notes = await getNotes(email);
    notes.removeWhere((element) => element.id == id);
    
    await prefs.setString(key, json.encode(notes.map((e) => e.toMap()).toList()));
    print('DB: Deleted note $id for $email');
  }
}
