import 'dart:async';
import 'package:flutter/material.dart';
import '../models.dart';
import '../services/transcription_service.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'review.dart';

class LiveTranscriptionScreen extends StatefulWidget {
  const LiveTranscriptionScreen({super.key, required this.draft, this.service});
  final Session draft;

  /// Isi dengan implementasi model asli. Default: data palsu.
  final TranscriptionService? service;

  @override
  State<LiveTranscriptionScreen> createState() =>
      _LiveTranscriptionScreenState();
}

class _LiveTranscriptionScreenState extends State<LiveTranscriptionScreen> {
  late final TranscriptionService _service =
      widget.service ?? FakeTranscriptionService();
  final _scroll = ScrollController();
  final List<Segment> _segments = [];
  late Speaker _active = widget.draft.speakers.first;
  Duration _elapsed = Duration.zero;
  Timer? _timer;
  StreamSubscription<TranscriptChunk>? _sub;
  String? _partial;
  DateTime? _partialAt;
  double? _latency;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1),
        (_) => setState(() => _elapsed += const Duration(seconds: 1)));
    _sub = _service.start().listen(_onChunk);
  }

  void _onChunk(TranscriptChunk c) {
    setState(() {
      if (!c.isFinal) {
        _partial = c.text;
        _partialAt = DateTime.now();
      } else {
        if (_partialAt != null) {
          _latency =
              DateTime.now().difference(_partialAt!).inMilliseconds / 1000;
        }
        _partial = null;
        _segments.add(Segment(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          at: _elapsed,
          speaker: _active,
          text: c.text,
        ));
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
      }
    });
  }

  String _rangeLabel(Segment g) {
  final idx = _segments.indexOf(g);
  if (idx < 0) return mmss(g.at);
  if (idx + 1 < _segments.length) {
    return '${mmss(g.at)} - ${mmss(_segments[idx + 1].at)}';
  }
  return '${mmss(g.at)} - ...';
}

  Future<void> _halt() async {
    _timer?.cancel();
    await _sub?.cancel();
    await _service.stop();
  }

  Future<void> _finish() async {
    await _halt();
    final d = widget.draft;
    final session = Session(
      id: d.id,
      title: d.title,
      interviewer: d.interviewer,
      speakers: d.speakers,
      segments: _segments,
      date: d.date,
      duration: _elapsed,
    );
    SessionStore.instance.add(session);
    if (!mounted) return;
    Navigator.pushReplacement(context,
        MaterialPageRoute(builder: (_) => ReviewScreen(session: session)));
  }

  @override
  void dispose() {
    _timer?.cancel();
    _sub?.cancel();
    _service.stop();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Bee.ink,
        body: MobileFrame(
          child: SafeArea(
          child: Column(children: [
            _header(),
            _durationCard(),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
              child: Row(children: [
                const Text('Transkrip langsung',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w700)),
                const Spacer(),
                const OfflineChip(label: 'Luring', dark: true),
              ]),
            ),
            Expanded(child: _list()),
            _speakerPanel(),
          ]),
        ),
        ),
      );

  Widget _header() => Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: Row(children: [
          _RoundBtn(
              icon: Icons.arrow_back,
              color: Bee.orange.withAlpha(60),
              onTap: () async {
                await _halt();
                if (mounted) Navigator.pop(context);
              }),
          const SizedBox(width: 12),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(widget.draft.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800)),
              Text(widget.draft.kind,
                  style: const TextStyle(color: Colors.white60, fontSize: 12)),
            ]),
          ),
          _RoundBtn(
              icon: Icons.stop, color: Bee.orange.withAlpha(110), onTap: _finish),
        ]),
      );

  Widget _durationCard() => Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white24)),
        child: Row(children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Durasi',
                style: TextStyle(color: Colors.white60, fontSize: 11)),
            Text(mmss(_elapsed),
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.w800)),
          ]),
          const Spacer(),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(14)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const WaveBars(count: 4),
                const SizedBox(width: 6),
                Text(_partial == null ? 'Mendengarkan' : 'Memproses',
                    style: const TextStyle(color: Colors.white, fontSize: 11)),
              ]),
            ),
            const SizedBox(height: 4),
            Text(
                _latency == null
                    ? 'Jeda –'
                    : 'Jeda ${_latency!.toStringAsFixed(1).replaceAll('.', ',')} dtk',
                style: const TextStyle(color: Colors.white60, fontSize: 11)),
          ]),
        ]),
      );

  Widget _list() => ListView(
        controller: _scroll,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          for (final s in _segments)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Text('[${_rangeLabel(s)}]',
                          style: const TextStyle(
                              color: Colors.white54, fontSize: 11)),
                      const SizedBox(width: 8),
                      CircleAvatar(radius: 3, backgroundColor: s.speaker.color),
                      const SizedBox(width: 6),
                      Text(s.speaker.name,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w700)),
                    ]),
                    const SizedBox(height: 2),
                    Text(s.text,
                        style: const TextStyle(
                            color: Colors.white, fontSize: 14, height: 1.35)),
                  ]),
            ),
          if (_partial != null)
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.white24)),
              child:
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Text('[${mmss(_elapsed)} - ...]',
                      style: const TextStyle(
                          color: Colors.white54, fontSize: 11)),
                  const SizedBox(width: 8),
                  CircleAvatar(radius: 3, backgroundColor: _active.color),
                  const SizedBox(width: 6),
                  Text(_active.name,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700)),
                  const Spacer(),
                  const Text('Memproses',
                      style: TextStyle(color: Colors.white54, fontSize: 11)),
                ]),
                const SizedBox(height: 4),
                Text(_partial!,
                    style: const TextStyle(
                        color: Colors.white60,
                        fontStyle: FontStyle.italic,
                        fontSize: 14)),
              ]),
            ),
        ],
      );

  Widget _speakerPanel() => Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
        decoration: const BoxDecoration(
            color: Bee.cream,
            borderRadius: BorderRadius.vertical(top: Radius.circular(18))),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Row(children: [
            const Text('Pembicara',
                style: TextStyle(fontWeight: FontWeight.w800)),
            const Spacer(),
            Text('Aktif: ${_active.name}',
                style: const TextStyle(
                    color: Bee.orange,
                    fontWeight: FontWeight.w700,
                    fontSize: 12)),
          ]),
          const SizedBox(height: 8),
          Row(children: [
            for (final s in widget.draft.speakers)
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _active = s),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: s.tint,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                          color: s == _active ? Bee.orange : Colors.transparent,
                          width: 2),
                    ),
                    child: Column(children: [
                      Icon(s == _active ? Icons.graphic_eq : Icons.person_outline,
                          size: 18),
                      const SizedBox(height: 2),
                      Text(s.name,
                          style: const TextStyle(
                              fontSize: 11, fontWeight: FontWeight.w600)),
                    ]),
                  ),
                ),
              ),
          ]),
        ]),
      );
}

class _RoundBtn extends StatelessWidget {
  const _RoundBtn({required this.icon, required this.color, required this.onTap});
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
      );
}
