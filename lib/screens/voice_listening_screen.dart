import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Full-screen "Listening..." state shown while Nexa records voice input.
/// Animates pulsing glow rings around the mic and a moving waveform.
class VoiceListeningScreen extends StatefulWidget {
  const VoiceListeningScreen({super.key});

  @override
  State<VoiceListeningScreen> createState() => _VoiceListeningScreenState();
}

class _VoiceListeningScreenState extends State<VoiceListeningScreen>
    with TickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final AnimationController _waveController;

  @override
  void initState() {
    super.initState();
    _pulseController =
        AnimationController(vsync: this, duration: const Duration(seconds: 2))
          ..repeat();
    _waveController =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 900))
          ..repeat();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _waveController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: WallpaperBackground(
        child: SafeArea(
          child: Column(
            children: [
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  const Spacer(),
                  const NexaLogo(size: 22, showWordmark: false),
                  const SizedBox(width: 8),
                  const Text('NEXA', style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 3)),
                  const Spacer(),
                  const Icon(Icons.settings_outlined, color: AppColors.textSecondary),
                  const SizedBox(width: 16),
                ],
              ),
              const Spacer(),
              // Pulsing mic
              AnimatedBuilder(
                animation: _pulseController,
                builder: (context, child) {
                  return SizedBox(
                    width: 220,
                    height: 220,
                    child: Stack(
                      alignment: Alignment.center,
                      children: List.generate(3, (i) {
                        final t = (_pulseController.value + i / 3) % 1.0;
                        return Opacity(
                          opacity: (1 - t).clamp(0, 1),
                          child: Container(
                            width: 110 + t * 110,
                            height: 110 + t * 110,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.primaryBlue.withValues(alpha:0.6),
                                width: 2,
                              ),
                            ),
                          ),
                        );
                      })
                        ..add(Container(
                          width: 110,
                          height: 110,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: AppColors.logoGradient,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primaryBlue.withValues(alpha:0.6),
                                blurRadius: 30,
                                spreadRadius: 4,
                              ),
                            ],
                          ),
                          child: const Icon(Icons.mic_rounded, color: Colors.white, size: 46),
                        )),
                    ),
                  );
                },
              ),
              const SizedBox(height: 28),
              const Text('Listening...',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              const Text('Speak naturally',
                  style: TextStyle(color: AppColors.textSecondary)),
              const SizedBox(height: 26),
              // Waveform
              SizedBox(
                height: 46,
                width: 220,
                child: AnimatedBuilder(
                  animation: _waveController,
                  builder: (context, child) {
                    return CustomPaint(
                      painter: _WavePainter(_waveController.value),
                      size: const Size(220, 46),
                    );
                  },
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () => Navigator.of(context).maybePop(),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 36),
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.stop_circle_outlined, color: Colors.white, size: 18),
                      SizedBox(width: 8),
                      Text('Tap to stop'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WavePainter extends CustomPainter {
  final double progress;
  _WavePainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.cyan
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    const barCount = 28;
    final barWidth = size.width / barCount;
    final rand = Random(0);
    for (int i = 0; i < barCount; i++) {
      final phase = (progress * 2 * pi) + i * 0.5;
      final base = 0.3 + rand.nextDouble() * 0.3;
      final h = size.height * (base + 0.5 * sin(phase).abs());
      final x = i * barWidth + barWidth / 2;
      canvas.drawLine(
        Offset(x, size.height / 2 - h / 2),
        Offset(x, size.height / 2 + h / 2),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WavePainter oldDelegate) => true;
}
