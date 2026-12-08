import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/ui/motion.dart';
import '../../l10n/generated/app_localizations.dart';

/// "Nearby on Wi-Fi" card. Until LAN discovery arrives (P1) it shows the empty state: a radar
/// that pulses three times and then rests (no idle animation, AGENTS.md rule 1).
class NearbyCard extends StatelessWidget {
  /// Creates the card.
  const NearbyCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final nv = NvColors.of(context);
    final text = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.homeNearbyTitle, style: text.titleMedium),
            const SizedBox(height: 20),
            const Center(child: DiscoveryPulse(size: 168)),
            const SizedBox(height: 16),
            Center(
              child: Text(
                l10n.homeEmptyBody,
                style: text.bodyMedium?.copyWith(color: nv.textSecondary),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Concentric rings that expand from a device glyph three times, then rest as faint static
/// rings. With reduced motion only the resting state is shown.
class DiscoveryPulse extends StatefulWidget {
  /// Creates the pulse.
  const DiscoveryPulse({super.key, this.size = 160, this.pulses = 3});

  /// Width and height.
  final double size;

  /// How many times the rings sweep outwards before resting.
  final int pulses;

  @override
  State<DiscoveryPulse> createState() => _DiscoveryPulseState();
}

class _DiscoveryPulseState extends State<DiscoveryPulse>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (!Motion.reduced(context)) {
      _controller.repeat(count: widget.pulses).whenComplete(() {
        if (mounted) setState(() {});
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final nv = NvColors.of(context);
    return SizedBox.square(
      dimension: widget.size,
      child: CustomPaint(
        painter: _PulsePainter(
          progress: _controller,
          resting: !_controller.isAnimating,
          color: nv.live,
        ),
        child: Center(
          child: Container(
            width: widget.size * 0.34,
            height: widget.size * 0.34,
            decoration: BoxDecoration(
              color: nv.accentContainer,
              shape: BoxShape.circle,
              border: Border.all(color: nv.live.withValues(alpha: 0.5)),
            ),
            child: Icon(
              Icons.devices_outlined,
              color: nv.accent,
              size: widget.size * 0.16,
            ),
          ),
        ),
      ),
    );
  }
}

class _PulsePainter extends CustomPainter {
  _PulsePainter({
    required this.progress,
    required this.resting,
    required this.color,
  }) : super(repaint: progress);

  final Animation<double> progress;
  final bool resting;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final maxRadius = size.shortestSide / 2;
    final minRadius = maxRadius * 0.2;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    if (resting) {
      // Two faint static rings: the radar at rest.
      for (final f in const [0.62, 0.92]) {
        stroke.color = color.withValues(alpha: 0.18);
        canvas.drawCircle(center, maxRadius * f, stroke);
      }
      return;
    }
    // Three rings, a third of a cycle apart, growing and fading out.
    for (var i = 0; i < 3; i++) {
      final t = (progress.value + i / 3) % 1.0;
      final eased = Curves.easeOutCubic.transform(t);
      final radius = minRadius + (maxRadius - minRadius) * eased;
      stroke.color = color.withValues(alpha: 0.55 * math.pow(1 - t, 1.5));
      canvas.drawCircle(center, radius, stroke);
    }
  }

  @override
  bool shouldRepaint(_PulsePainter oldDelegate) =>
      oldDelegate.resting != resting || oldDelegate.color != color;
}
