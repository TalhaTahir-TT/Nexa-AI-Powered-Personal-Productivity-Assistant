import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../utils/session_manager.dart';
import '../screens/notifications_settings_screen.dart';

/// Clean minimal top bar containing:
/// 1. 3-line Hamburger Menu icon (opens drawer)
/// 2. Logo + Text (NEXA AI Assistant)
/// 3. Notification icon
/// 4. User profile ("Talha Tahir")
/// With no outer container border.
class TopMenuBar extends StatelessWidget {
  final VoidCallback? onProfileTap;

  const TopMenuBar({
    super.key,
    this.onProfileTap,
  });

  @override
  Widget build(BuildContext context) {
    final cardColor = AppColors.card;
    final textPrimaryColor = AppColors.textPrimary;
    final textSecondaryColor = AppColors.textSecondary;
    final primaryBlueColor = AppColors.primaryBlue;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      color: Colors.transparent,
      child: Row(
        children: [
          // 1. 3-Line Hamburger Menu Icon (opens drawer)
          Builder(
            builder: (menuContext) => GestureDetector(
              onTap: () => Scaffold.of(menuContext).openDrawer(),
              child: Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: cardColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.menu_rounded,
                  color: textPrimaryColor,
                  size: 18,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),

          // 2. Logo + Text (NEXA AI Assistant)
          const NexaLogo(size: 26, showWordmark: false),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'NEXA',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 13.5,
                  letterSpacing: 2,
                  color: textPrimaryColor,
                ),
              ),
              Text(
                'AI Assistant',
                style: TextStyle(
                  fontSize: 9,
                  color: textSecondaryColor,
                ),
              ),
            ],
          ),
          const Spacer(),

          // 3. Notification Icon
          GestureDetector(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const NotificationsSettingsScreen(),
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: cardColor,
                shape: BoxShape.circle,
              ),
              child: Stack(
                children: [
                  Icon(
                    Icons.notifications_none_rounded,
                    color: textPrimaryColor,
                    size: 18,
                  ),
                  const Positioned(
                    right: 0,
                    top: 0,
                    child: CircleAvatar(
                      radius: 3.5,
                      backgroundColor: Color(0xFFEF4444),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),

          // 4. User Profile ("Talha Tahir")
          GestureDetector(
            onTap: onProfileTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 11,
                    backgroundColor: primaryBlueColor,
                    child: const Icon(Icons.person, size: 13, color: Colors.white),
                  ),
                  const SizedBox(width: 6),
                  ValueListenableBuilder<String>(
                    valueListenable: CurrentUser.name,
                    builder: (context, name, _) {
                      return Text(
                        name,
                        style: TextStyle(
                          fontSize: 12,
                          color: textPrimaryColor,
                          fontWeight: FontWeight.w600,
                        ),
                      );
                    },
                  ),
                  const SizedBox(width: 2),
                  Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 16,
                    color: textSecondaryColor,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
