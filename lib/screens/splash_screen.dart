import 'package:flutter/material.dart';
import '../theme/balance_bite_theme.dart';

/// Signature BalanceBite emblem (bitten nutrition orb + leaf + balance arc)
/// used on Splash, AppBar, Web favicon, and Android APK launcher icon.
class BalanceBiteLogoMark extends StatelessWidget {
  final double size;
  final Color? primary;
  final Color? secondary;

  const BalanceBiteLogoMark({
    super.key,
    this.size = 36,
    this.primary,
    this.secondary,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final c1 = primary ?? Theme.of(context).colorScheme.primary;
    final c2 = secondary ?? BalanceBiteTheme.caloriesColor(isDark);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [c1, c2],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(size * 0.28),
        boxShadow: [
          BoxShadow(
            color: c1.withValues(alpha: 0.30),
            blurRadius: size * 0.28,
            offset: Offset(0, size * 0.1),
          ),
        ],
      ),
      child: CustomPaint(
        painter: _BalanceBiteCrestPainter(),
      ),
    );
  }
}

class _BalanceBiteCrestPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Stylized plump nutrition fruit body centered slightly lower to leave room for leaf.
    final body = Path()
      ..addOval(
        Rect.fromCenter(
          center: Offset(w * 0.50, h * 0.56),
          width: w * 0.48,
          height: h * 0.44,
        ),
      );

    // Clean upper-right bite cutout.
    final bite = Path()
      ..addOval(
        Rect.fromCenter(
          center: Offset(w * 0.72, h * 0.45),
          width: w * 0.21,
          height: h * 0.21,
        ),
      );

    final bittenBody = Path.combine(PathOperation.difference, body, bite);
    canvas.drawPath(bittenBody, Paint()..color = Colors.white);

    // Crisp upright leaf above the fruit.
    final leaf = Path()
      ..moveTo(w * 0.50, h * 0.33)
      ..quadraticBezierTo(w * 0.48, h * 0.18, w * 0.65, h * 0.19)
      ..quadraticBezierTo(w * 0.64, h * 0.33, w * 0.50, h * 0.33)
      ..close();
    canvas.drawPath(
      leaf,
      Paint()..color = Colors.white.withValues(alpha: 0.92),
    );

    // Subtle balance arc underneath symbolizing equilibrium.
    final balanceArc = Paint()
      ..color = Colors.white.withValues(alpha: 0.72)
      ..style = PaintingStyle.stroke
      ..strokeWidth = (w * 0.065).clamp(1.8, 12.0)
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(w * 0.50, h * 0.60),
        width: w * 0.64,
        height: h * 0.46,
      ),
      0.55,
      2.04,
      false,
      balanceArc,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class BalanceBiteSplash extends StatefulWidget {
  final VoidCallback onFinished;

  const BalanceBiteSplash({super.key, required this.onFinished});

  @override
  State<BalanceBiteSplash> createState() => _BalanceBiteSplashState();
}

class _BalanceBiteSplashState extends State<BalanceBiteSplash>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scaleAnim;
  late final Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _scaleAnim = CurvedAnimation(parent: _ctrl, curve: Curves.easeOutBack);
    _fadeAnim = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _ctrl.forward();

    Future<void>.delayed(const Duration(milliseconds: 1450), () {
      if (mounted) widget.onFinished();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cs = Theme.of(context).colorScheme;
    final calColor = BalanceBiteTheme.caloriesColor(isDark);

    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? [const Color(0xFF0B0E14), const Color(0xFF15192B)]
                : [const Color(0xFFF4F6FB), const Color(0xFFECE9FE)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: FadeTransition(
            opacity: _fadeAnim,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ScaleTransition(
                  scale: _scaleAnim,
                  child: const BalanceBiteLogoMark(size: 88),
                ),
                const SizedBox(height: 22),
                Text(
                  'BalanceBite',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.6,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Smart Recomp & Uric-Acid Companion',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: cs.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
                      ),
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: 120,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      minHeight: 4,
                      color: calColor,
                      backgroundColor: cs.primary.withValues(alpha: 0.16),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
