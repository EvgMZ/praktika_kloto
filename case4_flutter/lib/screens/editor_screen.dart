import 'package:flutter/material.dart';
import '../models/note.dart';
import '../storage/sqlite_storage.dart';
import '../storage/file_storage.dart';
import 'home_screen.dart';

class EditorScreen extends StatefulWidget {
  final Note?        note;
  final StorageMode  mode;

  const EditorScreen({super.key, this.note, required this.mode});

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  static const _primary      = Color(0xFF6C63FF);
  static const _primaryLight = Color(0xFFEDE9FF);
  static const _bg           = Color(0xFFF0F0F7);
  static const _text2        = Color(0xFF6B7280);
  static const _border       = Color(0xFFE5E7EB);

  final _titleCtrl   = TextEditingController();
  final _dateCtrl    = TextEditingController();
  final _timeCtrl    = TextEditingController();
  final _contentCtrl = TextEditingController();
  final _tagsCtrl    = TextEditingController();

  String _category = 'general';
  bool   _saving   = false;

  bool get isEditing => widget.note != null;

  @override
  void initState() {
    super.initState();
    final n = widget.note;
    if (n != null) {
      _titleCtrl.text   = n.title;
      _dateCtrl.text    = n.date;
      _timeCtrl.text    = n.time;
      _contentCtrl.text = n.content;
      _tagsCtrl.text    = n.tags.join(', ');
      _category         = n.category;
    } else {
      final now = DateTime.now();
      _dateCtrl.text = '${now.year}-${_p(now.month)}-${_p(now.day)}';
      _timeCtrl.text = '${_p(now.hour)}:${_p(now.minute)}';
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _dateCtrl.dispose();
    _timeCtrl.dispose();
    _contentCtrl.dispose();
    _tagsCtrl.dispose();
    super.dispose();
  }

  String _p(int v) => v.toString().padLeft(2, '0');

  Future<void> _save() async {
    if (_titleCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Введите заголовок заметки'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      final tags = _tagsCtrl.text
          .split(',')
          .map((t) => t.trim())
          .where((t) => t.isNotEmpty)
          .toList();

      final now  = DateTime.now().millisecondsSinceEpoch;
      final note = Note(
        id:        widget.note?.id ?? _uid(),
        title:     _titleCtrl.text.trim(),
        date:      _dateCtrl.text,
        time:      _timeCtrl.text,
        category:  _category,
        content:   _contentCtrl.text.trim(),
        tags:      tags,
        createdAt: widget.note?.createdAt ?? now,
        updatedAt: now,
      );

      if (widget.mode == StorageMode.sqlite) {
        await SqliteStorage.save(note);
      } else {
        await FileStorage.save(note);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Удалить заметку?'),
        content: const Text('Это действие нельзя отменить.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );

    if (ok != true || !mounted) return;
    try {
      if (widget.mode == StorageMode.sqlite) {
        await SqliteStorage.delete(widget.note!.id);
      } else {
        await FileStorage.delete(widget.note!.id);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка удаления: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  String _uid() {
    final ts = DateTime.now().millisecondsSinceEpoch.toRadixString(36);
    final rnd = (DateTime.now().microsecond * 1000 + DateTime.now().millisecond).toRadixString(36);
    return '$ts$rnd';
  }

  @override
  Widget build(BuildContext context) {
    final tags = _tagsCtrl.text
        .split(',')
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty)
        .toList();

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor:  Colors.white,
        elevation:        1,
        shadowColor:      Colors.black12,
        leading: IconButton(
          icon:  const Icon(Icons.arrow_back_ios_new, size: 20),
          color: _primary,
          onPressed: () => Navigator.pop(context, false),
        ),
        title: Text(
          isEditing ? 'Редактирование' : 'Новая заметка',
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Color(0xFF1A1A2E)),
        ),
        actions: [
          if (isEditing)
            IconButton(
              icon:  const Icon(Icons.delete_outline),
              color: Colors.red,
              onPressed: _delete,
            ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton(
              onPressed: _saving ? null : _save,
              style: FilledButton.styleFrom(
                backgroundColor: _primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
              ),
              child: _saving
                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text('Сохранить', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Заголовок
            TextField(
              controller:  _titleCtrl,
              autofocus:   !isEditing,
              maxLength:   120,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Color(0xFF1A1A2E)),
              decoration: InputDecoration(
                hintText:        'Заголовок заметки',
                hintStyle:       const TextStyle(fontWeight: FontWeight.normal, color: _border),
                counterText:     '',
                border:          InputBorder.none,
                enabledBorder:   UnderlineInputBorder(borderSide: BorderSide(color: _primary, width: 2)),
                focusedBorder:   UnderlineInputBorder(borderSide: BorderSide(color: _primary, width: 2)),
              ),
            ),
            const SizedBox(height: 16),

            // Дата и время
            Row(
              children: [
                Expanded(child: _metaField('📅 ДАТА', _dateCtrl, 'ГГГГ-ММ-ДД', TextInputType.datetime)),
                const SizedBox(width: 12),
                Expanded(child: _metaField('🕐 ВРЕМЯ', _timeCtrl, 'ЧЧ:ММ', TextInputType.datetime)),
              ],
            ),
            const SizedBox(height: 16),

            // Тип мероприятия
            _fieldLabel('ТИП МЕРОПРИЯТИЯ'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final entry in catLabels.entries)
                  _catChip(entry.key, '${catIcons[entry.key]} ${entry.value}'),
              ],
            ),
            const SizedBox(height: 16),

            // Содержание
            _fieldLabel('СОДЕРЖАНИЕ'),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color:        Colors.white,
                borderRadius: BorderRadius.circular(14),
                border:       Border.all(color: _border, width: 1.5),
              ),
              child: TextField(
                controller:    _contentCtrl,
                maxLines:      null,
                minLines:      8,
                style: const TextStyle(fontSize: 15, color: Color(0xFF1A1A2E), height: 1.6),
                decoration: const InputDecoration(
                  hintText:        'Запишите ключевые моменты, решения, ответственных лиц...',
                  hintStyle:       TextStyle(color: Color(0xFFD1D5DB)),
                  border:          InputBorder.none,
                  contentPadding:  EdgeInsets.all(13),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Теги
            _fieldLabel('ТЕГИ (ЧЕРЕЗ ЗАПЯТУЮ)'),
            const SizedBox(height: 8),
            TextField(
              controller: _tagsCtrl,
              onChanged:  (_) => setState(() {}),
              decoration: InputDecoration(
                hintText:      'бюджет, Q3, Иванов',
                hintStyle:     const TextStyle(color: _text2),
                filled:        true,
                fillColor:     Colors.white,
                border:        OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: _border, width: 1.5)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: _border, width: 1.5)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: _primary, width: 1.5)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
            ),

            if (tags.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                children: tags.map((t) => Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(color: _primaryLight, borderRadius: BorderRadius.circular(10)),
                  child: Text('#$t', style: const TextStyle(fontSize: 12, color: _primary, fontWeight: FontWeight.w600)),
                )).toList(),
              ),
            ],
            const SizedBox(height: 60),
          ],
        ),
      ),
    );
  }

  Widget _metaField(String label, TextEditingController ctrl, String hint, TextInputType kb) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel(label),
        const SizedBox(height: 5),
        TextField(
          controller:  ctrl,
          keyboardType: kb,
          style: const TextStyle(fontSize: 14, color: Color(0xFF1A1A2E)),
          decoration: InputDecoration(
            hintText:      hint,
            hintStyle:     const TextStyle(color: _text2),
            filled:        true,
            fillColor:     Colors.white,
            border:        OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: _border, width: 1.5)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: _border, width: 1.5)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: _primary, width: 1.5)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          ),
        ),
      ],
    );
  }

  Widget _fieldLabel(String text) => Text(
    text,
    style: const TextStyle(fontSize: 11, color: _text2, fontWeight: FontWeight.w700, letterSpacing: 0.5),
  );

  Widget _catChip(String value, String label) {
    final active = _category == value;
    return GestureDetector(
      onTap: () => setState(() => _category = value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color:        active ? _primary : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border:       Border.all(color: active ? _primary : _border, width: 1.5),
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
    );
  }
}
