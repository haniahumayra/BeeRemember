# BeeRemember (frontend)

Frontend Flutter sesuai desain Figma. Belum ada model: UI memakai `FakeTranscriptionService`.

## Menjalankan
1. Di folder ini jalankan `flutter create . --platforms=android` (membuat folder android/ tanpa menimpa lib/ dan pubspec.yaml).
2. `flutter pub get` lalu `flutter run`.

## Menyambung model teman kamu
Buat kelas yang `implements TranscriptionService` (lib/services/transcription_service.dart),
kirim `TranscriptChunk(text, isFinal)` dari stream `start()`, lalu berikan ke
`LiveTranscriptionScreen(draft: ..., service: WhisperTranscriptionService())`.

## Placeholder yang masih perlu diganti
- Cek mikrofon (session_prep.dart): bar statis, belum baca level mic.
- Penyimpanan sesi (store.dart): masih in-memory.
- Ekspor (review.dart): baru salin ke clipboard.
