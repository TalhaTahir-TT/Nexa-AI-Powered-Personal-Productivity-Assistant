import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/settings_widgets.dart';
import '../widgets/app_bottom_nav.dart';
import 'account_screen.dart';
import 'subscription_plans_screen.dart';
import 'voice_speech_screen.dart';
import 'ai_preferences_screen.dart';
import 'notifications_settings_screen.dart';
import 'privacy_security_screen.dart';
import 'appearance_screen.dart';

class _Row {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final Widget Function() builder;
  const _Row(this.icon, this.color, this.title, this.subtitle, this.builder);
}

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final _rows = [
    _Row(Icons.person_outline_rounded, AppColors.primaryBlue, 'Account', 'Manage your profile',
        () => const AccountScreen()),
    _Row(Icons.workspace_premium_rounded, const Color(0xFF8B5CF6), 'Subscription', 'View your plan',
        () => const SubscriptionPlansScreen()),
    _Row(Icons.mic_none_rounded, AppColors.primaryBlue, 'Voice & Speech', 'Voice settings',
        () => const VoiceSpeechScreen()),
    _Row(Icons.psychology_outlined, const Color(0xFF8B5CF6), 'AI Preferences', 'Assistant behavior',
        () => const AiPreferencesScreen()),
    _Row(Icons.notifications_none_rounded, AppColors.primaryBlue, 'Notifications', 'Alerts & reminders',
        () => const NotificationsSettingsScreen()),
    _Row(Icons.shield_outlined, const Color(0xFF22C55E), 'Privacy & Security', 'Data & permissions',
        () => const PrivacySecurityScreen()),
    _Row(Icons.palette_outlined, const Color(0xFFF59E0B), 'Appearance', 'Dark / Light mode',
        () => const AppearanceScreen()),
    _Row(Icons.language_rounded, AppColors.cyan, 'Language', 'English',
        () => const AppearanceScreen(initialTab: 1)),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: WallpaperBackground(
        child: SafeArea(
          child: Column(
            children: [
              // Top Header with working User Profile icon
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: Row(
                  children: [
                    const NexaLogoMark(size: 34),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('NEXA', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, letterSpacing: 2)),
                          Text('Think • Speak • Get It Done',
                              style: TextStyle(fontSize: 9.5, color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                    // Working User Profile Icon
                    GestureDetector(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const AccountScreen()),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.primaryBlue.withValues(alpha: 0.6), width: 1.5),
                        ),
                        child: const CircleAvatar(
                          radius: 15,
                          backgroundColor: AppColors.surfaceLight,
                          child: Icon(Icons.person, size: 17, color: AppColors.primaryBlue),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Settings', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
                    SizedBox(height: 4),
                    Text('Manage your app preferences',
                        style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary)),
                  ],
                ),
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _rows.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    final r = _rows[i];
                    return SettingsListRow(
                      icon: r.icon,
                      iconColor: r.color,
                      title: r.title,
                      subtitle: r.subtitle,
                      onTap: () => Navigator.of(context)
                          .push(MaterialPageRoute(builder: (_) => r.builder())),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              // Bottom Nav matching user's screenshot exactly
              const AppBottomNav(currentIndex: 4),
            ],
          ),
        ),
      ),
    );
  }
}
