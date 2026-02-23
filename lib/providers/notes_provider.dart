import 'package:flutter/material.dart';
import '../models/note.dart';
import '../services/database_service.dart';

class NotesProvider with ChangeNotifier {
  List<Note> _notes = [];
  bool _isLoading = false;
  final DatabaseService _dbService = DatabaseService();
  String? _currentUserEmail;

  List<Note> get notes => _notes;
  bool get isLoading => _isLoading;

  void setUser(String? email) {
    if (_currentUserEmail != email) {
      _currentUserEmail = email;
      _notes = [];
      if (email != null) {
        fetchNotes();
      } else {
        notifyListeners();
      }
    }
  }

  Future<void> fetchNotes() async {
    if (_currentUserEmail == null) return;
    
    _isLoading = true;
    notifyListeners();
    
    _notes = await _dbService.getNotes(_currentUserEmail!);
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addNote(Note note) async {
    if (_currentUserEmail == null) return;
    await _dbService.insertNote(note, _currentUserEmail!);
    await fetchNotes();
  }

  Future<void> updateNote(Note note) async {
    if (_currentUserEmail == null) return;
    await _dbService.updateNote(note, _currentUserEmail!);
    await fetchNotes();
  }

  Future<void> deleteNote(int id) async {
    if (_currentUserEmail == null) return;
    await _dbService.deleteNote(id, _currentUserEmail!);
    await fetchNotes();
  }
}
