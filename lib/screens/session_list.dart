import 'package:flutter/material.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'review.dart';
import 'session_prep.dart';

class SessionListScreen extends StatelessWidget {
  const SessionListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = SessionStore.instance;
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final sessions = store.sessions;
        final empty = sessions.isEmpty;
        return Scaffold(
          backgroundColor: empty ? Bee.yellow : Bee.cream,
          floatingActionButton: NewSessionFab(
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const SessionPrepScreen())),
          ),
          body: empty
              ? Container(
                  decoration: const BoxDecoration(
                    gradient: RadialGradient(
                      colors: [Color(0xFFF8F3E0), Color(0xFFFCFBBA)],
                      radius: 0.85,
                    ),
                  ),
                  child: SafeArea(
                    child: _buildBody(context, sessions, empty),
                  ),
                )
              : BeeBackground(
                  child: SafeArea(
                    child: _buildBody(context, sessions, empty),
                  ),
                ),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, List<Session> sessions, bool empty) =>
      MobileFrame(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
              children: [
                const BrandHeader(),
                const SizedBox(height: 28),
                const Text('Daftar Sesi',
                    style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.8)),
                const SizedBox(height: 4),
                Text('Kelola hasil wawancara dan diskusi.',
                    style: TextStyle(color: Bee.ink.withAlpha(190))),
                const SizedBox(height: 20),
                if (empty) const _EmptyState() else ...[
                  const _OfflineBanner(),
                  const SizedBox(height: 20),
                  Row(children: [
                    const Text('Sesi terakhir',
                        style: TextStyle(
                            fontSize: 17, fontWeight: FontWeight.w700)),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12)),
                      child: Text('${sessions.length} sesi',
                          style: const TextStyle(fontSize: 12)),
                    ),
                  ]),
                  const SizedBox(height: 10),
                  for (final s in sessions)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _SessionTile(session: s),
                    ),
                ],
              ],
            ),
          );
}

class _OfflineBanner extends StatelessWidget {
  const _OfflineBanner();

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF2D2824), Color(0xFF3E3731)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Bee.ink.withAlpha(35),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                  color: Bee.orange, borderRadius: BorderRadius.circular(8)),
              child: const Icon(Icons.graphic_eq,
                  size: 16, color: Colors.white),
            ),
            const SizedBox(width: 8),
            const Text('Mode luring',
                style: TextStyle(color: Colors.white70, fontSize: 12)),
            const Spacer(),
            const WaveBars(count: 10),
          ]),
          const SizedBox(height: 14),
          const Text('Siap merekam tanpa internet',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          const Text('Transkripsi dibuat langsung di perangkat.',
              style: TextStyle(color: Colors.white70, fontSize: 12)),
        ]),
      );
}

class _SessionTile extends StatelessWidget {
  const _SessionTile({required this.session});
  final Session session;

  @override
  Widget build(BuildContext context) => BeeCard(
        onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => ReviewScreen(session: session))),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
                color: Bee.orange.withAlpha(40),
                borderRadius: BorderRadius.circular(8)),
            child: const Icon(Icons.description_outlined,
                size: 18, color: Bee.orange),
          ),
          const SizedBox(width: 12),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(session.title,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 15)),
              const SizedBox(height: 2),
              Text(session.dateLabel,
                  style: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w600)),
              Text(session.meta,
                  style: TextStyle(
                      fontSize: 12, color: Bee.ink.withAlpha(170))),
            ]),
          ),
          const Icon(Icons.chevron_right, color: Bee.stone),
        ]),
      );
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 60),
        child: Column(children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
                color: Bee.stone.withAlpha(90), shape: BoxShape.circle),
            child: const Icon(Icons.graphic_eq, size: 54, color: Bee.orange),
          ),
          const SizedBox(height: 20),
          const Text('Belum ada sesi',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text(
            'Mulai sesi pertama untuk merekam dan\nmenyalin percakapan tanpa internet.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Bee.ink.withAlpha(190), fontSize: 13),
          ),
        ]),
      );
}
