import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/settings_widgets.dart';

class NotificationsSettingsScreen extends StatefulWidget {
  const NotificationsSettingsScreen({super.key});
  @override
  State<NotificationsSettingsScreen> createState() => _NotificationsSettingsScreenState();
}

class _NotificationsSettingsScreenState extends State<NotificationsSettingsScreen> {
  bool taskReminders = true;
  bool calendarEvents = true;
  bool emailNotifications = true;
  bool systemAlerts = true;
  bool aiResponses = true;
  bool marketing = false;
  String selectedSound = 'Default';

  final List<String> notificationSounds = [
    'Default',
    'Chime',
    'Bell',
    'Marimba',
    'Whistle',
  ];

  void _showSoundPicker() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Notification Sound',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.black),
              ),
              const SizedBox(height: 12),
              ...notificationSounds.map((sound) {
                final isSelected = sound == selectedSound;
                return ListTile(
                  title: Text(sound, style: const TextStyle(fontSize: 14, color: Colors.black, fontWeight: FontWeight.w500)),
                  trailing: Icon(
                    isSelected ? Icons.radio_button_checked_rounded : Icons.radio_button_unchecked_rounded,
                    color: isSelected ? AppColors.primaryBlue : Colors.black45,
                  ),
                  onTap: () {
                    setState(() => selectedSound = sound);
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Notification sound set to $sound')),
                    );
                  },
                );
              }),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: WallpaperBackground(
        child: SafeArea(
          child: Column(
            children: [
              const SettingsHeader(
                title: 'Notifications',
                subtitle: 'Manage what Nexa alerts you about',
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    SettingsListRow(
                      icon: Icons.checklist_rounded,
                      title: 'Task Reminders',
                      subtitle: 'Due tasks & deadlines',
                      trailing: Switch(
                        value: taskReminders,
                        onChanged: (v) {
                          setState(() => taskReminders = v);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(v ? 'Task Reminders enabled' : 'Task Reminders disabled')),
                          );
                        },
                        activeThumbColor: AppColors.primaryBlue,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SettingsListRow(
                      icon: Icons.calendar_today_rounded,
                      title: 'Calendar Events',
                      subtitle: 'Upcoming events',
                      trailing: Switch(
                        value: calendarEvents,
                        onChanged: (v) {
                          setState(() => calendarEvents = v);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(v ? 'Calendar Events enabled' : 'Calendar Events disabled')),
                          );
                        },
                        activeThumbColor: AppColors.primaryBlue,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SettingsListRow(
                      icon: Icons.mail_outline_rounded,
                      title: 'Email Notifications',
                      subtitle: 'New emails & important messages',
                      trailing: Switch(
                        value: emailNotifications,
                        onChanged: (v) {
                          setState(() => emailNotifications = v);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(v ? 'Email Notifications enabled' : 'Email Notifications disabled')),
                          );
                        },
                        activeThumbColor: AppColors.primaryBlue,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SettingsListRow(
                      icon: Icons.notifications_active_outlined,
                      title: 'System Alerts',
                      subtitle: 'System actions & updates',
                      trailing: Switch(
                        value: systemAlerts,
                        onChanged: (v) {
                          setState(() => systemAlerts = v);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(v ? 'System Alerts enabled' : 'System Alerts disabled')),
                          );
                        },
                        activeThumbColor: AppColors.primaryBlue,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SettingsListRow(
                      icon: Icons.smart_toy_outlined,
                      iconColor: const Color(0xFF8B5CF6),
                      title: 'AI Responses',
                      subtitle: 'Important AI results',
                      trailing: Switch(
                        value: aiResponses,
                        onChanged: (v) {
                          setState(() => aiResponses = v);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(v ? 'AI Responses enabled' : 'AI Responses disabled')),
                          );
                        },
                        activeThumbColor: AppColors.primaryBlue,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SettingsListRow(
                      icon: Icons.campaign_outlined,
                      title: 'Marketing',
                      subtitle: 'Product updates & offers',
                      trailing: Switch(
                        value: marketing,
                        onChanged: (v) {
                          setState(() => marketing = v);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(v ? 'Marketing enabled' : 'Marketing disabled')),
                          );
                        },
                        activeThumbColor: AppColors.primaryBlue,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SettingsListRow(
                      icon: Icons.volume_up_rounded,
                      title: 'Notification Sound',
                      subtitle: selectedSound,
                      onTap: _showSoundPicker,
                    ),
                  ],
                ),
              ),
              SettingsBottomNav(currentIndex: 4, onTap: (i) {
                if (i == 4) return;
                Navigator.of(context).maybePop();
              }),
            ],
          ),
        ),
      ),
    );
  }
}
