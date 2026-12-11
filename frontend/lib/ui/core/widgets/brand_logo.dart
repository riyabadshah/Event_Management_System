import 'package:flutter/material.dart';
import 'package:frontend/ui/core/theme/app_theme.dart';

/// Crisp geometric EventFlex emblem and wordmark.
class EventFlexBrandLogo extends StatelessWidget {
  const EventFlexBrandLogo({
    super.key,
    this.size = 42,
    this.showWordmark = true,
  });

  final double size;
  final bool showWordmark;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(size * 0.28),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                EventFlexTheme.primaryPurple,
                EventFlexTheme.accentBlue,
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: EventFlexTheme.primaryPurple.withValues(alpha: 0.22),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Icon(
            Icons.event_available_rounded,
            color: Colors.white,
            size: size * 0.56,
          ),
        ),
        if (showWordmark) ...[
          const SizedBox(width: 12),
          RichText(
            text: const TextSpan(
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
                color: EventFlexTheme.textPrimary,
              ),
              children: [
                TextSpan(text: 'Event'),
                TextSpan(
                  text: 'Flex',
                  style: TextStyle(color: EventFlexTheme.primaryPurple),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Tasteful vector-style event planning illustration card for entry & hero areas.
class EventHeroIllustration extends StatelessWidget {
  const EventHeroIllustration({super.key, this.height = 132});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: EventFlexTheme.surfaceWhite,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: EventFlexTheme.borderSubtle),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(17),
        child: CustomPaint(
          painter: _EventScenePainter(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: EventFlexTheme.primaryPurpleLight,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'End-to-End Event Platform',
                          style: TextStyle(
                            color: EventFlexTheme.primaryPurple,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Events, Verified Pros & Live Tracking',
                        style: TextStyle(
                          color: EventFlexTheme.textPrimary,
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Weddings • Corporate • Birthdays • Exhibitions',
                        style: TextStyle(
                          color: EventFlexTheme.textMuted,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    color: EventFlexTheme.accentBlueLight,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: EventFlexTheme.accentBlue.withValues(alpha: 0.2),
                    ),
                  ),
                  child: const Icon(
                    Icons.celebration_rounded,
                    color: EventFlexTheme.accentBlue,
                    size: 34,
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

class _EventScenePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final purplePaint = Paint()
      ..color = EventFlexTheme.primaryPurpleLight.withValues(alpha: 0.55)
      ..style = PaintingStyle.fill;
    final bluePaint = Paint()
      ..color = EventFlexTheme.accentBlueLight.withValues(alpha: 0.7)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(
      Offset(size.width * 0.92, size.height * 0.18),
      46,
      purplePaint,
    );
    canvas.drawCircle(
      Offset(size.width * 0.78, size.height * 0.92),
      32,
      bluePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
