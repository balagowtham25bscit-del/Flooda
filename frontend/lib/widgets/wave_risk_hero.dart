import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../theme/flooda_theme.dart';

/// Animated hero card displaying live flood risk status and animated water waves.
class WaveRiskHero extends StatefulWidget {
  const WaveRiskHero({
    super.key,
    required this.zoneName,
    required this.statusLabel,
    required this.waterLevelMeters,
    required this.rainfallMmPerHour,
    required this.onDetailsTap,
  });

  final String zoneName;
  final String statusLabel;
  final double waterLevelMeters;
  final int rainfallMmPerHour;
  final VoidCallback onDetailsTap;

  @override
  State<WaveRiskHero> createState() => _WaveRiskHeroState();
}

class _WaveRiskHeroState extends State<WaveRiskHero>
    with TickerProviderStateMixin {
  late final AnimationController _waveController;
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _waveController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              FloodaColors.oceanDeep,
              FloodaColors.hydroBlue,
              Color(0xFF0096C7),
            ],
          ),
        ),
        child: Stack(
          children: [
            // Animated layered water waves at the bottom
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _waveController,
                builder: (context, _) {
                  return CustomPaint(
                    painter: _WaterWavePainter(phase: _waveController.value),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _LivePulseBadge(
                        controller: _pulseController,
                        label: 'LIVE • ${widget.statusLabel.toUpperCase()}',
                      ),
                      const Spacer(),
                      IconButton.filledTonal(
                        onPressed: widget.onDetailsTap,
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white.withValues(alpha: 0.16),
                          foregroundColor: Colors.white,
                        ),
                        icon: const Icon(Icons.radar_rounded),
                        tooltip: 'View Flood Radar & Alerts',
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    widget.zoneName,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.4,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Moderate Flood Watch',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 12,
                    runSpacing: 10,
                    children: [
                      _MetricPill(
                        icon: Icons.waves_rounded,
                        label: 'River Level',
                        value: '${widget.waterLevelMeters.toStringAsFixed(1)} m',
                      ),
                      _MetricPill(
                        icon: Icons.thunderstorm_rounded,
                        label: 'Rainfall',
                        value: '${widget.rainfallMmPerHour} mm/h',
                      ),
                      const _MetricPill(
                        icon: Icons.shield_rounded,
                        label: 'Shelters Open',
                        value: '3 Nearby',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LivePulseBadge extends StatelessWidget {
  const _LivePulseBadge({required this.controller, required this.label});

  final AnimationController controller;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.24),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedBuilder(
            animation: controller,
            builder: (context, _) {
              final scale = 0.85 + (controller.value * 0.4);
              final alpha = 0.55 + (controller.value * 0.45);
              return Transform.scale(
                scale: scale,
                child: Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: FloodaColors.watchAmber.withValues(alpha: alpha),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: FloodaColors.watchAmber.withValues(alpha: 0.6),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricPill extends StatelessWidget {
  const _MetricPill({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: FloodaColors.skyMist, size: 18),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WaterWavePainter extends CustomPainter {
  _WaterWavePainter({required this.phase});

  final double phase;

  @override
  void paint(Canvas canvas, Size size) {
    _drawWave(
      canvas: canvas,
      size: size,
      amplitude: 10,
      frequency: 1.5,
      baseHeight: size.height * 0.78,
      shift: phase * 2 * math.pi,
      color: Colors.white.withValues(alpha: 0.08),
    );
    _drawWave(
      canvas: canvas,
      size: size,
      amplitude: 8,
      frequency: 2.0,
      baseHeight: size.height * 0.84,
      shift: (phase * 2 * math.pi) + math.pi * 0.7,
      color: FloodaColors.skyMist.withValues(alpha: 0.12),
    );
  }

  void _drawWave({
    required Canvas canvas,
    required Size size,
    required double amplitude,
    required double frequency,
    required double baseHeight,
    required double shift,
    required Color color,
  }) {
    final path = Path()..moveTo(0, size.height);
    for (double x = 0; x <= size.width; x += 4) {
      final normalized = x / size.width;
      final y =
          baseHeight +
          math.sin((normalized * frequency * 2 * math.pi) + shift) * amplitude;
      path.lineTo(x, y);
    }
    path
      ..lineTo(size.width, size.height)
      ..close();

    final paint = Paint()..color = color;
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _WaterWavePainter oldDelegate) {
    return oldDelegate.phase != phase;
  }
}
