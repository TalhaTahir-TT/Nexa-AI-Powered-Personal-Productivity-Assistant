import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_theme.dart';

/// Holds the wallpaper the user picked (null = original Nexa gradient) and
/// remembers it between app launches.
///
/// To add more wallpapers just drop image files (.jpg/.jpeg/.png/.webp)
/// into `assets/wallpapers/` - they show up in the picker automatically.
class WallpaperController {
  WallpaperController._();

  static const String folder = 'assets/wallpapers/';
  static const String _prefsKey = 'selected_wallpaper';

  /// Currently selected wallpaper asset path, or null for the default.
  static final ValueNotifier<String?> current = ValueNotifier<String?>(null);

  static bool _isImage(String p) {
    final l = p.toLowerCase();
    return l.endsWith('.jpg') ||
        l.endsWith('.jpeg') ||
        l.endsWith('.png') ||
        l.endsWith('.webp');
  }

  /// Every image found inside `assets/wallpapers/`.
  static Future<List<String>> available() async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final list = manifest
        .listAssets()
        .where((p) => p.startsWith(folder) && _isImage(p))
        .toList()
      ..sort();
    return list;
  }

  /// Call once at startup to restore the saved choice.
  static Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_prefsKey);
      if (saved != null) {
        current.value = saved;
      } else {
        current.value = 'assets/dashboard bg image.jpg';
      }
    } catch (_) {
      current.value = 'assets/dashboard bg image.jpg';
    }
  }

  /// Select a wallpaper (pass null to go back to the default dashboard background image).
  static Future<void> select(String? path) async {
    current.value = path ?? 'assets/dashboard bg image.jpg';
    try {
      final prefs = await SharedPreferences.getInstance();
      if (path == null) {
        await prefs.setString(_prefsKey, 'assets/dashboard bg image.jpg');
      } else {
        await prefs.setString(_prefsKey, path);
      }
    } catch (_) {}
  }
}

/// Screen background: the default simple Nexa background gradient.
class WallpaperBackground extends StatelessWidget {
  final Widget child;
  const WallpaperBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: AppearanceSettings.accentIndex,
      builder: (context, _, __) {
        return DecoratedBox(
          decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
          child: child,
        );
      },
    );
  }
}

/// Dashboard specific background: uses the dashboard background image.
class DashboardBackground extends StatelessWidget {
  final Widget child;
  const DashboardBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String?>(
      valueListenable: WallpaperController.current,
      builder: (context, currentPath, _) {
        final path = currentPath ?? 'assets/dashboard bg image.jpg';
        return Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(path, fit: BoxFit.cover),
            child,
          ],
        );
      },
    );
  }
}

/// Bottom sheet where the user picks a wallpaper.
Future<void> showWallpaperPicker(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => const _WallpaperPicker(),
  );
}

class _WallpaperPicker extends StatelessWidget {
  const _WallpaperPicker();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.75,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Choose Wallpaper',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(height: 14),
              Flexible(
                child: FutureBuilder<List<String>>(
                  future: WallpaperController.available()
                      .catchError((_) => <String>[]),
                  builder: (context, snap) {
                    final paths = ['assets/dashboard bg image.jpg', ...(snap.data ?? const <String>[])];
                    return ValueListenableBuilder<String?>(
                      valueListenable: WallpaperController.current,
                      builder: (context, selected, _) {
                        return GridView.builder(
                          shrinkWrap: true,
                          itemCount: paths.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            mainAxisSpacing: 10,
                            crossAxisSpacing: 10,
                            childAspectRatio: 0.56,
                          ),
                          itemBuilder: (context, i) {
                            final String path = paths[i];
                            final isSelected = selected == path || (selected == null && i == 0);
                            return _WallpaperTile(
                              path: path,
                              selected: isSelected,
                              onTap: () {
                                WallpaperController.select(path);
                                Navigator.of(context).pop();
                              },
                            );
                          },
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WallpaperTile extends StatelessWidget {
  final String path;
  final bool selected;
  final VoidCallback onTap;

  const _WallpaperTile({
    required this.path,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.primaryBlue : AppColors.divider,
            width: selected ? 2 : 1,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(path, fit: BoxFit.cover),
              if (selected)
                const Positioned(
                  top: 6,
                  right: 6,
                  child: Icon(Icons.check_circle_rounded,
                      color: AppColors.primaryBlue, size: 20),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
