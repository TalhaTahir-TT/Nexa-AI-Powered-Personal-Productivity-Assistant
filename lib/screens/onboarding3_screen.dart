import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'permissions_screen.dart';

class Onboarding3Screen extends StatefulWidget {
  const Onboarding3Screen({super.key});

  @override
  State<Onboarding3Screen> createState() => _Onboarding3ScreenState();
}

class _Onboarding3ScreenState extends State<Onboarding3Screen>
    with SingleTickerProviderStateMixin {
  late AnimationController _floatController;

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final icons = [
      (Icons.mail_outline_rounded, const Color(0xFF3B82F6)),
      (Icons.folder_outlined, const Color(0xFFF59E0B)),
      (Icons.checklist_rounded, const Color(0xFF22C55E)),
      (Icons.calendar_today_outlined, const Color(0xFF8B5CF6)),
      (Icons.chat_bubble_outline_rounded, const Color(0xFFEF4444)),
      (Icons.settings_outlined, const Color(0xFF22D3EE)),
    ];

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
                  'Get Things Done',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Emails, files, tasks, calendar\nand more — all in one place.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 36),

                // Floating Animated Circular Feature Icons
                AnimatedBuilder(
                  animation: _floatController,
                  builder: (context, _) {
                    return Wrap(
                      spacing: 18,
                      runSpacing: 18,
                      alignment: WrapAlignment.center,
                      children: List.generate(icons.length, (i) {
                        final (icon, color) = icons[i];
                        // Stagger phase for each circular icon so they float independently
                        final phase = (i * 0.75);
                        final val = math.sin(
                          (_floatController.value * 2 * math.pi) + phase,
                        );
                        final offsetY = val * 8.0; // Float up/down 8px
                        final glowSpread = 1.5 + (val.abs() * 2.5);

                        return Transform.translate(
                          offset: Offset(0, offsetY),
                          child: Container(
                            width: 58,
                            height: 58,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: color.withValues(alpha: 0.18),
                              border: Border.all(
                                color: color.withValues(alpha: 0.4),
                                width: 1.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: color.withValues(alpha: 0.35),
                                  blurRadius: 16,
                                  spreadRadius: glowSpread,
                                ),
                              ],
                            ),
                            child: Icon(icon, color: color, size: 24),
                          ),
                        );
                      }),
                    );
                  },
                ),

                const Spacer(flex: 2),
                const _Dots(index: 2),
                const SizedBox(height: 18),
                GradientButton(
                  label: 'Next',
                  onPressed: () => Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder: (_) => const PermissionsScreen(),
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
