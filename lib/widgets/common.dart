import 'package:flutter/material.dart';
import '../theme.dart';

class OfflineChip extends StatelessWidget {
  const OfflineChip({super.key, this.label = 'Offline', this.dark = false});
  final String label;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final c = dark ? Colors.white70 : Bee.ink.withAlpha(180);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: Bee.stone),
        borderRadius: BorderRadius.circular(20),
        color: dark ? Colors.white.withAlpha(20) : Colors.white.withAlpha(150),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.wifi_off, size: 13, color: c),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(fontSize: 12, color: c)),
      ]),
    );
  }
}

class BrandHeader extends StatelessWidget {
  const BrandHeader({super.key});

  @override
  Widget build(BuildContext context) => Row(children: [
        Container(
          width: 34,
          height: 34,
          padding: const EdgeInsets.all(3),
          decoration: const BoxDecoration(
              color: Bee.yellow, shape: BoxShape.circle),
          child: ClipOval(
            child: Image.asset('assets/logo.png', fit: BoxFit.contain),
          ),
        ),
        const SizedBox(width: 8),
        const Text('BeeRemember',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        const Spacer(),
        const OfflineChip(),
      ]);
}

/// Latar belakang bergelombang dari aset desain.
class BeeBackground extends StatelessWidget {
  const BeeBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
        decoration: const BoxDecoration(
          color: Bee.cream,
          image: DecorationImage(
            image: AssetImage('assets/background.png'),
            fit: BoxFit.cover,
            opacity: 0.1,
          ),
        ),
        child: child,
      );
}

class BeeCard extends StatelessWidget {
  const BeeCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(12),
    this.color = Colors.white,
  });
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Bee.stone.withAlpha(70)),
          boxShadow: [
            BoxShadow(
              color: Bee.ink.withAlpha(10),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onTap,
            child: Padding(padding: padding, child: child),
          ),
        ),
      );
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton(this.label, {super.key, this.onPressed, this.icon});
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        height: 54,
        child: ElevatedButton.icon(
          onPressed: onPressed,
          icon: icon == null ? const SizedBox.shrink() : Icon(icon, size: 20),
          label: Text(label,
              style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.2)),
          style: ElevatedButton.styleFrom(
            backgroundColor: Bee.orange,
            foregroundColor: Colors.white,
            disabledBackgroundColor: Bee.stone.withAlpha(110),
            elevation: 0,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
          ),
        ),
      );
}

/// Tombol melayang "+ Sesi Baru".
class NewSessionFab extends StatelessWidget {
  const NewSessionFab({super.key, required this.onPressed});
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => FloatingActionButton.extended(
        onPressed: onPressed,
        backgroundColor: Bee.orange,
        foregroundColor: Colors.white,
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Sesi Baru',
            style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 0.2)),
      );
}

/// Membatasi lebar konten agar proporsional di layar lebar (Web/Desktop).
class MobileFrame extends StatelessWidget {
  const MobileFrame({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: child,
        ),
      );
}

/// Bar gelombang suara animatif.
class WaveBars extends StatefulWidget {
  const WaveBars({
    super.key,
    this.color = Colors.white70,
    this.count = 14,
    this.animate = true,
  });
  final Color color;
  final int count;
  final bool animate;

  @override
  State<WaveBars> createState() => _WaveBarsState();
}

class _WaveBarsState extends State<WaveBars>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void initState() {
    super.initState();
    if (widget.animate) _ctrl.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(WaveBars oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animate && !_ctrl.isAnimating) {
      _ctrl.repeat(reverse: true);
    } else if (!widget.animate && _ctrl.isAnimating) {
      _ctrl.stop();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const base = [6.0, 12.0, 18.0, 9.0, 22.0, 14.0, 8.0, 20.0, 11.0, 16.0, 7.0, 19.0, 10.0, 13.0];
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < widget.count; i++)
            Container(
              width: 2.5,
              height: widget.animate
                  ? 4.0 +
                      (base[i % base.length] - 4.0) *
                          (0.45 + 0.55 * (((_ctrl.value + i * 0.17) % 1.0)))
                  : base[i % base.length],
              margin: const EdgeInsets.symmetric(horizontal: 1.2),
              decoration: BoxDecoration(
                color: widget.color,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
        ],
      ),
    );
  }
}
