import 'dart:convert';

class Note {
  final String id;
  final String title;
  final String content;
  final String date;
  final String time;
  final String category;
  final List<String> tags;
  final int createdAt;
  final int updatedAt;

  const Note({
    required this.id,
    required this.title,
    this.content = '',
    this.date = '',
    this.time = '',
    this.category = 'general',
    this.tags = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  Note copyWith({
    String? id,
    String? title,
    String? content,
    String? date,
    String? time,
    String? category,
    List<String>? tags,
    int? createdAt,
    int? updatedAt,
  }) {
    return Note(
      id:        id        ?? this.id,
      title:     title     ?? this.title,
      content:   content   ?? this.content,
      date:      date      ?? this.date,
      time:      time      ?? this.time,
      category:  category  ?? this.category,
      tags:      tags      ?? this.tags,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() => {
    'id':         id,
    'title':      title,
    'content':    content,
    'date':       date,
    'time':       time,
    'category':   category,
    'tags':       jsonEncode(tags),
    'created_at': createdAt,
    'updated_at': updatedAt,
  };

  factory Note.fromMap(Map<String, dynamic> m) {
    List<String> tags = [];
    try {
      final raw = m['tags'];
      if (raw is String) tags = List<String>.from(jsonDecode(raw));
    } catch (_) {}

    return Note(
      id:        m['id']         as String,
      title:     m['title']      as String? ?? '',
      content:   m['content']    as String? ?? '',
      date:      m['date']       as String? ?? '',
      time:      m['time']       as String? ?? '',
      category:  m['category']   as String? ?? 'general',
      tags:      tags,
      createdAt: m['created_at'] as int? ?? 0,
      updatedAt: m['updated_at'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'id':        id,
    'title':     title,
    'content':   content,
    'date':      date,
    'time':      time,
    'category':  category,
    'tags':      tags,
    'createdAt': createdAt,
    'updatedAt': updatedAt,
  };

  factory Note.fromJson(Map<String, dynamic> j) => Note(
    id:        j['id']        as String,
    title:     j['title']     as String? ?? '',
    content:   j['content']   as String? ?? '',
    date:      j['date']      as String? ?? '',
    time:      j['time']      as String? ?? '',
    category:  j['category']  as String? ?? 'general',
    tags:      List<String>.from(j['tags'] ?? []),
    createdAt: j['createdAt'] as int? ?? 0,
    updatedAt: j['updatedAt'] as int? ?? 0,
  );
}

const Map<String, String> catIcons = {
  'general':    '📝',
  'meeting':    '🤝',
  'conference': '🎤',
  'task':       '✅',
};

const Map<String, String> catLabels = {
  'general':    'Общая',
  'meeting':    'Совещание',
  'conference': 'Конференция',
  'task':       'Задача',
};
