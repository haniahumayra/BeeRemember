import 'dart:async';

class TranscriptChunk {
  const TranscriptChunk({required this.text, required this.isFinal});
  final String text;

  /// false = hasil sementara ("Memproses"), true = kalimat final.
  final bool isFinal;
}

/// Kontrak antara UI dan model ASR.
/// Teman kamu cukup membuat kelas baru yang `implements TranscriptionService`
/// (mis. WhisperTranscriptionService via FFI ke whisper.cpp), lalu ganti
/// `FakeTranscriptionService()` di LiveTranscriptionScreen. UI tidak perlu diubah.
abstract class TranscriptionService {
  Stream<TranscriptChunk> start();
  Future<void> stop();
}

/// Data palsu supaya UI bisa dicoba tanpa model.
class FakeTranscriptionService implements TranscriptionService {
  bool _running = false;

  static const _samples = [
    'Menurut saya, repositori kampus belum banyak dipakai mahasiswa.',
    'Saya biasanya cari dulu lewat Google Scholar, baru cek akses kampus.',
    'Proses masuk dengan akun kampus dari luar jaringan masih membingungkan.',
    'Mungkin perlu panduan singkat di halaman depan perpustakaan.',
  ];

  @override
  Stream<TranscriptChunk> start() async* {
    _running = true;
    var i = 0;
    while (_running) {
      await Future.delayed(const Duration(seconds: 3));
      if (!_running) break;
      final t = _samples[i % _samples.length];
      yield TranscriptChunk(text: t, isFinal: false);
      await Future.delayed(const Duration(milliseconds: 1200));
      if (!_running) break;
      yield TranscriptChunk(text: t, isFinal: true);
      i++;
    }
  }

  @override
  Future<void> stop() async => _running = false;
}
