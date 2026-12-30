import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Launches a short, colorful 60-FPS confetti burst using an OverlayEntry.
class ConfettiCelebration {
  static void burst(BuildContext context) {
    final overlay = Overlay.maybeOf(context);
    if (overlay == null) return;
    HapticFeedback.mediumImpact();
    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _ConfettiBurstOverlay(
        onComplete: () {
          if (entry.mounted) {
            entry.remove();
          }
        },
      ),
    );
    overlay.insert(entry);
  }
}

class _ConfettiBurstOverlay extends StatefulWidget {
  final VoidCallback onComplete;

  const _ConfettiBurstOverlay({required this.onComplete});

  @override
  State<_ConfettiBurstOverlay> createState() => _ConfettiBurstOverlayState();
}

class _ConfettiBurstOverlayState extends State<_ConfettiBurstOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final List<_ConfettiParticle> _particles;

  @override
  void initState() {
    super.initState();
    final rng = math.Random(42);
    const palette = [
      Color(0xFF6D28D9), // Aurora
      Color(0xFFFF6B35), // Coral
      Color(0xFF06B6D4), // Cyan
      Color(0xFF10B981), // Emerald
      Color(0xFFF59E0B), // Gold
      Color(0xFFEC4899), // Berry
    ];
    _particles = List.generate(40, (i) {
      final angle = -math.pi / 2 + (rng.nextDouble() - 0.5) * 1.9;
      final speed = 260 + rng.nextDouble() * 440;
      return _ConfettiParticle(
        vx: math.cos(angle) * speed,
        vy: math.sin(angle) * speed - 120,
        spin: (rng.nextDouble() - 0.5) * 12,
        size: 6 + rng.nextDouble() * 6,
        color: palette[i % palette.length],
        isCircle: i % 3 == 0,
      );
    });

    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1350),
    )
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          widget.onComplete();
        }
      })
      ..forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (context, _) {
          return CustomPaint(
            painter: _ConfettiPainter(
              progress: _ctrl.value,
              particles: _particles,
            ),
            size: Size.infinite,
          );
        },
      ),
    );
  }
}

class _ConfettiParticle {
  final double vx;
  final double vy;
  final double spin;
  final double size;
  final Color color;
  final bool isCircle;

  const _ConfettiParticle({
    required this.vx,
    required this.vy,
    required this.spin,
    required this.size,
    required this.color,
    required this.isCircle,
  });
}

class _ConfettiPainter extends CustomPainter {
  final double progress;
  final List<_ConfettiParticle> particles;

  const _ConfettiPainter({
    required this.progress,
    required this.particles,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress * 1.35;
    final origin = Offset(size.width * 0.5, size.height * 0.42);
    final opacity = (1.0 - ((progress - 0.65).clamp(0.0, 0.35) / 0.35))
        .clamp(0.0, 1.0);

    for (final p in particles) {
      final dx = origin.dx + p.vx * t * 0.65;
      final dy = origin.dy + p.vy * t + 460 * t * t;
      canvas.save();
      canvas.translate(dx, dy);
      canvas.rotate(p.spin * t);
      final paint = Paint()..color = p.color.withValues(alpha: opacity);
      if (p.isCircle) {
        canvas.drawCircle(Offset.zero, p.size * 0.5, paint);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
                center: Offset.zero, width: p.size, height: p.size * 0.55),
            const Radius.circular(2),
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

/// Energetic staggered slide + spring-scale entrance for cards and sections.
class StaggeredEntrance extends StatelessWidget {
  final int index;
  final Widget child;

  const StaggeredEntrance({
    super.key,
    required this.index,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final delayMs = (index * 50).clamp(0, 300);
    final totalMs = 360 + delayMs;
    final startFrac = delayMs / totalMs;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: totalMs),
      curve: Interval(startFrac, 1.0, curve: Curves.easeOutCubic),
      builder: (context, t, childWidget) {
        final springT = Curves.easeOutBack.transform(t.clamp(0.0, 1.0));
        return Opacity(
          opacity: t.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, (1.0 - t) * 24),
            child: Transform.scale(
              scale: 0.93 + 0.07 * springT,
              child: childWidget,
            ),
          ),
        );
      },
      child: child,
    );
  }
}

/// Tactile springy press + hover + haptic micro-animation for buttons and tiles.
class BouncyTap extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final bool enableHaptics;

  const BouncyTap({
    super.key,
    required this.child,
    this.onTap,
    this.enableHaptics = true,
  });

  @override
  State<BouncyTap> createState() => _BouncyTapState();
}

class _BouncyTapState extends State<BouncyTap> {
  bool _pressed = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final targetScale = _pressed ? 0.92 : (_hovered ? 1.02 : 1.0);
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Listener(
        onPointerDown: (_) {
          if (widget.enableHaptics) {
            HapticFeedback.selectionClick();
          }
          setState(() => _pressed = true);
        },
        onPointerUp: (_) => setState(() => _pressed = false),
        onPointerCancel: (_) => setState(() => _pressed = false),
        child: AnimatedScale(
          scale: targetScale,
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOutBack,
          child: widget.onTap == null
              ? widget.child
              : GestureDetector(onTap: widget.onTap, child: widget.child),
        ),
      ),
    );
  }
}

/// Vertical rolling counter transition whenever metric values change.
class RollingMetricText extends StatelessWidget {
  final String text;
  final TextStyle? style;

  const RollingMetricText(
    this.text, {
    super.key,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 280),
      switchInCurve: Curves.easeOutBack,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (child, anim) {
        return FadeTransition(
          opacity: anim,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.25),
              end: Offset.zero,
            ).animate(anim),
            child: child,
          ),
        );
      },
      child: Text(
        text,
        key: ValueKey<String>(text),
        style: style,
      ),
    );
  }
}
