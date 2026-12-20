import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

export 'wallpaper.dart';

/// Central color & style palette matching the Nexa mockups
/// (deep navy background, glowing blue-purple accents).
class AppColors {
  static const Color background = Color(0xFF0A1128);
  static const Color surface = Color(0xFF101B3D);
  static const Color surfaceLight = Color(0xFF16224A);
  static const Color card = Color(0xFF131F42);
  static const Color primaryBlue = Color(0xFF3B82F6);
  static const Color accentPurple = Color(0xFF8B5CF6);
  static const Color cyan = Color(0xFF22D3EE);
  static const Color success = Color(0xFF22C55E);
  static const Color textPrimary = Color(0xFFF5F7FF);
  static const Color textSecondary = Color(0xFF8C9BC4);
  static const Color divider = Color(0xFF223059);

  static LinearGradient get logoGradient => LinearGradient(
    colors: [primaryBlue, primaryBlue.withValues(alpha: 0.7)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static LinearGradient get buttonGradient => LinearGradient(
    colors: [primaryBlue, primaryBlue.withValues(alpha: 0.85)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient backgroundGradient = LinearGradient(
    colors: [Color(0xFF060A1A), Color(0xFF0E1740), Color(0xFF0A1128)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}

class AppTheme {
  static ThemeData get darkTheme {
    final isLight = AppearanceSettings.isLightMode;
    final accent = AppearanceSettings.currentAccent;
    final base = isLight ? ThemeData.light() : ThemeData.dark();
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.background,
      primaryColor: accent,
      textTheme: GoogleFonts.poppinsTextTheme(base.textTheme).apply(
        bodyColor: AppColors.textPrimary,
        displayColor: AppColors.textPrimary,
      ),
      colorScheme: base.colorScheme.copyWith(
        primary: accent,
        secondary: accent,
        surface: AppColors.surface,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceLight,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        hintStyle: TextStyle(color: AppColors.textSecondary),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.surface,
        contentTextStyle: GoogleFonts.poppins(
          color: AppColors.textPrimary,
          fontSize: 13.5,
          fontWeight: FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        behavior: SnackBarBehavior.floating,
        elevation: 6,
      ),
    );
  }
}

/// Reusable gradient "primary" button used across every screen.
class GradientButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final double height;

  const GradientButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.height = 54,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: AppearanceSettings.accentIndex,
      builder: (context, _, __) {
        final accent = AppearanceSettings.currentAccent;
        return SizedBox(
          width: double.infinity,
          height: height,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [accent, accent.withValues(alpha: 0.85)],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: accent.withValues(alpha: 0.35),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: onPressed,
                child: Center(
                  child: Text(
                    label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Just the circular "N" logo mark, loaded from assets/logo.jpeg.
/// Kept separate from [NexaWordmark] so screens (e.g. the splash screen)
/// can animate the mark and the wordmark on different schedules.
class NexaLogoMark extends StatelessWidget {
  final double size;
  const NexaLogoMark({super.key, this.size = 72});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryBlue.withValues(alpha:0.45),
            blurRadius: 24,
            spreadRadius: 2,
          ),
        ],
      ),
      child: ClipOval(
        child: Image.asset(
          'assets/logo.jpeg',
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}

/// Just the gradient "NEXA" wordmark text.
class NexaWordmark extends StatelessWidget {
  final double fontSize;
  const NexaWordmark({super.key, this.fontSize = 26});

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (bounds) => AppColors.logoGradient.createShader(bounds),
      child: Text(
        'NEXA',
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w800,
          letterSpacing: 6,
          color: Colors.white,
        ),
      ),
    );
  }
}

/// The Nexa "N" logo + wordmark, loaded from assets/logo.jpeg.
/// [size] controls the width/height of the circular logo mark.
class NexaLogo extends StatelessWidget {
  final double size;
  final bool showWordmark;
  final double wordmarkFontSize;

  const NexaLogo({
    super.key,
    this.size = 72,
    this.showWordmark = true,
    this.wordmarkFontSize = 26,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        NexaLogoMark(size: size),
        if (showWordmark) ...[
          const SizedBox(height: 14),
          NexaWordmark(fontSize: wordmarkFontSize),
        ],
      ],
    );
  }
}

/// Global reactive appearance settings controller
class AppearanceSettings {
  static final ValueNotifier<int> themeMode = ValueNotifier<int>(1); // 0 Light, 1 Dark, 2 Auto
  static final ValueNotifier<int> accentIndex = ValueNotifier<int>(0);
  static final ValueNotifier<int> fontSizeIndex = ValueNotifier<int>(1); // 0 Small, 1 Medium, 2 Large
  static final ValueNotifier<String> language = ValueNotifier<String>('English');

  static bool get isLightMode {
    final mode = themeMode.value;
    if (mode == 0) return true;
    if (mode == 1) return false;
    // Auto / System
    return WidgetsBinding.instance.platformDispatcher.platformBrightness == Brightness.light;
  }

  static Color get currentAccent {
    const colors = [
      Color(0xFF3B82F6), Color(0xFF8B5CF6), Color(0xFF22D3EE),
      Color(0xFF22C55E), Color(0xFFF59E0B), Color(0xFFEC4899), Color(0xFFD946EF),
    ];
    return colors[accentIndex.value % colors.length];
  }

  static double get textScaleFactor {
    switch (fontSizeIndex.value) {
      case 0: return 0.85;
      case 2: return 1.15;
      case 1:
      default: return 1.0;
    }
  }
}
