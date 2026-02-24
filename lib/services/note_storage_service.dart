import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/note_model.dart';

/// Service quản lý việc lưu trữ và truy xuất ghi chú từ SharedPreferences
class NoteStorageService {
  static const String _notesKey = 'notes_list';

  /// Lưu danh sách ghi chú vào Storage
  /// Chuyển đổi toàn bộ danh sách thành một chuỗi JSON duy nhất
  Future<void> saveNotes(List<Note> notes) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Chuyển đổi danh sách Note thành danh sách Map
      final List<Map<String, dynamic>> notesMapList = notes
          .map((note) => note.toMap())
          .toList();

      // Chuyển đổi danh sách Map thành chuỗi JSON
      final String notesJsonString = jsonEncode(notesMapList);

      // Lưu chuỗi JSON vào SharedPreferences
      await prefs.setString(_notesKey, notesJsonString);
    } catch (e) {
      print('Lỗi khi lưu ghi chú: $e');
      rethrow;
    }
  }

  /// Lấy danh sách ghi chú từ Storage
  /// Chuyển đổi chuỗi JSON thành danh sách Note objects
  Future<List<Note>> loadNotes() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Lấy chuỗi JSON từ SharedPreferences
      final String? notesJsonString = prefs.getString(_notesKey);

      // Nếu chưa có dữ liệu, trả về danh sách rỗng
      if (notesJsonString == null || notesJsonString.isEmpty) {
        return [];
      }

      // Chuyển đổi chuỗi JSON thành danh sách Map
      final List<dynamic> notesMapList = jsonDecode(notesJsonString);

      // Chuyển đổi danh sách Map thành danh sách Note objects
      final List<Note> notes = notesMapList
          .map((noteMap) => Note.fromMap(noteMap as Map<String, dynamic>))
          .toList();

      return notes;
    } catch (e) {
      print('Lỗi khi tải ghi chú: $e');
      return [];
    }
  }

  /// Thêm một ghi chú mới
  Future<void> addNote(Note note) async {
    final notes = await loadNotes();
    notes.insert(
      0,
      note,
    ); // Thêm vào đầu danh sách (ghi chú mới nhất trên cùng)
    await saveNotes(notes);
  }

  /// Cập nhật một ghi chú đã tồn tại
  Future<void> updateNote(Note updatedNote) async {
    final notes = await loadNotes();
    final index = notes.indexWhere((note) => note.id == updatedNote.id);

    if (index != -1) {
      notes[index] = updatedNote;
      await saveNotes(notes);
    }
  }

  /// Xóa một ghi chú
  Future<void> deleteNote(String noteId) async {
    final notes = await loadNotes();
    notes.removeWhere((note) => note.id == noteId);
    await saveNotes(notes);
  }

  /// Xóa toàn bộ dữ liệu ghi chú (dùng cho testing hoặc reset app)
  Future<void> clearAllNotes() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_notesKey);
  }
}
