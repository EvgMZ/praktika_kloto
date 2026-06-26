import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/note.dart';

class SqliteStorage {
  static Database? _db;

  static Future<Database> _getDb() async {
    if (_db != null) return _db!;
    final dbPath = await getDatabasesPath();
    _db = await openDatabase(
      join(dbPath, 'noteflow.db'),
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE notes (
            id         TEXT PRIMARY KEY,
            title      TEXT NOT NULL DEFAULT '',
            content    TEXT DEFAULT '',
            date       TEXT DEFAULT '',
            time       TEXT DEFAULT '',
            category   TEXT DEFAULT 'general',
            tags       TEXT DEFAULT '[]',
            created_at INTEGER DEFAULT 0,
            updated_at INTEGER DEFAULT 0
          )
        ''');
        await db.execute('CREATE INDEX idx_updated ON notes (updated_at)');
        await db.execute('CREATE INDEX idx_date     ON notes (date)');
        await db.execute('CREATE INDEX idx_category ON notes (category)');
      },
    );
    return _db!;
  }

  /// Получить все заметки, отсортированные по дате изменения
  static Future<List<Note>> getAll() async {
    final db = await _getDb();
    final rows = await db.query('notes', orderBy: 'updated_at DESC');
    return rows.map(Note.fromMap).toList();
  }

  /// Сохранить (создать или обновить) заметку
  static Future<void> save(Note note) async {
    final db = await _getDb();
    await db.insert(
      'notes',
      note.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Удалить заметку по id
  static Future<void> delete(String id) async {
    final db = await _getDb();
    await db.delete('notes', where: 'id = ?', whereArgs: [id]);
  }

  /// Импортировать список заметок (вставить или обновить)
  static Future<void> importAll(List<Note> notes) async {
    final db = await _getDb();
    final batch = db.batch();
    for (final note in notes) {
      batch.insert(
        'notes',
        note.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  /// Очистить все заметки
  static Future<void> clear() async {
    final db = await _getDb();
    await db.delete('notes');
  }
}
