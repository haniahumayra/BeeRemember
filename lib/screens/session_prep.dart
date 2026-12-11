import 'package:flutter/material.dart';
import 'package:record/record.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'live_transcription.dart';

class SessionPrepScreen extends StatefulWidget {
  const SessionPrepScreen({super.key});

  @override
  State<SessionPrepScreen> createState() => _SessionPrepScreenState();
}

class _SessionPrepScreenState extends State<SessionPrepScreen> {
  static const maxSpeakers = 5;
  final _title = TextEditingController();
  final _interviewer = TextEditingController();
  final List<Speaker> _speakers = [];
  bool _consent = false;

  bool get _ready =>
      _consent && _title.text.trim().isNotEmpty && _speakers.isNotEmpty;

  @override
  void dispose() {
    _title.dispose();
    _interviewer.dispose();
    super.dispose();
  }

  Future<void> _addSpeaker() async {
    if (_speakers.length >= maxSpeakers) return;
    final name = TextEditingController();
    final role = TextEditingController();
    final ok = await showDialog<bool>(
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
                    child: const Icon(Icons.person_add_alt_1,
                        size: 20, color: Bee.orange),
                  ),
                  const SizedBox(width: 10),
                  const Text('Tambah Narasumber',
                      style:
                          TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                ]),
                const SizedBox(height: 16),
                TextField(
                  controller: name,
                  autofocus: true,
                  decoration: InputDecoration(
                    labelText: 'Nama',
                    hintText: 'Contoh: Budi Santoso',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Bee.stone.withAlpha(120)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Bee.stone.withAlpha(120)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Bee.orange, width: 1.5),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: role,
                  decoration: InputDecoration(
                    labelText: 'Peran',
                    hintText: 'Contoh: Mahasiswa / Narasumber',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Bee.stone.withAlpha(120)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Bee.stone.withAlpha(120)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Bee.orange, width: 1.5),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: const Text('Batal',
                        style: TextStyle(color: Bee.ink)),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Bee.orange,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Tambah',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
    if (ok == true && name.text.trim().isNotEmpty) {
      setState(() => _speakers.add(Speaker(
          name.text.trim(),
          role.text.trim().isEmpty ? 'Narasumber' : role.text.trim(),
          _nextColorIndex())));
    }
  }

  int _nextColorIndex() {
    final used = _speakers.map((s) => s.colorIndex).toSet();
    for (var i = 0; i < maxSpeakers; i++) {
      if (!used.contains(i)) return i;
    }
    return 0;
  }

  void _start() {
    final interviewerName = _interviewer.text.trim();
    final allSpeakers = <Speaker>[
      if (interviewerName.isNotEmpty)
        Speaker(interviewerName, 'Pewawancara', _speakers.length),
      ..._speakers,
    ];
    final draft = Session(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: _title.text.trim(),
      interviewer: interviewerName,
      speakers: allSpeakers,
      segments: [],
      date: DateTime.now(),
      duration: Duration.zero,
    );
    Navigator.pushReplacement(context,
        MaterialPageRoute(builder: (_) => LiveTranscriptionScreen(draft: draft)));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: BeeBackground(
        child: SafeArea(
          child: MobileFrame(
          child: Column(children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                children: [
                  Row(children: [
                    IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back)),
                    const Text('Persiapan Sesi',
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w800)),
                  ]),
                  const SizedBox(height: 12),
                  Row(children: [
                    Expanded(
                        child: _Field(
                            label: 'Judul sesi',
                            controller: _title,
                            onChanged: (_) => setState(() {}))),
                    const SizedBox(width: 10),
                    Expanded(
                        child: _Field(
                            label: 'Nama pewawancara',
                            controller: _interviewer)),
                  ]),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Bee.yellow.withAlpha(120),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Bee.stone),
                    ),
                    child: Column(children: [
                      Row(children: [
                        const Text('Narasumber',
                            style: TextStyle(
                                fontWeight: FontWeight.w800, fontSize: 16)),
                        const Spacer(),
                        Text('${_speakers.length}/$maxSpeakers',
                            style: const TextStyle(fontSize: 12)),
                        const SizedBox(width: 10),
                        if (_speakers.length < maxSpeakers)
                          InkWell(
                            onTap: _addSpeaker,
                            child: const Row(children: [
                              Icon(Icons.add, size: 14),
                              Text(' Tambah narasumber',
                                  style: TextStyle(fontSize: 12)),
                            ]),
                          ),
                      ]),
                      const SizedBox(height: 8),
                      for (final s in _speakers)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: BeeCard(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            child: Row(children: [
                              CircleAvatar(radius: 4, backgroundColor: s.color),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(s.name,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w700)),
                                      Text(s.role,
                                          style: TextStyle(
                                              fontSize: 11,
                                              color: Bee.ink.withAlpha(160))),
                                    ]),
                              ),
                              InkWell(
                                onTap: () =>
                                    setState(() => _speakers.remove(s)),
                                child: const Icon(Icons.close,
                                    size: 16, color: Bee.stone),
                              ),
                            ]),
                          ),
                        ),
                      const _MicCheck(),
                    ]),
                  ),
                  const SizedBox(height: 14),
                  Row(children: [
                    Checkbox(
                        value: _consent,
                        activeColor: Bee.orange,
                        onChanged: (v) =>
                            setState(() => _consent = v ?? false)),
                    const Expanded(
                        child: Text(
                            'Narasumber telah menyetujui untuk direkam',
                            style: TextStyle(fontSize: 13))),
                  ]),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: PrimaryButton('Mulai Wawancara',
                  onPressed: _ready ? _start : null),
            ),
          ]),
          ),
        ),
      ),
    );
}

class _Field extends StatelessWidget {
  const _Field(
      {required this.label, required this.controller, this.onChanged});
  final String label;
  final TextEditingController controller;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Bee.stone.withAlpha(80)),
          boxShadow: [
            BoxShadow(
              color: Bee.ink.withAlpha(8),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label,
              style: TextStyle(fontSize: 11, color: Bee.ink.withAlpha(160))),
          TextField(
            controller: controller,
            onChanged: onChanged,
            style: const TextStyle(fontWeight: FontWeight.w700),
            decoration: const InputDecoration(
                isDense: true,
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 6)),
          ),
        ]),
      );
}

/// Cek & pilih mikrofon secara interaktif.
class _MicCheck extends StatefulWidget {
  const _MicCheck();

  @override
  State<_MicCheck> createState() => _MicCheckState();
}

class _MicCheckState extends State<_MicCheck> {
  final _recorder = AudioRecorder();
  List<InputDevice> _devices = [];
  InputDevice? _selected;
  bool _loading = true;
  bool _hasPermission = false;
  bool _testing = true;

  @override
  void initState() {
    super.initState();
    _loadDevices();
  }

  @override
  void dispose() {
    _recorder.dispose();
    super.dispose();
  }

  Future<void> _loadDevices() async {
    setState(() => _loading = true);
    try {
      final ok = await _recorder.hasPermission();
      final list = ok ? await _recorder.listInputDevices() : <InputDevice>[];
      if (!mounted) return;
      setState(() {
        _hasPermission = ok;
        _devices = list;
        if (list.isNotEmpty &&
            (_selected == null || !list.any((d) => d.id == _selected!.id))) {
          _selected = list.first;
        }
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  Future<void> _pickMic() async {
    await _loadDevices();
    if (!mounted) return;
    final picked = await showModalBottomSheet<InputDevice>(
      context: context,
      backgroundColor: Bee.cream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Row(children: [
              const Text('Pilih Mikrofon Perangkat',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.refresh, size: 20),
                onPressed: () {
                  Navigator.pop(ctx);
                  _loadDevices();
                },
              ),
            ]),
            const SizedBox(height: 8),
            if (!_hasPermission)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Text(
                    'Izin mikrofon diperlukan untuk menampilkan daftar perangkat.'),
              )
            else if (_devices.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Text('Tidak ada perangkat mikrofon terdeteksi.'),
              )
            else
              for (final d in _devices)
                ListTile(
                  leading: Icon(
                    Icons.mic,
                    color: d.id == _selected?.id ? Bee.orange : Bee.ink,
                  ),
                  title: Text(
                    d.label.isEmpty ? 'Mikrofon (${d.id})' : d.label,
                    style: TextStyle(
                        fontWeight: d.id == _selected?.id
                            ? FontWeight.w700
                            : FontWeight.w500),
                  ),
                  trailing: d.id == _selected?.id
                      ? const Icon(Icons.check_circle, color: Bee.orange)
                      : null,
                  onTap: () => Navigator.pop(ctx, d),
                ),
          ]),
        ),
      ),
    );
    if (picked != null) setState(() => _selected = picked);
  }

  String get _micLabel {
    if (_loading) return 'Mendeteksi mikrofon...';
    if (!_hasPermission) return 'Izinkan akses mikrofon';
    if (_selected != null) {
      return _selected!.label.isEmpty ? 'Mikrofon Perangkat' : _selected!.label;
    }
    return 'Cek mikrofon';
  }

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(top: 4),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
            color: Bee.ink, borderRadius: BorderRadius.circular(12)),
        child: Column(children: [
          Row(children: [
            InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => setState(() => _testing = !_testing),
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                    color: _testing ? Bee.orange : Colors.white24,
                    borderRadius: BorderRadius.circular(8)),
                child: Icon(_testing ? Icons.mic : Icons.mic_off,
                    size: 16, color: Colors.white),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: InkWell(
                onTap: _pickMic,
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Flexible(
                          child: Text(_micLabel,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13)),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.keyboard_arrow_down,
                            size: 16, color: Colors.white70),
                      ]),
                      Text(
                          _testing
                              ? 'Suara terdeteksi'
                              : 'Ketuk ikon mic untuk uji',
                          style: const TextStyle(
                              color: Colors.white60, fontSize: 11)),
                    ]),
              ),
            ),
            WaveBars(count: 14, animate: _testing),
          ]),
        ]),
      );
}
