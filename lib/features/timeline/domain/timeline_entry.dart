import 'package:flutter/material.dart';

enum EntryType {
  built,
  survived,
  figuredOut,
  showedUp,
  received;

  String get label => switch (this) {
        EntryType.built => 'built',
        EntryType.survived => 'survived',
        EntryType.figuredOut => 'figured_out',
        EntryType.showedUp => 'showed_up',
        EntryType.received => 'received',
      };

  String get displayLabel => switch (this) {
        EntryType.built => 'Built',
        EntryType.survived => 'Survived',
        EntryType.figuredOut => 'Figured Out',
        EntryType.showedUp => 'Showed Up',
        EntryType.received => 'Received',
      };

  Color get color => switch (this) {
        EntryType.built => const Color(0xFFC8864E),
        EntryType.survived => const Color(0xFF9A4A4A),
        EntryType.figuredOut => const Color(0xFF4A8A78),
        EntryType.showedUp => const Color(0xFF4A6A8A),
        EntryType.received => const Color(0xFF7A5A9A),
      };

  static EntryType fromLabel(String label) => switch (label) {
        'built' => EntryType.built,
        'survived' => EntryType.survived,
        'figured_out' => EntryType.figuredOut,
        'showed_up' => EntryType.showedUp,
        'received' => EntryType.received,
        _ => throw ArgumentError('Unknown EntryType label: $label'),
      };
}

@immutable
class TimelineEntry {
  final String id;
  final DateTime createdAt;
  final String body;
  final String? contextNote;
  final EntryType entryType;
  final String? eraTag;
  final bool isCrisisVisible;

  const TimelineEntry({
    required this.id,
    required this.createdAt,
    required this.body,
    this.contextNote,
    required this.entryType,
    this.eraTag,
    required this.isCrisisVisible,
  });

  factory TimelineEntry.fromMap(Map<String, Object?> map) {
    return TimelineEntry(
      id: map['id'] as String,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
      body: map['body'] as String,
      contextNote: map['context_note'] as String?,
      entryType: EntryType.fromLabel(map['entry_type'] as String),
      eraTag: map['era_tag'] as String?,
      isCrisisVisible: (map['is_crisis_visible'] as int) == 1,
    );
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'created_at': createdAt.millisecondsSinceEpoch,
        'body': body,
        'context_note': contextNote,
        'entry_type': entryType.label,
        'era_tag': eraTag,
        'is_crisis_visible': isCrisisVisible ? 1 : 0,
      };

  TimelineEntry copyWith({
    String? body,
    String? contextNote,
    EntryType? entryType,
    String? eraTag,
    bool? isCrisisVisible,
  }) =>
      TimelineEntry(
        id: id,
        createdAt: createdAt,
        body: body ?? this.body,
        contextNote: contextNote ?? this.contextNote,
        entryType: entryType ?? this.entryType,
        eraTag: eraTag ?? this.eraTag,
        isCrisisVisible: isCrisisVisible ?? this.isCrisisVisible,
      );

  @override
  bool operator ==(Object other) =>
      other is TimelineEntry && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
