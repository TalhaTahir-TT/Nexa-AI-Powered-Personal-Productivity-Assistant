import 'package:flutter/material.dart';
import 'package:nexa_app/screens/dashboard_screen.dart';
import 'package:nexa_app/screens/notes_screen.dart';
import 'package:nexa_app/screens/voice_listening_screen.dart';
import 'package:nexa_app/screens/productivity_analytics_screen.dart';
import 'package:nexa_app/screens/settings_screen.dart';
import '../theme/app_theme.dart';

/// Bottom navigation bar with futuristic 3D glowing transparent glass orb
/// containing a glowing microphone icon inside.
class AppBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int>? onTap;

  const AppBottomNav({
    super.key,
    required this.currentIndex,
    this.onTap,
  });

  void _defaultNavigate(BuildContext context, int index) {
    if (index == currentIndex) return;

    switch (index) {
      case 0:
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const DashboardScreen()),
          (route) => false,
        );
        break;
      case 1:
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const NotesScreen()),
        );
        break;
      case 2:
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const VoiceListeningScreen()),
        );
        break;
      case 3:
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const ProductivityAnalyticsScreen()),
        );
        break;
      case 4:
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const SettingsScreen()),
        );
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final icons = <IconData>[
      Icons.home_rounded,
      Icons.description_outlined,
      Icons.brightness_1_rounded, // Center Orb placeholder
      Icons.bar_chart_rounded,
      Icons.settings_outlined,
    ];

    return ValueListenableBuilder<int>(
      valueListenable: AppearanceSettings.accentIndex,
      builder: (context, _, __) {
        final accent = AppearanceSettings.currentAccent;
        return Container(
          decoration: BoxDecoration(
            color: AppearanceSettings.isLightMode ? Colors.white : const Color(0xFF040817),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border(
              top: BorderSide(
                color: accent.withValues(alpha: 0.5),
                width: 1.5,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: AppearanceSettings.isLightMode ? 0.12 : 0.7),
                blurRadius: 28,
                offset: const Offset(0, -8),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: SizedBox(
              height: 72,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  // Row of navigation items with spacing in the center for the floating orb
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(icons.length, (i) {
                        final selected = i == currentIndex;

                        // Center placeholder for spacing
                        if (i == 2) {
                          return const SizedBox(width: 56);
                        }

                        return GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            if (onTap != null) {
                              onTap!(i);
                            } else {
                              _defaultNavigate(context, i);
                            }
                          },
                          child: SizedBox(
                            width: 56,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                // Icon with electric glow when selected
                                Icon(
                                  icons[i],
                                  size: 24,
                                  color: selected
                                      ? accent
                                      : accent.withValues(alpha: 0.45),
                                  shadows: selected
                                      ? [
                                          Shadow(
                                            color: accent,
                                            blurRadius: 14,
                                          ),
                                          Shadow(
                                            color: accent.withValues(alpha: 0.7),
                                            blurRadius: 24,
                                          ),
                                        ]
                                      : null,
                                ),
                                const SizedBox(height: 6),
                                // Glowing horizontal indicator pill line
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  width: selected ? 28 : 0,
                                  height: 3,
                                  decoration: BoxDecoration(
                                    color: accent,
                                    borderRadius: BorderRadius.circular(2),
                                    boxShadow: selected
                                        ? [
                                            BoxShadow(
                                              color: accent,
                                              blurRadius: 10,
                                              spreadRadius: 1,
                                            ),
                                          ]
                                        : null,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                  // Floating Center 3D Transparent Glass Orb with Microphone Icon inside
                  Positioned(
                    top: -16,
                    child: GestureDetector(
                      onTap: () {
                        if (onTap != null) {
                          onTap!(2);
                        } else {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const VoiceListeningScreen(),
                            ),
                          );
                        }
                      },
                      child: _Glowing3DOrb(accent: accent),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Transparent 3D Glass Orb with a glowing Microphone Icon inside.
class _Glowing3DOrb extends StatefulWidget {
  final Color accent;
  const _Glowing3DOrb({required this.accent});

  @override
  State<_Glowing3DOrb> createState() => _Glowing3DOrbState();
}

class _Glowing3DOrbState extends State<_Glowing3DOrb>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final val = _controller.value;
        final pulse = 0.97 + (val * 0.06);

        return Transform.scale(
          scale: pulse,
          child: Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: widget.accent.withValues(alpha: 0.65 + (val * 0.2)),
                  blurRadius: 28 + (val * 6),
                  spreadRadius: 4,
                ),
                BoxShadow(
                  color: const Color(0xFF8B5CF6).withValues(alpha: 0.4),
                  blurRadius: 40,
                  spreadRadius: 8,
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // 1. Transparent Glass Sphere Body
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      center: const Alignment(-0.25, -0.35),
                      radius: 0.85,
                      colors: [
                        Colors.white.withValues(alpha: 0.4),
                        widget.accent.withValues(alpha: 0.35),
                        widget.accent.withValues(alpha: 0.15),
                        const Color(0xFF0F172A).withValues(alpha: 0.6),
                      ],
                      stops: const [0.0, 0.35, 0.7, 1.0],
                    ),
                  ),
                ),
                // 2. Glowing Microphone Icon inside the transparent glass ball
                Icon(
                  Icons.mic_rounded,
                  size: 26,
                  color: Colors.white,
                  shadows: [
                    Shadow(
                      color: widget.accent,
                      blurRadius: 12 + (val * 6),
                    ),
                    const Shadow(
                      color: Colors.white,
                      blurRadius: 6,
                    ),
                  ],
                ),
                // 3. Top Specular Glass Reflection
                Positioned(
                  top: 7,
                  left: 10,
                  child: Container(
                    width: 20,
                    height: 10,
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.all(Radius.elliptical(10, 5)),
                      gradient: LinearGradient(
                        colors: [
                          Colors.white.withValues(alpha: 0.85),
                          Colors.white.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                ),
                // 4. Glass Refractive Rim Border
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.55),
                      width: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Simple top bar with back button + title, reused across sub-screens.
class SubScreenTopBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;

  const SubScreenTopBar({super.key, required this.title, this.actions});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
        onPressed: () => Navigator.of(context).maybePop(),
      ),
      title: Text(title,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17)),
      centerTitle: false,
      actions: actions,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
