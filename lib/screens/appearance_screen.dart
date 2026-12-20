import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/settings_widgets.dart';

class AppearanceScreen extends StatefulWidget {
  final int initialTab;
  const AppearanceScreen({super.key, this.initialTab = 0});
  @override
  State<AppearanceScreen> createState() => _AppearanceScreenState();
}

class _AppearanceScreenState extends State<AppearanceScreen> {
  late int _tab = widget.initialTab;

  final _accentColors = [
    AppColors.primaryBlue, const Color(0xFF8B5CF6), const Color(0xFF22D3EE),
    const Color(0xFF22C55E), const Color(0xFFF59E0B), const Color(0xFFEC4899), const Color(0xFFD946EF),
  ];

  final _languages = const ['English', 'Urdu', 'Arabic', 'Spanish', 'French', 'German', 'Hindi', 'Chinese'];

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: AppearanceSettings.accentIndex,
      builder: (context, accentVal, _) {
        final currentAccent = AppearanceSettings.currentAccent;
        return Scaffold(
          appBar: const SubScreenTopBar(title: 'Appearance & Language'),
          body: WallpaperBackground(
            child: SafeArea(
              top: false,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(14)),
                      child: Row(children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _tab = 0),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: _tab == 0 ? currentAccent : Colors.transparent,
                                borderRadius: BorderRadius.circular(11),
                              ),
                              child: const Text('Appearance', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                            ),
                          ),
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _tab = 1),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: _tab == 1 ? currentAccent : Colors.transparent,
                                borderRadius: BorderRadius.circular(11),
                              ),
                              child: const Text('Language', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                            ),
                          ),
                        ),
                      ]),
                    ),
                  ),
                  Expanded(
                    child: _tab == 0 ? _appearanceTab() : _languageTab(),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _appearanceTab() {
    const themes = [
      (Icons.light_mode_rounded, 'Light'),
      (Icons.dark_mode_rounded, 'Dark'),
      (Icons.brightness_auto_rounded, 'Auto'),
    ];

    return ValueListenableBuilder<int>(
      valueListenable: AppearanceSettings.themeMode,
      builder: (context, themeVal, _) {
        return ValueListenableBuilder<int>(
          valueListenable: AppearanceSettings.accentIndex,
          builder: (context, accentVal, _) {
            return ValueListenableBuilder<int>(
              valueListenable: AppearanceSettings.fontSizeIndex,
              builder: (context, fontVal, _) {
                final currentAccent = AppearanceSettings.currentAccent;
                return ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    const SectionLabel('Theme'),
                    Row(
                      children: List.generate(3, (i) {
                        final selected = i == themeVal;
                        final t = themes[i];
                        return Expanded(
                          child: GestureDetector(
                            onTap: () {
                              AppearanceSettings.themeMode.value = i;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Theme set to ${t.$2}')),
                              );
                            },
                            child: Container(
                              margin: EdgeInsets.only(right: i == 2 ? 0 : 10),
                              padding: const EdgeInsets.symmetric(vertical: 18),
                              decoration: BoxDecoration(
                                color: AppColors.card,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: selected ? currentAccent : AppColors.divider, width: selected ? 1.5 : 1),
                              ),
                              child: Column(children: [
                                Container(
                                  width: 40, height: 40,
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceLight,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(t.$1, color: selected ? currentAccent : AppColors.textSecondary, size: 20),
                                ),
                                const SizedBox(height: 10),
                                Text(t.$2, style: TextStyle(fontSize: 12, fontWeight: selected ? FontWeight.w600 : FontWeight.normal)),
                              ]),
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 22),
                    const SectionLabel('Accent Color'),
                    Wrap(
                      spacing: 14,
                      runSpacing: 14,
                      children: List.generate(_accentColors.length, (i) {
                        final selected = i == accentVal;
                        return GestureDetector(
                          onTap: () {
                            AppearanceSettings.accentIndex.value = i;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Accent color updated globally')),
                            );
                          },
                          child: Container(
                            width: 38, height: 38,
                            decoration: BoxDecoration(
                              color: _accentColors[i],
                              shape: BoxShape.circle,
                              border: selected ? Border.all(color: Colors.white, width: 2.5) : null,
                              boxShadow: selected ? [BoxShadow(color: _accentColors[i].withValues(alpha: 0.6), blurRadius: 8, spreadRadius: 2)] : [],
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 22),
                    const SectionLabel('Font Size'),
                    Row(
                      children: List.generate(3, (i) {
                        final labels = ['Small', 'Medium', 'Large'];
                        final selected = i == fontVal;
                        return Expanded(
                          child: GestureDetector(
                            onTap: () {
                              AppearanceSettings.fontSizeIndex.value = i;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Font size set to ${labels[i]}')),
                              );
                            },
                            child: Container(
                              margin: EdgeInsets.only(right: i == 2 ? 0 : 10),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: AppColors.card,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: selected ? currentAccent : AppColors.divider),
                              ),
                              child: Text(labels[i], style: TextStyle(fontSize: 12, fontWeight: selected ? FontWeight.w600 : FontWeight.normal)),
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 22),
                    const SectionLabel('Wallpaper'),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16)),
                      child: Row(children: [
                        ValueListenableBuilder<String?>(
                          valueListenable: WallpaperController.current,
                          builder: (context, path, _) {
                            return ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: SizedBox(
                                width: 44, height: 44,
                                child: path == null
                                    ? DecoratedBox(decoration: BoxDecoration(gradient: AppColors.logoGradient))
                                    : Image.asset(path, fit: BoxFit.cover),
                              ),
                            );
                          },
                        ),
                        const SizedBox(width: 14),
                        const Expanded(
                          child: Text('Choose a background for your app', style: TextStyle(fontSize: 12)),
                        ),
                        TextButton(onPressed: () => showWallpaperPicker(context), child: const Text('Change')),
                      ]),
                    ),
                    const SizedBox(height: 20),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _languageTab() {
    return ValueListenableBuilder<String>(
      valueListenable: AppearanceSettings.language,
      builder: (context, langVal, _) {
        final currentAccent = AppearanceSettings.currentAccent;
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: _languages.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (context, i) {
            final lang = _languages[i];
            final selected = lang == langVal;
            return GestureDetector(
              onTap: () {
                AppearanceSettings.language.value = lang;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('App language set to $lang')),
                );
              },
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: selected ? currentAccent.withValues(alpha:0.18) : AppColors.card,
                  borderRadius: BorderRadius.circular(14),
                  border: selected ? Border.all(color: currentAccent) : null,
                ),
                child: Row(children: [
                  Expanded(child: Text(lang, style: TextStyle(fontSize: 13, fontWeight: selected ? FontWeight.w600 : FontWeight.normal))),
                  if (selected) Icon(Icons.check_circle_rounded, color: currentAccent, size: 20),
                ]),
              ),
            );
          },
        );
      },
    );
  }
}
