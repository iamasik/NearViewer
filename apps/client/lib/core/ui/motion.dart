import 'package:material_ui/material_ui.dart';

/// Motion tokens (docs/BRAND.md "Motion"). Animations are short and purposeful, run once, and are
/// skipped when the OS asks for reduced motion. Nothing loops while the app is idle (AGENTS.md
/// rule 1: idle CPU near 0%).
abstract final class Motion {
  /// Small feedback: hover, press, chip changes.
  static const Duration short = Duration(milliseconds: 160);

  /// Standard transitions: cards, sheets, state changes.
  static const Duration medium = Duration(milliseconds: 320);

  /// Entrances of whole screens and hero elements.
  static const Duration long = Duration(milliseconds: 640);

  /// Delay between staggered siblings.
  static const Duration stagger = Duration(milliseconds: 70);

  /// Decelerating curve for things that enter.
  static const Curve enter = Curves.easeOutCubic;

  /// Accelerating curve for things that leave.
  static const Curve exit = Curves.easeInCubic;

  /// True when the user turned on "reduce motion" / "remove animations" in the OS.
  static bool reduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;
}

/// Fades and slides [child] into place once, after [delay]. With reduced motion it appears at
/// once. Use [index] to stagger siblings by [Motion.stagger].
class Reveal extends StatefulWidget {
  /// Creates a one-shot entrance animation.
  const Reveal({
    super.key,
    required this.child,
    this.index = 0,
    this.delay = Duration.zero,
    this.offset = const Offset(0, 0.08),
    this.duration = Motion.long,
  });

  /// The widget to reveal.
  final Widget child;

  /// Position in a staggered group (0 = first).
  final int index;

  /// Extra delay before this widget starts.
  final Duration delay;

  /// Start offset as a fraction of the child's size (slides from there to zero).
  final Offset offset;

  /// Length of the animation.
  final Duration duration;

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  // The delay is part of the controller's timeline (an Interval), not a Timer, so tests can
  // settle it with pumpAndSettle and nothing is left pending on dispose.
  late final Duration _wait = widget.delay + Motion.stagger * widget.index;
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _wait + widget.duration,
  );
  late final Animation<double> _curve = CurvedAnimation(
    parent: _controller,
    curve: Interval(
      _wait.inMicroseconds / (_wait + widget.duration).inMicroseconds,
      1,
      curve: Motion.enter,
    ),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (Motion.reduced(context)) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _curve,
      child: SlideTransition(
        position: Tween(begin: widget.offset, end: Offset.zero).animate(_curve),
        child: widget.child,
      ),
    );
  }
}
