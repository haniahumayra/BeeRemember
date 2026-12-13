import 'package:flutter/material.dart';
import '../models.dart';
import '../services/export_helper.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets/common.dart';

class ReviewScreen extends StatefulWidget {
  const ReviewScreen({super.key, required this.session});
  final Session session;

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  final _search = TextEditingController();
  final _edit = TextEditingController();
  Speaker? _filter;
  bool _onlyStarred = false;
  String? _editingId;

  Session get s => widget.session;

  bool _sameSpeaker(Speaker? a, Speaker? b) {
    if (a == null || b == null) return false;
    return a.name.trim().toLowerCase() == b.name.trim().toLowerCase();
  }

  String _segmentRangeFor(Segment g) {
    final idx = s.segments.indexOf(g);
    if (idx < 0) return mmss(g.at);
    final start = g.at;
    final Duration end;
    if (idx + 1 < s.segments.length) {
      final nextAt = s.segments[idx + 1].at;
      end = nextAt >= start ? nextAt : start;
    } else if (s.duration > start) {
      end = s.duration;
    } else {
      end = start;
    }
    return '${mmss(start)} - ${mmss(end)}';
  }

  List<Segment> get _visible {
    final q = _search.text.trim().toLowerCase();
    return s.segments.where((g) {
      if (_filter != null && !_sameSpeaker(g.speaker, _filter)) return false;
      if (_onlyStarred && !g.starred) return false;
      if (q.isNotEmpty && !g.text.toLowerCase().contains(q)) return false;
      return true;
    }).toList();
  }

  @override
  void dispose() {
    _search.dispose();
    _edit.dispose();
    super.dispose();
  }

  void _stats() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => SessionStatsScreen(session: s)),
    );
  }

  Future<void> _export() async {
    var useDoc = false;
    var includeTimestamp = true;
    var includeSpeaker = true;
    var includeBookmark = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final starredSegments = s.segments.where((g) => g.starred).toList();

          String buildPlainText() {
            final lines = <String>[
              s.title.toUpperCase(),
              'Pewawancara : ${s.interviewer}',
              'Tanggal     : ${s.dateLabel}',
              '',
              'TRANSKRIP',
              for (final g in s.segments)
                [
                  if (includeTimestamp) '[${_segmentRangeFor(g)}]',
                  if (includeSpeaker) '${g.speaker.name}:',
                  g.text,
                ].where((part) => part.isNotEmpty).join(' '),
            ];

            if (includeBookmark) {
              lines.add('');
              lines.add('BOOKMARK');
              if (starredSegments.isEmpty) {
                lines.add('- Tidak ada kutipan berbintang');
              } else {
                for (final g in starredSegments) {
                  lines.add([
                    if (includeTimestamp) '[${_segmentRangeFor(g)}]',
                    if (includeSpeaker) '${g.speaker.name}:',
                    g.text,
                  ].where((part) => part.isNotEmpty).join(' '));
                }
              }
            }

            lines.add('');
            lines.add('Dibuat dengan BeeRemember');
            return lines.join('\n');
          }

          String buildDocHtml() {
            final rowsHtml = s.segments.map((g) {
              final meta = [
                if (includeTimestamp) '<b>[${_segmentRangeFor(g)}]</b>',
                if (includeSpeaker) '<b>${g.speaker.name}:</b>',
              ].join(' ');
              return '<p>$meta ${g.text}</p>';
            }).join('\n');

            final bookmarkHtml = includeBookmark
                ? '''
<h3>BOOKMARK</h3>
${starredSegments.isEmpty ? '<p>Tidak ada kutipan berbintang.</p>' : starredSegments.map((g) {
                    final meta = [
                      if (includeTimestamp) '<b>[${_segmentRangeFor(g)}]</b>',
                      if (includeSpeaker) '<b>${g.speaker.name}:</b>',
                    ].join(' ');
                    return '<p>$meta ${g.text}</p>';
                  }).join('\n')}'''
                : '';

            return '''
<html><head><meta charset="utf-8"><title>${s.title}</title></head>
<body style="font-family: Arial, sans-serif; line-height: 1.5;">
<h2>${s.title}</h2>
<p><b>Tanggal:</b> ${s.dateLabel} &middot; <b>Pewawancara:</b> ${s.interviewer}</p>
<hr/>
<h3>TRANSKRIP</h3>
$rowsHtml
$bookmarkHtml
<p style="margin-top: 16px; color: #666;">Dibuat dengan BeeRemember</p>
</body></html>''';
          }

          return Dialog(
            backgroundColor: Bee.cream,
            insetPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
              side: BorderSide(color: Bee.stone.withAlpha(80)),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Ekspor transkrip',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Bee.ink,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Format',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Bee.ink.withAlpha(170),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setModalState(() => useDoc = false),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: !useDoc ? Bee.ink : Colors.white,
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(color: Bee.stone),
                            ),
                            child: Text(
                              '.txt',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: !useDoc ? Colors.white : Bee.ink,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setModalState(() => useDoc = true),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: useDoc ? Bee.ink : Colors.white,
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(color: Bee.stone),
                            ),
                            child: Text(
                              '.doc',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: useDoc ? Colors.white : Bee.ink,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _exportSwitchRow(
                    label: 'Sertakan timestamp',
                    value: includeTimestamp,
                    onChanged: (v) => setModalState(() => includeTimestamp = v),
                  ),
                  _exportSwitchRow(
                    label: 'Sertakan label pembicara',
                    value: includeSpeaker,
                    onChanged: (v) => setModalState(() => includeSpeaker = v),
                  ),
                  _exportSwitchRow(
                    label: 'Sertakan bookmark',
                    value: includeBookmark,
                    onChanged: (v) => setModalState(() => includeBookmark = v),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(ctx),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: Bee.ink,
                            side: const BorderSide(color: Bee.stone),
                            padding: const EdgeInsets.symmetric(vertical: 11),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(22),
                            ),
                          ),
                          child: const Text(
                            'Batal',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () async {
                            Navigator.pop(ctx);
                            final slug = s.title
                                .toLowerCase()
                                .replaceAll(RegExp(r'[^a-z0-9]+'), '_');
                            final baseName =
                                slug.isEmpty ? 'transkrip' : slug;
                            final downloaded = useDoc
                                ? await downloadTextFile(
                                    '$baseName.doc',
                                    buildDocHtml(),
                                    'application/msword',
                                  )
                                : await downloadTextFile(
                                    '$baseName.txt',
                                    buildPlainText(),
                                    'text/plain',
                                  );
                            if (!mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  downloaded
                                      ? 'File ${useDoc ? '.doc' : '.txt'} berhasil diunduh'
                                      : 'Teks disalin ke papan klip',
                                ),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Bee.orange,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 11),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(22),
                            ),
                          ),
                          child: const Text(
                            'Ekspor',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _exportSwitchRow({
    required String label,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 0),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Bee.ink,
              ),
            ),
          ),
          Transform.scale(
            scale: 0.9,
            child: Switch(
              value: value,
              activeTrackColor: Bee.orange,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus sesi?'),
        content: Text('"${s.title}" akan dihapus dari perangkat ini.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Hapus', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (ok == true) {
      SessionStore.instance.remove(s.id);
      if (mounted) Navigator.popUntil(context, (r) => r.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = _visible;
    return Scaffold(
      body: BeeBackground(
        child: SafeArea(
          child: MobileFrame(
            child: Column(children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 20, 0),
                child: Row(children: [
                  IconButton(
                      onPressed: () => Navigator.maybePop(context),
                      icon: const Icon(Icons.arrow_back)),
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Tinjau Transkrip',
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.w800)),
                          Text(s.title,
                              style: TextStyle(
                                  fontSize: 12, color: Bee.ink.withAlpha(160))),
                        ]),
                  ),
                ]),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
                child: TextField(
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Cari kata atau kutipan',
                    prefixIcon: const Icon(Icons.search, size: 18),
                    isDense: true,
                    filled: true,
                    fillColor: Colors.white,
                    enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide:
                            BorderSide(color: Bee.stone.withAlpha(80))),
                    focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide:
                            const BorderSide(color: Bee.orange, width: 1.5)),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: Bee.stone)),
                  ),
                ),
              ),
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    _chip(
                      'Semua',
                      _filter == null && !_onlyStarred,
                      Bee.ink,
                      () => setState(() {
                        _filter = null;
                        _onlyStarred = false;
                      }),
                    ),
                    _starredChip(),
                    for (final sp in s.speakers)
                      _chip(
                        sp.name,
                        _sameSpeaker(_filter, sp),
                        sp.color,
                        () => setState(() {
                          _filter = _sameSpeaker(_filter, sp) ? null : sp;
                        }),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: items.isEmpty
                    ? Center(
                        child: Text(
                          _onlyStarred
                              ? 'Belum ada kutipan berbintang.'
                              : 'Tidak ada hasil.',
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                        itemCount: items.length,
                        itemBuilder: (_, i) => _segmentCard(items[i]),
                      ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                child: Column(children: [
                  Row(children: [
                    OutlinedButton(
                      onPressed: _stats,
                      style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Bee.ink,
                          side: const BorderSide(color: Bee.stone),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24))),
                      child: const Text('Statistik'),
                    ),
                    const Spacer(),
                    ElevatedButton(
                      onPressed: _export,
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Bee.orange,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24))),
                      child: const Text('Ekspor'),
                    ),
                  ]),
                  TextButton(
                    onPressed: _delete,
                    child: const Text('Hapus Sesi',
                        style: TextStyle(
                            color: Colors.red, fontWeight: FontWeight.w700)),
                  ),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _starredChip() => Padding(
        padding: const EdgeInsets.only(right: 6),
        child: GestureDetector(
          onTap: () => setState(() => _onlyStarred = !_onlyStarred),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: _onlyStarred ? Bee.orange : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: _onlyStarred ? Bee.orange : Bee.stone),
            ),
            child: Row(children: [
              Icon(
                _onlyStarred ? Icons.star : Icons.star_border,
                size: 14,
                color: _onlyStarred ? Colors.white : Bee.orange,
              ),
              const SizedBox(width: 4),
              Text(
                'Berbintang',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight:
                      _onlyStarred ? FontWeight.w700 : FontWeight.normal,
                  color: _onlyStarred ? Colors.white : Bee.ink,
                ),
              ),
            ]),
          ),
        ),
      );

  Widget _chip(String label, bool selected, Color color, VoidCallback onTap) =>
      Padding(
        padding: const EdgeInsets.only(right: 6),
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? Bee.ink : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Bee.stone),
            ),
            child: Row(children: [
              if (label != 'Semua') ...[
                CircleAvatar(radius: 3, backgroundColor: color),
                const SizedBox(width: 5),
              ],
              Text(label,
                  style: TextStyle(
                      fontSize: 12,
                      color: selected ? Colors.white : Bee.ink)),
            ]),
          ),
        ),
      );

  Widget _highlighted(String text, String query, TextStyle style) {
    if (query.isEmpty) return Text(text, style: style);
    final matches =
        RegExp(RegExp.escape(query), caseSensitive: false).allMatches(text);
    if (matches.isEmpty) return Text(text, style: style);

    final spans = <TextSpan>[];
    var last = 0;
    for (final m in matches) {
      if (m.start > last) {
        spans.add(TextSpan(text: text.substring(last, m.start)));
      }
      spans.add(TextSpan(
        text: text.substring(m.start, m.end),
        style: TextStyle(
          backgroundColor: Bee.orange.withAlpha(70),
          fontWeight: FontWeight.w800,
        ),
      ));
      last = m.end;
    }
    if (last < text.length) spans.add(TextSpan(text: text.substring(last)));
    return Text.rich(TextSpan(style: style, children: spans));
  }

  Widget _segmentCard(Segment g) {
    final editing = _editingId == g.id;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: BeeCard(
        onTap: editing
            ? null
            : () => setState(() {
                  _editingId = g.id;
                  _edit.text = g.text;
                }),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text('[${_segmentRangeFor(g)}]',
                style: TextStyle(fontSize: 11, color: Bee.ink.withAlpha(150))),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                  color: g.speaker.color.withAlpha(40),
                  borderRadius: BorderRadius.circular(10)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                CircleAvatar(radius: 3, backgroundColor: g.speaker.color),
                const SizedBox(width: 4),
                Text(g.speaker.name,
                    style: const TextStyle(
                        fontSize: 11, fontWeight: FontWeight.w700)),
              ]),
            ),
            const Spacer(),
            InkWell(
              onTap: () => setState(() => g.starred = !g.starred),
              child: Icon(g.starred ? Icons.star : Icons.star_border,
                  size: 20, color: Bee.orange),
            ),
          ]),
          const SizedBox(height: 6),
          if (editing) ...[
            TextField(
              controller: _edit,
              autofocus: true,
              maxLines: null,
              decoration: const InputDecoration(
                  isDense: true, border: InputBorder.none),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton(
                onPressed: () => setState(() {
                  g.text = _edit.text.trim();
                  _editingId = null;
                }),
                style: ElevatedButton.styleFrom(
                    backgroundColor: Bee.ink,
                    foregroundColor: Colors.white,
                    visualDensity: VisualDensity.compact),
                child: const Text('Simpan'),
              ),
            ),
          ] else
            _highlighted(
              g.text,
              _search.text.trim(),
              const TextStyle(fontSize: 13.5, height: 1.35),
            ),
        ]),
      ),
    );
  }
}

class SessionStatsScreen extends StatelessWidget {
  const SessionStatsScreen({super.key, required this.session});
  final Session session;

  String _formatThousand(int n) {
    final str = n.toString();
    final buf = StringBuffer();
    for (var i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) buf.write('.');
      buf.write(str[i]);
    }
    return buf.toString();
  }

  String _speakerKey(Speaker sp) => sp.name.trim().toLowerCase();

  @override
  Widget build(BuildContext context) {
    final totalDuration = session.duration.inSeconds > 0
        ? session.duration
        : (session.segments.isNotEmpty
            ? session.segments.last.at
            : Duration.zero);

    final keyToSpeaker = <String, Speaker>{};
    final orderedKeys = <String>[];

    for (final sp in session.speakers) {
      final k = _speakerKey(sp);
      if (!keyToSpeaker.containsKey(k)) {
        keyToSpeaker[k] = sp;
        orderedKeys.add(k);
      }
    }

    final wordMap = <String, int>{for (final k in orderedKeys) k: 0};
    final secondMap = <String, int>{for (final k in orderedKeys) k: 0};

    for (var i = 0; i < session.segments.length; i++) {
      final g = session.segments[i];
      final k = _speakerKey(g.speaker);
      if (!keyToSpeaker.containsKey(k)) {
        keyToSpeaker[k] = g.speaker;
        orderedKeys.add(k);
        wordMap[k] = 0;
        secondMap[k] = 0;
      }

      final startSec = g.at.inSeconds;
      final endSec = (i + 1 < session.segments.length)
          ? session.segments[i + 1].at.inSeconds
          : totalDuration.inSeconds;
      final segSec = endSec > startSec ? (endSec - startSec) : 0;

      final wc = g.text
          .trim()
          .split(RegExp(r'\s+'))
          .where((w) => w.isNotEmpty)
          .length;

      wordMap[k] = (wordMap[k] ?? 0) + wc;
      secondMap[k] = (secondMap[k] ?? 0) + segSec;
    }

    final keysSorted = orderedKeys.toList()
      ..sort(
        (a, b) => (secondMap[b] ?? 0).compareTo(secondMap[a] ?? 0),
      );

    final totalWords = wordMap.values.fold<int>(0, (a, b) => a + b);
    final totalSpeakerSec = secondMap.values.fold<int>(0, (a, b) => a + b);
    final totalSegments = session.segments.length;
    final starredCount = session.segments.where((g) => g.starred).length;

    return Scaffold(
      body: BeeBackground(
        child: SafeArea(
          child: MobileFrame(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 20, 6),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back),
                      ),
                      const Expanded(
                        child: Text(
                          'Statistik Sesi',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.2,
                          ),
                        ),
                      ),
                      const SizedBox(width: 48),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 6, 20, 16),
                    children: [
                      BeeCard(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 18, vertical: 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                color: Bee.yellow.withAlpha(110),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.trending_up_rounded,
                                color: Bee.orange,
                                size: 26,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              session.title,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              session.interviewer.trim().isEmpty
                                  ? session.dateLabel
                                  : '${session.dateLabel} · ${session.interviewer}',
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Bee.ink.withAlpha(165),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _metricBox(
                              icon: Icons.timer_outlined,
                              iconBg: Bee.yellow.withAlpha(110),
                              iconColor: Bee.ink,
                              value: mmss(totalDuration),
                              label: 'Total Durasi',
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _metricBox(
                              icon: Icons.edit_note_rounded,
                              iconBg: Bee.orange.withAlpha(35),
                              iconColor: Bee.orange,
                              value: _formatThousand(totalWords),
                              label: 'Total Kata',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _miniStatCard(
                              title: '$totalSegments Segmen',
                              subtitle: 'Catatan transkrip',
                              icon: Icons.subject_rounded,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _miniStatCard(
                              title: '$starredCount Berbintang',
                              subtitle: 'Kutipan penting',
                              icon: Icons.star_rounded,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      BeeCard(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text(
                              'Waktu Bicara per Peserta',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 14),
                            if (keysSorted.isEmpty)
                              Text(
                                'Belum ada data pembicara.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: Bee.ink.withAlpha(155),
                                ),
                              )
                            else
                              for (final k in keysSorted)
                                _speakerRow(
                                  speaker: keyToSpeaker[k]!,
                                  wordCount: wordMap[k] ?? 0,
                                  speakerSeconds: secondMap[k] ?? 0,
                                  totalSeconds: totalSpeakerSec > 0
                                      ? totalSpeakerSec
                                      : totalDuration.inSeconds,
                                ),
                            const Divider(height: 16),
                            Text(
                              'Estimasi waktu bicara dihitung dari akumulasi rentang segmen tiap peserta.',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: Bee.ink.withAlpha(145),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                  child: PrimaryButton(
                    'Kembali ke Tinjau Transkrip',
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _metricBox({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String value,
    required String label,
  }) {
    return BeeCard(
      padding: const EdgeInsets.fromLTRB(14, 14, 12, 14),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  value,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: Bee.ink.withAlpha(160),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniStatCard({
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    return BeeCard(
      padding: const EdgeInsets.fromLTRB(18, 11, 16, 11),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Bee.orange),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  title,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    color: Bee.ink.withAlpha(155),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _speakerRow({
    required Speaker speaker,
    required int wordCount,
    required int speakerSeconds,
    required int totalSeconds,
  }) {
    final ratio = totalSeconds <= 0
        ? 0.0
        : (speakerSeconds / totalSeconds).clamp(0.0, 1.0);
    final pct = (ratio * 100).round();
    final estDuration = Duration(seconds: speakerSeconds);

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CircleAvatar(radius: 4.5, backgroundColor: speaker.color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        speaker.name,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Text(
                      '${mmss(estDuration)} · $wordCount kata',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Bee.ink.withAlpha(165),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: ratio,
                    minHeight: 6,
                    backgroundColor: Bee.stone.withAlpha(45),
                    valueColor: AlwaysStoppedAnimation(speaker.color),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 40,
            child: Text(
              '$pct%',
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}