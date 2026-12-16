import 'package:flutter/material.dart';

class DropMascotCard extends StatelessWidget {
  final double ratio; // 0.0 to 1.0+

  const DropMascotCard({super.key, required this.ratio});

  @override
  Widget build(BuildContext context) {
    final pct = (ratio * 100).round();
    final String moodLabel;
    final String message;
    final Color accent;

    if (pct < 25) {
      moodLabel = 'Thirsty';
      message = 'Time for your first big sip!';
      accent = const Color(0xFFF59E0B);
    } else if (pct < 75) {
      moodLabel = 'Okay';
      message = 'Steady pace — keep sipping.';
      accent = Theme.of(context).colorScheme.primary;
    } else if (pct < 100) {
      moodLabel = 'Almost there';
      message = 'Just a little more to hit your goal!';
      accent = const Color(0xFF06B6D4);
    } else {
      moodLabel = 'Happy';
      message = 'Goal crushed! Hydration on point.';
      accent = const Color(0xFF10B981);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 44,
            height: 48,
            child: CustomPaint(
              painter: _DropFacePainter(pct: pct, color: accent),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    moodLabel,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: accent,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  message,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DropFacePainter extends CustomPainter {
  final int pct;
  final Color color;

  _DropFacePainter({required this.pct, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Teardrop silhouette
    final drop = Path()
      ..moveTo(w / 2, 2)
      ..cubicTo(w * 0.92, h * 0.44, w * 0.95, h * 0.94, w / 2, h * 0.94)
      ..cubicTo(w * 0.05, h * 0.94, w * 0.08, h * 0.44, w / 2, 2)
      ..close();

    canvas.drawPath(drop, Paint()..color = color);

    final facePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;

    final eyeFill = Paint()..color = Colors.white;

    // Eyes & Mouth by mood
    if (pct < 25) {
      // Thirsty: droopy eyes + wavy mouth
      canvas.drawLine(
        Offset(w * 0.32, h * 0.56),
        Offset(w * 0.42, h * 0.58),
        facePaint,
      );
      canvas.drawLine(
        Offset(w * 0.68, h * 0.56),
        Offset(w * 0.58, h * 0.58),
        facePaint,
      );
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(w * 0.5, h * 0.74),
          width: 12,
          height: 8,
        ),
        3.14,
        3.14,
        false,
        facePaint,
      );
    } else if (pct < 75) {
      // Okay: dot eyes + gentle smile
      canvas.drawCircle(Offset(w * 0.37, h * 0.56), 2.3, eyeFill);
      canvas.drawCircle(Offset(w * 0.63, h * 0.56), 2.3, eyeFill);
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(w * 0.5, h * 0.66),
          width: 12,
          height: 8,
        ),
        0.2,
        2.7,
        false,
        facePaint,
      );
    } else if (pct < 100) {
      // Almost there: determined eyes + big grin
      canvas.drawCircle(Offset(w * 0.37, h * 0.55), 2.5, eyeFill);
      canvas.drawCircle(Offset(w * 0.63, h * 0.55), 2.5, eyeFill);
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(w * 0.5, h * 0.65),
          width: 15,
          height: 11,
        ),
        0.1,
        2.9,
        false,
        facePaint,
      );
    } else {
      // Happy: joyful arched eyes + big open smile
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(w * 0.37, h * 0.56),
          width: 7,
          height: 6,
        ),
        3.14,
        3.14,
        false,
        facePaint,
      );
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(w * 0.63, h * 0.56),
          width: 7,
          height: 6,
        ),
        3.14,
        3.14,
        false,
        facePaint,
      );
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(w * 0.5, h * 0.65),
          width: 16,
          height: 12,
        ),
        0,
        3.14,
        true,
        eyeFill,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DropFacePainter oldDelegate) =>
      oldDelegate.pct != pct || oldDelegate.color != color;
}

class GoalCelebrationOverlay extends StatelessWidget {
  final String goalText;
  final VoidCallback onDismiss;

  const GoalCelebrationOverlay({
    super.key,
    required this.goalText,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onDismiss,
      child: Container(
        color: Colors.black.withValues(alpha: 0.55),
        alignment: Alignment.center,
        padding: const EdgeInsets.all(24),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(28),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.emoji_events_rounded,
                  color: Color(0xFF10B981),
                  size: 38,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Goal reached!',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(
                'You hit $goalText today. Today counts toward your streak!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Theme.of(context).colorScheme.onSurface
                      .withValues(alpha: 0.7),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: onDismiss,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text('Awesome'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
