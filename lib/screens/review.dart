import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
  Speaker? _filter; // null = Semua
  String? _editingId;

  Session get s => widget.session;

  List<Segment> get _visible => s.segments.where((g) {
        if (_filter != null && g.speaker != _filter) return false;
        final q = _search.text.trim().toLowerCase();
        return q.isEmpty || g.text.toLowerCase().contains(q);
      }).toList();

  String get _plainText => [
        s.title,
        '${s.dateLabel} · ${s.interviewer}',
        '',
        for (final g in s.segments) '[${mmss(g.at)}] ${g.speaker.name}: ${g.text}',
      ].join('\n');

  @override
  void dispose() {
    _search.dispose();
    _edit.dispose();
    super.dispose();
  }

  void _stats() {
    final words = <Speaker, int>{};
    for (final g in s.segments) {
      words[g.speaker] =
          (words[g.speaker] ?? 0) + g.text.split(RegExp(r'\s+')).length;
    }
    final total = words.values.fold<int>(0, (a, b) => a + b);
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Bee.cream,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Bee.orange.withAlpha(25),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.bar_chart_rounded,
                        size: 20, color: Bee.orange),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Statistik Sesi',
                          style: TextStyle(
                              fontSize: 17, fontWeight: FontWeight.w700)),
                      Text('${s.segments.length} segmen · $total kata',
                          style: TextStyle(
                              fontSize: 12, color: Bee.ink.withAlpha(160))),
                    ],
                  ),
                ]),
                const SizedBox(height: 16),
                for (final e in words.entries)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          CircleAvatar(radius: 4, backgroundColor: e.key.color),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(e.key.name,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600, fontSize: 13)),
                          ),
                          Text('${e.value} kata',
                              style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Bee.ink.withAlpha(180))),
                        ]),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: total == 0 ? 0 : e.value / total,
                            minHeight: 6,
                            backgroundColor: Bee.stone.withAlpha(50),
                            valueColor: AlwaysStoppedAnimation(e.key.color),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 4),
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(ctx),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Bee.orange,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Tutup',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _export() async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Bee.cream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('Ekspor Transkrip',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            ListTile(
              leading: const Icon(Icons.description_outlined, color: Bee.orange),
              title: const Text('Unduh sebagai .txt'),
              subtitle: const Text('Teks polos, ringan & universal'),
              onTap: () async {
                Navigator.pop(ctx);
                final slug = s.title.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_');
                final downloaded = await downloadTextFile(
                  '${slug.isEmpty ? 'transkrip' : slug}.txt',
                  _plainText,
                  'text/plain',
                );
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(downloaded
                      ? 'File .txt berhasil diunduh'
                      : 'Teks disalin ke papan klip'),
                ));
              },
            ),
            ListTile(
              leading: const Icon(Icons.article_outlined, color: Bee.orange),
              title: const Text('Unduh sebagai .doc'),
              subtitle: const Text('Bisa langsung dibuka di Word / Google Docs'),
              onTap: () async {
                Navigator.pop(ctx);
                final slug = s.title.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_');
                final html = '''
<html><head><meta charset="utf-8"><title>${s.title}</title></head>
<body style="font-family: Arial, sans-serif; line-height: 1.5;">
<h2>${s.title}</h2>
<p><b>Tanggal:</b> ${s.dateLabel} &middot; <b>Pewawancara:</b> ${s.interviewer}</p>
<hr/>
${s.segments.map((g) => '<p><b>[${mmss(g.at)}] ${g.speaker.name}:</b> ${g.text}</p>').join('\n')}
</body></html>''';
                final downloaded = await downloadTextFile(
                  '${slug.isEmpty ? 'transkrip' : slug}.doc',
                  html,
                  'application/msword',
                );
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(downloaded
                      ? 'File .doc berhasil diunduh'
                      : 'Teks disalin ke papan klip'),
                ));
              },
            ),
            ListTile(
              leading: const Icon(Icons.copy, color: Bee.ink),
              title: const Text('Salin ke papan klip'),
              onTap: () async {
                Navigator.pop(ctx);
                await Clipboard.setData(ClipboardData(text: _plainText));
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('Transkrip disalin ke papan klip')));
              },
            ),
          ]),
        ),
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
              child: const Text('Hapus',
                  style: TextStyle(color: Colors.red))),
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
                    borderSide: BorderSide(color: Bee.stone.withAlpha(80))),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Bee.orange, width: 1.5)),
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
                _chip('Semua', _filter == null, Bee.ink,
                    () => setState(() => _filter = null)),
                for (final sp in s.speakers)
                  _chip(sp.name, _filter == sp, sp.color,
                      () => setState(() => _filter = sp)),
              ],
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? const Center(child: Text('Tidak ada hasil.'))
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
            Text('[${mmss(g.at)}]',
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
            Text(g.text, style: const TextStyle(fontSize: 13.5, height: 1.35)),
        ]),
      ),
    );
  }
}
