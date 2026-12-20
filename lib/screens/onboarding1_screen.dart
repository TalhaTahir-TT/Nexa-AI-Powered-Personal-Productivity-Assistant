import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'onboarding2_screen.dart';
import 'permissions_screen.dart';

class Onboarding1Screen extends StatelessWidget {
  const Onboarding1Screen({super.key});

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
                        MaterialPageRoute(builder: (_) => const PermissionsScreen())),
                    child: const Text('Skip', style: TextStyle(color: AppColors.textSecondary)),
                  ),
                ),
                const Spacer(),
                const NexaLogoMark(size: 72),
                const SizedBox(height: 28),
                const Text('Meet Nexa',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
                const SizedBox(height: 10),
                const Text('Your AI-powered personal\nproductivity assistant.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 14, height: 1.5)),
                const SizedBox(height: 26),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _FeatureIcon(Icons.mic_none_rounded, 'Voice to\nAction'),
                    SizedBox(width: 22),
                    _FeatureIcon(Icons.auto_awesome_rounded, 'Smart\nAutomation'),
                    SizedBox(width: 22),
                    _FeatureIcon(Icons.trending_up_rounded, 'Higher\nProductivity'),
                  ],
                ),
                const Spacer(flex: 2),
                const _Dots(index: 0),
                const SizedBox(height: 18),
                GradientButton(
                  label: 'Next',
                  onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const Onboarding2Screen())),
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

class _FeatureIcon extends StatelessWidget {
  final IconData icon;
  final String label;
  const _FeatureIcon(this.icon, this.label);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16)),
          child: Icon(icon, color: AppColors.primaryBlue, size: 22),
        ),
        const SizedBox(height: 8),
        Text(label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
      ],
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
