import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await WallpaperController.load();
  runApp(const NexaApp());
}

class NexaApp extends StatelessWidget {
  const NexaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: AppearanceSettings.themeMode,
      builder: (context, themeVal, _) {
        return ValueListenableBuilder<int>(
          valueListenable: AppearanceSettings.accentIndex,
          builder: (context, accentVal, _) {
            final accent = AppearanceSettings.currentAccent;
            final dynamicTheme = AppTheme.darkTheme.copyWith(
              primaryColor: accent,
              colorScheme: AppTheme.darkTheme.colorScheme.copyWith(
                primary: accent,
                secondary: accent,
              ),
            );
            return ValueListenableBuilder<int>(
              valueListenable: AppearanceSettings.fontSizeIndex,
              builder: (context, fontVal, _) {
                return MaterialApp(
                  title: 'Nexa',
                  debugShowCheckedModeBanner: false,
                  theme: dynamicTheme,
                  themeMode: themeVal == 0 ? ThemeMode.light : (themeVal == 1 ? ThemeMode.dark : ThemeMode.system),
                  builder: (context, child) {
                    return MediaQuery(
                      data: MediaQuery.of(context).copyWith(
                        textScaler: TextScaler.linear(AppearanceSettings.textScaleFactor),
                      ),
                      child: child!,
                    );
                  },
                  home: const SplashScreen(),
                );
              },
            );
          },
        );
      },
    );
  }
}
