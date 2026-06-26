import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';
import 'package:file_picker/file_picker.dart';
import '../models/note.dart';

class FileStorage {
  static Future<File> _getFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File(p.join(dir.path, 'noteflow_notes.json'));
  }

  static Future<List<Note>> _load() async {
    try {
      final file = await _getFile();
      if (!await file.exists()) return [];
      final text = await file.readAsString();
      final list = jsonDecode(text) as List;
      return list.map((e) => Note.fromJson(Map<String, dynamic>.from(e))).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> _persist(List<Note> notes) async {
    final file = await _getFile();
    await file.writeAsString(
      jsonEncode(notes.map((n) => n.toJson()).toList()),
    );
  }

  /// Получить все заметки, отсортированные по дате изменения
  static Future<List<Note>> getAll() async {
    final notes = await _load();
    notes.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return notes;
  }

  /// Сохранить (создать или обновить) заметку
  static Future<void> save(Note note) async {
    final notes = await _load();
    final idx = notes.indexWhere((n) => n.id == note.id);
    if (idx >= 0) {
      notes[idx] = note;
    } else {
      notes.insert(0, note);
    }
    await _persist(notes);
  }

  /// Удалить заметку по id
  static Future<void> delete(String id) async {
    final notes = await _load();
    notes.removeWhere((n) => n.id == id);
    await _persist(notes);
  }

  /// Импортировать список заметок (добавить/обновить)
  static Future<void> importAll(List<Note> imported) async {
    final existing = await _load();
    final map = {for (final n in existing) n.id: n};
    for (final n in imported) {
      map[n.id] = n;
    }
    await _persist(map.values.toList());
  }

  /// Очистить все заметки
  static Future<void> clear() async {
    await _persist([]);
  }

  /// Экспортировать заметки через системный диалог «Поделиться»
  static Future<void> exportToFile(List<Note> notes) async {
    final payload = jsonEncode({
      'app':        'NoteFlow',
      'version':    1,
      'exportedAt': DateTime.now().toIso8601String(),
      'count':      notes.length,
      'notes':      notes.map((n) => n.toJson()).toList(),
    });

    final dir   = await getTemporaryDirectory();
    final date  = DateTime.now().toIso8601String().split('T').first;
    final file  = File(p.join(dir.path, 'noteflow_$date.json'));
    await file.writeAsString(payload);

    await Share.shareXFiles(
      [XFile(file.path, mimeType: 'application/json')],
      subject: 'Заметки NoteFlow',
    );
  }

  /// Импортировать заметки из файла через системный диалог выбора
  static Future<List<Note>?> importFromFile() async {
    final result = await FilePicker.pickFiles(
      type:               FileType.custom,
      allowedExtensions:  ['json'],
      withData:           true,
    );
    if (result == null || result.files.isEmpty) return null;

    final bytes = result.files.first.bytes;
    if (bytes == null) return null;

    final text = utf8.decode(bytes);
    final data = jsonDecode(text);

    List<dynamic> rawList;
    if (data is List) {
      rawList = data;
    } else if (data is Map && data['notes'] is List) {
      rawList = data['notes'] as List;
    } else {
      throw FormatException('Неверный формат файла');
    }

    return rawList
        .map((e) => Note.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }
}
