import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/note.dart';
import '../storage/sqlite_storage.dart';
import '../storage/file_storage.dart';
import 'editor_screen.dart';

enum StorageMode { sqlite, filesystem }

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _primary      = Color(0xFF6C63FF);
  static const _primaryLight = Color(0xFFEDE9FF);
  static const _bg           = Color(0xFFF0F0F7);
  static const _text2        = Color(0xFF6B7280);
  static const _border       = Color(0xFFE5E7EB);

  List<Note> _notes    = [];
  List<Note> _filtered = [];
  String _query        = '';
  String _filter       = 'all';
  bool   _loading      = true;
  StorageMode _mode    = StorageMode.sqlite;
  bool _showModeMenu   = false;

  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadNotes() async {
    setState(() => _loading = true);
    try {
      final data = _mode == StorageMode.sqlite
          ? await SqliteStorage.getAll()
          : await FileStorage.getAll();
      setState(() {
        _notes = data;
        _applyFilter();
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
      if (mounted) _showSnack('Ошибка загрузки: $e', isError: true);
    }
  }

  void _applyFilter() {
    final today   = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final weekAgo = DateFormat('yyyy-MM-dd')
        .format(DateTime.now().subtract(const Duration(days: 7)));
    final lq = _query.toLowerCase().trim();

    _filtered = _notes.where((n) {
      if (lq.isNotEmpty) {
        final hit = n.title.toLowerCase().contains(lq) ||
            n.content.toLowerCase().contains(lq) ||
            n.tags.any((t) => t.toLowerCase().contains(lq)) ||
            n.date.contains(lq);
        if (!hit) return false;
      }
      switch (_filter) {
        case 'today':      return n.date == today;
        case 'week':       return n.date.compareTo(weekAgo) >= 0;
        case 'meeting':    return n.category == 'meeting';
        case 'conference': return n.category == 'conference';
        case 'task':       return n.category == 'task';
        default:           return true;
      }
    }).toList();
  }

  Future<void> _export() async {
    if (_notes.isEmpty) {
      _showSnack('Нет заметок для экспорта');
      return;
    }
    try {
      await FileStorage.exportToFile(_notes);
    } catch (e) {
      if (mounted) _showSnack('Ошибка экспорта: $e', isError: true);
    }
  }

  Future<void> _import() async {
    try {
      final imported = await FileStorage.importFromFile();
      if (imported == null) return;
      if (_mode == StorageMode.sqlite) {
        await SqliteStorage.importAll(imported);
      } else {
        await FileStorage.importAll(imported);
      }
      await _loadNotes();
      if (mounted) _showSnack('Импортировано: ${imported.length} заметок');
    } catch (e) {
      if (mounted) _showSnack('Ошибка импорта: $e', isError: true);
    }
  }

  Future<void> _switchMode(StorageMode newMode) async {
    if (newMode == _mode) {
      setState(() => _showModeMenu = false);
      return;
    }
    setState(() => _showModeMenu = false);

    if (_notes.isNotEmpty) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Перенести заметки?'),
          content: Text('Перенести ${_notes.length} заметок в новое хранилище?'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Нет')),
            TextButton(onPressed: () => Navigator.pop(context, true),  child: const Text('Да')),
          ],
        ),
      );
      if (ok == true) {
        if (newMode == StorageMode.sqlite) {
          await SqliteStorage.importAll(_notes);
        } else {
          await FileStorage.importAll(_notes);
        }
      }
    }

    setState(() => _mode = newMode);
    await _loadNotes();
  }

  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: isError ? Colors.red : const Color(0xFF10B981),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }

  Future<void> _openEditor({Note? note}) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => EditorScreen(note: note, mode: _mode),
      ),
    );
    if (changed == true) await _loadNotes();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            if (_showModeMenu) _buildModeMenu(),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator(color: Color(0xFF6C63FF)))
                  : _filtered.isEmpty
                      ? _buildEmpty()
                      : _buildList(),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openEditor(),
        backgroundColor: _primary,
        foregroundColor: Colors.white,
        elevation: 6,
        child: const Icon(Icons.add, size: 28),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Строка с логотипом и кнопками
          Row(
            children: [
              const Text('📝', style: TextStyle(fontSize: 22)),
              const SizedBox(width: 8),
              const Text(
                'NoteFlow',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF6C63FF),
                  letterSpacing: -0.5,
                ),
              ),
              const Spacer(),
              _iconBtn(Icons.download_outlined, _import),
              _iconBtn(Icons.upload_outlined,   _export),
              _iconBtn(
                _mode == StorageMode.sqlite ? Icons.storage : Icons.folder_outlined,
                () => setState(() => _showModeMenu = !_showModeMenu),
                active: _showModeMenu,
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Поисковая строка
          TextField(
            controller: _searchCtrl,
            onChanged: (v) {
              setState(() {
                _query = v;
                _applyFilter();
              });
            },
            decoration: InputDecoration(
              hintText:    'Поиск по заметкам, тегам, дате...',
              hintStyle:   const TextStyle(color: _text2, fontSize: 14),
              prefixIcon:  const Icon(Icons.search, color: _text2, size: 20),
              suffixIcon:  _query.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close, size: 18, color: _text2),
                      onPressed: () {
                        _searchCtrl.clear();
                        setState(() { _query = ''; _applyFilter(); });
                      },
                    )
                  : null,
              filled:      true,
              fillColor:   _bg,
              border:      OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: _border, width: 1.5),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: _border, width: 1.5),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: _primary, width: 1.5),
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
            ),
          ),
          const SizedBox(height: 10),
          // Фильтры
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final f in _filterOptions) _filterChip(f.$1, f.$2),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  static const _filterOptions = [
    ('all',        'Все'),
    ('today',      'Сегодня'),
    ('week',       'Неделя'),
    ('meeting',    '🤝 Совещание'),
    ('conference', '🎤 Конференция'),
    ('task',       '✅ Задача'),
  ];

  Widget _filterChip(String key, String label) {
    final active = _filter == key;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: () => setState(() { _filter = key; _applyFilter(); }),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color:        active ? _primary : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: active ? _primary : _border,
              width: 1.5,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize:   13,
              color:      active ? Colors.white : _text2,
              fontWeight: active ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }

  Widget _iconBtn(IconData icon, VoidCallback onTap, {bool active = false}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38, height: 38,
        margin: const EdgeInsets.only(left: 4),
        decoration: BoxDecoration(
          color:        active ? _primaryLight : _bg,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 20, color: active ? _primary : _text2),
      ),
    );
  }

  Widget _buildModeMenu() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color:        Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow:    [BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Column(
        children: [
          _modeOption(StorageMode.sqlite,     Icons.storage,        'База данных (SQLite)',   'sqflite — реляционная БД с индексами'),
          _modeOption(StorageMode.filesystem, Icons.folder_outlined, 'Файловая система (JSON)', 'JSON-файл + экспорт/импорт'),
        ],
      ),
    );
  }

  Widget _modeOption(StorageMode m, IconData icon, String title, String desc) {
    final active = _mode == m;
    return GestureDetector(
      onTap: () => _switchMode(m),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color:        active ? _primaryLight : Colors.transparent,
          border: Border(bottom: BorderSide(color: _border, width: 1)),
        ),
        child: Row(
          children: [
            Icon(icon, size: 28, color: active ? _primary : _text2),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700,
                      color: active ? _primary : const Color(0xFF1A1A2E))),
                  const SizedBox(height: 2),
                  Text(desc, style: const TextStyle(fontSize: 12, color: _text2)),
                ],
              ),
            ),
            if (active) const Icon(Icons.check, color: Color(0xFF6C63FF), size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildList() {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 100),
      itemCount: _filtered.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, i) => _buildCard(_filtered[i]),
    );
  }

  Widget _buildCard(Note note) {
    final cat   = note.category;
    final icon  = catIcons[cat]  ?? '📝';
    final label = catLabels[cat] ?? 'Общая';

    final (badgeBg, badgeFg) = switch (cat) {
      'meeting'    => (const Color(0xFFDBEAFE), const Color(0xFF1D4ED8)),
      'conference' => (const Color(0xFFFCE7F3), const Color(0xFF9D174D)),
      'task'       => (const Color(0xFFD1FAE5), const Color(0xFF065F46)),
      _            => (const Color(0xFFF3F4F6), const Color(0xFF6B7280)),
    };

    String dateStr = '';
    if (note.date.isNotEmpty) {
      try {
        final d = DateTime.parse(note.date);
        dateStr = DateFormat('d MMM', 'ru').format(d);
      } catch (_) {
        dateStr = note.date;
      }
    }

    return GestureDetector(
      onTap: () => _openEditor(note: note),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(color: const Color(0xFF6C63FF).withValues(alpha: 0.1), blurRadius: 8, offset: const Offset(0, 2))],
        ),
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: badgeBg, borderRadius: BorderRadius.circular(7)),
                  child: Text('$icon $label', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: badgeFg)),
                ),
                Text(
                  '$dateStr${note.time.isNotEmpty ? ' · ${note.time}' : ''}',
                  style: const TextStyle(fontSize: 12, color: _text2),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              note.title.isEmpty ? 'Без заголовка' : note.title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF1A1A2E)),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (note.content.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                note.content,
                style: const TextStyle(fontSize: 13, color: _text2, height: 1.4),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            if (note.tags.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 5,
                children: note.tags.take(4).map((t) => Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: _primaryLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text('#$t', style: const TextStyle(fontSize: 11, color: _primary, fontWeight: FontWeight.w600)),
                )).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    final searching = _query.isNotEmpty || _filter != 'all';
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(searching ? '🔍' : '📋', style: const TextStyle(fontSize: 56)),
          const SizedBox(height: 16),
          Text(
            searching ? 'Ничего не найдено' : 'Заметок пока нет',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Color(0xFF1A1A2E)),
          ),
          const SizedBox(height: 8),
          Text(
            searching ? 'Попробуйте изменить запрос или фильтр' : 'Нажмите + чтобы создать первую заметку',
            style: const TextStyle(fontSize: 14, color: _text2),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
