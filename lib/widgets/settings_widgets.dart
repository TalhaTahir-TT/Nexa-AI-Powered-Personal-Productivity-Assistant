import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'app_bottom_nav.dart';

/// Uses the standard Dashboard AppBottomNav (with glowing orb/icons) across Settings screens.
class SettingsBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int>? onTap;
  const SettingsBottomNav({super.key, required this.currentIndex, this.onTap});

  @override
  Widget build(BuildContext context) {
    return AppBottomNav(currentIndex: currentIndex, onTap: onTap);
  }
}

/// A settings-style screen header: back arrow + title, with an optional
/// subtitle line underneath (used by Account, Notifications, etc.).
class SettingsHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  const SettingsHeader({super.key, required this.title, this.subtitle});

  @override
  Widget build(BuildContext context) {
    final textSecColor = AppColors.textSecondary;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: () => Navigator.of(context).maybePop(),
                child: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
              ),
              const SizedBox(width: 16),
              Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.only(left: 34),
              child: Text(subtitle!,
                  style: TextStyle(fontSize: 12, color: textSecColor)),
            ),
          ],
        ],
      ),
    );
  }
}

/// Small uppercase-ish section label used to group rows ("Data & Privacy",
/// "Security", "Theme", etc.)
class SectionLabel extends StatelessWidget {
  final String text;
  final Color? color;
  const SectionLabel(this.text, {super.key, this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, left: 2),
      child: Text(text,
          style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: color ?? AppColors.primaryBlue)),
    );
  }
}

/// A single settings row: leading icon in a colored rounded square, a
/// title + subtitle, and a trailing widget (chevron, switch, or button).
class SettingsListRow extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? titleColor;

  const SettingsListRow({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.iconColor,
    this.trailing,
    this.onTap,
    this.titleColor,
  });

  @override
  Widget build(BuildContext context) {
    final activeIconColor = iconColor ?? AppColors.primaryBlue;
    final textSecColor = AppColors.textSecondary;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16)),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: activeIconColor.withValues(alpha:0.16),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: activeIconColor, size: 19),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 13.5, color: titleColor)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: TextStyle(fontSize: 11, color: textSecColor)),
                ],
              ),
            ),
            trailing ?? Icon(Icons.chevron_right_rounded, color: textSecColor),
          ],
        ),
      ),
    );
  }
}
