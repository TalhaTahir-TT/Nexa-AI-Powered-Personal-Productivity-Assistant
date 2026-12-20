import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/settings_widgets.dart';

class PrivacySecurityScreen extends StatefulWidget {
  const PrivacySecurityScreen({super.key});
  @override
  State<PrivacySecurityScreen> createState() => _PrivacySecurityScreenState();
}

class _PrivacySecurityScreenState extends State<PrivacySecurityScreen> {
  bool biometricLogin = true;
  bool twoFactor = false;
  bool appLock = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const SubScreenTopBar(title: 'Privacy & Security'),
      body: WallpaperBackground(
        child: SafeArea(
          top: false,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const SectionLabel('Data & Privacy'),
              const SettingsListRow(
                icon: Icons.data_usage_rounded,
                title: 'Task Usage',
                subtitle: 'Control data collection',
              ),
              const SizedBox(height: 10),
              SettingsListRow(
                icon: Icons.delete_sweep_outlined,
                title: 'Clear Chat History',
                subtitle: 'Remove all conversations',
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      backgroundColor: AppColors.surfaceLight,
                      duration: Duration(seconds: 3),
                      content: Text('Chat history cleared successfully'),
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
              const SettingsListRow(
                icon: Icons.download_outlined,
                title: 'Export Your Data',
                subtitle: 'Download your data',
              ),
              const SizedBox(height: 10),
              const SettingsListRow(
                icon: Icons.delete_outline_rounded,
                iconColor: Color(0xFFEF4444),
                titleColor: Color(0xFFEF4444),
                title: 'Delete Account',
                subtitle: 'Permanently delete your account',
              ),
              const SizedBox(height: 20),
              const SectionLabel('Security'),
              SettingsListRow(
                icon: Icons.fingerprint_rounded,
                title: 'Biometric Login',
                subtitle: 'Use fingerprint or face ID',
                trailing: Switch(value: biometricLogin, onChanged: (v) => setState(() => biometricLogin = v), activeThumbColor: AppColors.primaryBlue),
              ),
              const SizedBox(height: 10),
              SettingsListRow(
                icon: Icons.verified_user_outlined,
                title: 'Two-Factor Authentication',
                subtitle: 'Add extra security',
                trailing: Switch(value: twoFactor, onChanged: (v) => setState(() => twoFactor = v), activeThumbColor: AppColors.primaryBlue),
              ),
              const SizedBox(height: 10),
              SettingsListRow(
                icon: Icons.lock_outline_rounded,
                title: 'App Lock',
                subtitle: 'Protect app with PIN',
                trailing: Switch(value: appLock, onChanged: (v) => setState(() => appLock = v), activeThumbColor: AppColors.primaryBlue),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
