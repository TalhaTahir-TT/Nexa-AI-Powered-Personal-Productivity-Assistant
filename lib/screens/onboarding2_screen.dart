import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'onboarding3_screen.dart';
import 'permissions_screen.dart';

class Onboarding2Screen extends StatefulWidget {
  const Onboarding2Screen({super.key});

  @override
  State<Onboarding2Screen> createState() => _Onboarding2ScreenState();
}

class _Onboarding2ScreenState extends State<Onboarding2Screen>
    with SingleTickerProviderStateMixin {
  late AnimationController _waveController;

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
  }

  @override
  void dispose() {
    _waveController.dispose();
    super.dispose();
  }

  Widget _buildLeftWaves(double progress) {
    const count = 7;
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: List.generate(count, (i) {
        final waveFactor = math.sin((progress * 2 * math.pi) - (i * 0.45));
        final barH = 8.0 + (waveFactor.abs() * 28.0);
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 2.5),
          width: 3.5,
          height: barH,
          decoration: BoxDecoration(
            gradient: AppColors.logoGradient,
            borderRadius: BorderRadius.circular(3),
          ),
        );
      }),
    );
  }

  Widget _buildRightWaves(double progress) {
    const count = 7;
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: List.generate(count, (i) {
        final waveFactor = math.sin((progress * 2 * math.pi) + (i * 0.45));
        final barH = 8.0 + (waveFactor.abs() * 28.0);
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 2.5),
          width: 3.5,
          height: barH,
          decoration: BoxDecoration(
            gradient: AppColors.logoGradient,
            borderRadius: BorderRadius.circular(3),
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: WallpaperBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (_) => const PermissionsScreen(),
                      ),
                    ),
                    child: const Text(
                      'Skip',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                ),
                const Spacer(),
                const Text(
                  'Speak Your\nCommands',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 30),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.primaryBlue.withValues(alpha: 0.3),
                    ),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.record_voice_over_rounded,
                        size: 18,
                        color: AppColors.primaryBlue,
                      ),
                      SizedBox(width: 10),
                      Text(
                        '"Nexa, create a folder\nnamed Projects"',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontStyle: FontStyle.italic,
                          fontSize: 13,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 40),

                // Microphone with Audio Waves on Left & Right
                SizedBox(
                  height: 100,
                  child: AnimatedBuilder(
                    animation: _waveController,
                    builder: (context, _) {
                      final progress = _waveController.value;
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Left Side Sound Waves
                          Expanded(child: _buildLeftWaves(progress)),
                          const SizedBox(width: 14),

                          // Central Microphone Button (Permanent, non-toggleable)
                          Container(
                            width: 86,
                            height: 86,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: AppColors.logoGradient,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primaryBlue.withValues(
                                    alpha: 0.5,
                                  ),
                                  blurRadius: 24,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.mic_rounded,
                              color: Colors.white,
                              size: 38,
                            ),
                          ),
                          const SizedBox(width: 14),

                          // Right Side Sound Waves
                          Expanded(child: _buildRightWaves(progress)),
                        ],
                      );
                    },
                  ),
                ),

                const Spacer(flex: 2),
                const _Dots(index: 1),
                const SizedBox(height: 18),
                GradientButton(
                  label: 'Next',
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const Onboarding3Screen(),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  final int index;
  const _Dots({required this.index});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (i) {
        final selected = i == index;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          margin: const EdgeInsets.symmetric(horizontal: 3),
          width: selected ? 20 : 6,
          height: 6,
          decoration: BoxDecoration(
            color: selected ? AppColors.primaryBlue : AppColors.surfaceLight,
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }
}
