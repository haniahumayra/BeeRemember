import 'package:flutter/material.dart';
import 'theme.dart';

String mmss(Duration d) {
  final h = d.inHours;
  final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
  final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
  return h > 0 ? '$h:$m:$s' : '$m:$s';
}

class Speaker {
  const Speaker(this.name, this.role, this.colorIndex);
  final String name;
  final String role;
  final int colorIndex;

  Color get color => Bee.speakerColors[colorIndex % Bee.speakerColors.length];
  Color get tint => Bee.speakerTints[colorIndex % Bee.speakerTints.length];

  Map<String, dynamic> toJson() => {
        'name': name,
        'role': role,
        'colorIndex': colorIndex,
      };

  factory Speaker.fromJson(Map<String, dynamic> j) => Speaker(
        j['name'] as String,
        j['role'] as String,
        j['colorIndex'] as int,
      );
}

class Segment {
  Segment({
    required this.id,
    required this.at,
    required this.speaker,
    required this.text,
    this.starred = false,
  });
  final String id;
  final Duration at;
  final Speaker speaker;
  String text;
  bool starred;

  Map<String, dynamic> toJson() => {
        'id': id,
        'atMs': at.inMilliseconds,
        'speaker': speaker.toJson(),
        'text': text,
        'starred': starred,
      };

  factory Segment.fromJson(Map<String, dynamic> j) => Segment(
        id: j['id'] as String,
        at: Duration(milliseconds: j['atMs'] as int),
        speaker: Speaker.fromJson(j['speaker'] as Map<String, dynamic>),
        text: j['text'] as String,
        starred: (j['starred'] as bool?) ?? false,
      );
}

class Session {
  Session({
    required this.id,
    required this.title,
    required this.interviewer,
    required this.speakers,
    required this.segments,
    required this.date,
    required this.duration,
    this.kind = 'Diskusi kelompok',
  });
  final String id;
  final String title;
  final String interviewer;
  final String kind;
  final List<Speaker> speakers;
  final List<Segment> segments;
  final DateTime date;
  final Duration duration;

  static const _bulan = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];

  String get dateLabel => '${date.day} ${_bulan[date.month - 1]} ${date.year}';
  String get meta =>
    '${mmss(duration)} · ${speakers.length} narasumber';

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'interviewer': interviewer,
        'kind': kind,
        'speakers': speakers.map((s) => s.toJson()).toList(),
        'segments': segments.map((s) => s.toJson()).toList(),
        'date': date.toIso8601String(),
        'durationMs': duration.inMilliseconds,
      };

  factory Session.fromJson(Map<String, dynamic> j) => Session(
        id: j['id'] as String,
        title: j['title'] as String,
        interviewer: j['interviewer'] as String,
        kind: (j['kind'] as String?) ?? 'Diskusi kelompok',
        speakers: (j['speakers'] as List)
            .map((e) => Speaker.fromJson(e as Map<String, dynamic>))
            .toList(),
        segments: (j['segments'] as List)
            .map((e) => Segment.fromJson(e as Map<String, dynamic>))
            .toList(),
        date: DateTime.parse(j['date'] as String),
        duration: Duration(milliseconds: j['durationMs'] as int),
      );
}
