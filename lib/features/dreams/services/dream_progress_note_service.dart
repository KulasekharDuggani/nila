import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../models/dream_progress_note.dart';

class DreamProgressNoteService {
  static const String _notesKey = 'nila_dream_progress_notes';

  final Uuid _uuid = const Uuid();

  Future<List<DreamProgressNote>> getNotesForDream(
    String dreamId,
  ) async {
    final allNotes = await _getAllNotes();

    final dreamNotes = allNotes
        .where((note) => note.dreamId == dreamId)
        .toList();

    dreamNotes.sort(
      (a, b) => b.createdAt.compareTo(a.createdAt),
    );

    return dreamNotes;
  }

  Future<List<DreamProgressNote>> _getAllNotes() async {
    final prefs = await SharedPreferences.getInstance();

    final raw = prefs.getString(_notesKey);

    if (raw == null || raw.isEmpty) {
      return [];
    }

    try {
      final decoded = jsonDecode(raw);

      if (decoded is List) {
        return decoded
            .map(
              (item) => DreamProgressNote.fromJson(
                Map<String, dynamic>.from(item as Map),
              ),
            )
            .toList();
      }
    } catch (_) {
      // Return an empty list if stored data is invalid.
    }

    return [];
  }

  Future<void> _saveNotes(
    List<DreamProgressNote> notes,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _notesKey,
      jsonEncode(
        notes.map((note) => note.toJson()).toList(),
      ),
    );
  }

  Future<DreamProgressNote> addNote({
    required String dreamId,
    required String text,
  }) async {
    final notes = await _getAllNotes();

    final now = DateTime.now();

    final note = DreamProgressNote(
      id: _uuid.v4(),
      dreamId: dreamId,
      text: text.trim(),
      createdAt: now,
    );

    notes.add(note);

    await _saveNotes(notes);

    return note;
  }

  Future<void> updateNote({
    required String noteId,
    required String text,
  }) async {
    final notes = await _getAllNotes();

    final index = notes.indexWhere(
      (note) => note.id == noteId,
    );

    if (index == -1) {
      throw Exception('Progress note not found');
    }

    notes[index] = notes[index].copyWith(
      text: text.trim(),
    );

    await _saveNotes(notes);
  }

  Future<void> deleteNote(
    String noteId,
  ) async {
    final notes = await _getAllNotes();

    notes.removeWhere(
      (note) => note.id == noteId,
    );

    await _saveNotes(notes);
  }

  Future<void> clearNotesForDream(
    String dreamId,
  ) async {
    final notes = await _getAllNotes();

    notes.removeWhere(
      (note) => note.dreamId == dreamId,
    );

    await _saveNotes(notes);
  }
}