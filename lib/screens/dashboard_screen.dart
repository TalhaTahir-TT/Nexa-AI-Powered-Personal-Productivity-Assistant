import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/top_menu_bar.dart';
import '../widgets/nexa_app_drawer.dart';
import '../widgets/app_bottom_nav.dart';
import '../utils/activity_logger.dart';
import '../utils/session_manager.dart';
import '../services/weather_service.dart';
import 'ai_chat_screen.dart';
import 'files_folders_screen.dart';
import 'email_assistant_screen.dart';
import 'quick_actions_screen.dart';
import 'voice_listening_screen.dart';
import 'calendar_screen.dart';
import 'task_manager_screen.dart';
import 'settings_screen.dart';
import 'account_screen.dart';
import 'create_folder_screen.dart';
import 'compose_email_screen.dart';
import 'notes_screen.dart';
import 'system_control_screen.dart';
import 'subscription_plans_screen.dart';
import '../utils/screenshot_helper.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardTask {
  final String title;
  final String time;
  final String priority;
  final Color priorityColor;
  bool done;

  _DashboardTask({
    required this.title,
    required this.time,
    required this.priority,
    required this.priorityColor,
    bool? done,
  }) : done = done ?? false;
}

class _DashboardScreenState extends State<DashboardScreen> {
  final GlobalKey _screenKey = GlobalKey();
  final TextEditingController _promptController = TextEditingController();
  bool _isWeatherRefreshing = false;

  final List<_DashboardTask> _tasks = [];

  @override
  void initState() {
    super.initState();
    WeatherService.fetchWeather();
  }

  String _getCurrentDayString() {
    final now = DateTime.now();
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final weekdayName = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'][now.weekday - 1];
    return '$weekdayName, ${months[now.month - 1]} ${now.day}';
  }

  String _getCurrentTimeString() {
    final now = DateTime.now();
    int hour = now.hour;
    final minute = now.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'PM' : 'AM';
    if (hour == 0) {
      hour = 12;
    } else if (hour > 12) {
      hour -= 12;
    }
    return '$hour:$minute $period';
  }

  @override
  void dispose() {
    _promptController.dispose();
    super.dispose();
  }

  void _submitPrompt() {
    final query = _promptController.text.trim();
    if (query.isNotEmpty) {
      _promptController.clear();
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const AiChatScreen()),
      );
    }
  }

  void _showThemeModePicker() {
    final dividerColor = AppColors.divider;
    final surfaceColor = AppColors.surface;
    final cardColor = AppColors.card;
    final primaryBlueColor = AppColors.primaryBlue;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: surfaceColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: dividerColor,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Select Theme Mode',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _themeOptionTile(
                    icon: Icons.dark_mode_rounded,
                    color: AppColors.accentPurple,
                    title: 'Dark Theme',
                    subtitle: 'Deep Navy & Neon Cyber Palette (Default)',
                    isSelected: AppearanceSettings.themeMode.value == 1,
                    onTap: () {
                      AppearanceSettings.themeMode.value = 1;
                      setState(() {});
                      Navigator.of(sheetContext).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Dark Theme Applied'),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  _themeOptionTile(
                    icon: Icons.light_mode_rounded,
                    color: const Color(0xFFF59E0B),
                    title: 'Light Theme',
                    subtitle: 'Bright Clean Daylight Palette',
                    isSelected: AppearanceSettings.themeMode.value == 0,
                    onTap: () {
                      AppearanceSettings.themeMode.value = 0;
                      setState(() {});
                      Navigator.of(sheetContext).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Light Theme Applied'),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  _themeOptionTile(
                    icon: Icons.brightness_auto_rounded,
                    color: primaryBlueColor,
                    title: 'Auto (System Default)',
                    subtitle: 'Automatically sync with device system appearance',
                    isSelected: AppearanceSettings.themeMode.value == 2,
                    onTap: () {
                      AppearanceSettings.themeMode.value = 2;
                      setState(() {});
                      Navigator.of(sheetContext).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Auto System Theme Applied'),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  Divider(color: dividerColor),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      showWallpaperPicker(context);
                    },
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: primaryBlueColor.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.wallpaper_rounded,
                            color: primaryBlueColor,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'Custom Background Wallpapers...',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: primaryBlueColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _themeOptionTile({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final primaryColor = AppColors.primaryBlue;
    final cardColor = AppColors.card;
    final secColor = AppColors.textSecondary;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected
              ? primaryColor.withValues(alpha: 0.18)
              : cardColor,
          borderRadius: BorderRadius.circular(14),
          border: isSelected ? Border.all(color: primaryColor) : null,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 11,
                      color: secColor,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check_circle_rounded,
                color: primaryColor,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }

  void _showProfileMenu() {
    final primaryBlueColor = AppColors.primaryBlue;
    final dividerColor = AppColors.divider;
    final textSecColor = AppColors.textSecondary;
    final accentPurpleColor = AppColors.accentPurple;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: dividerColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: primaryBlueColor,
                  child: ValueListenableBuilder<String>(
                    valueListenable: CurrentUser.name,
                    builder: (context, name, _) => Text(
                      name.isNotEmpty ? name[0].toUpperCase() : 'T',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                title: ValueListenableBuilder<String>(
                  valueListenable: CurrentUser.name,
                  builder: (context, name, _) => Text(
                    name,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
                subtitle: ValueListenableBuilder<String>(
                  valueListenable: CurrentUser.email,
                  builder: (context, email, _) => Text(
                    email,
                    style: TextStyle(color: textSecColor, fontSize: 12),
                  ),
                ),
              ),
              Divider(color: dividerColor),
              ListTile(
                leading: Icon(Icons.person_outline, color: primaryBlueColor),
                title: const Text('Account Details', style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AccountScreen()));
                },
              ),
              ListTile(
                leading: Icon(Icons.palette_outlined, color: accentPurpleColor),
                title: const Text('Change Wallpaper & Theme', style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  _showThemeModePicker();
                },
              ),
              ListTile(
                leading: Icon(Icons.settings_outlined, color: textSecColor),
                title: const Text('Settings', style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SettingsScreen()));
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final textSecColor = AppColors.textSecondary;
    final cardColor = AppColors.card;
    final primaryBlueColor = AppColors.primaryBlue;

    return RepaintBoundary(
      key: _screenKey,
      child: Scaffold(
      drawer: const NexaAppDrawer(currentRoute: 'Home'),
      bottomNavigationBar: const AppBottomNav(currentIndex: 0),
      body: DashboardBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Navigation Header
                TopMenuBar(
                  onProfileTap: _showProfileMenu,
                ),
                const SizedBox(height: 14),

                // Greeting Header (Matching Screenshot)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '👋 Good Morning,',
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.white70,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 2),
                    ValueListenableBuilder<String>(
                      valueListenable: CurrentUser.name,
                      builder: (context, name, _) {
                        return Text(
                          name,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            letterSpacing: 0.5,
                          ),
                        );
                      },
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Your AI assistant is ready. What would you like to do today?',
                      style: TextStyle(
                        color: textSecColor,
                        fontSize: 13,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // Ask Nexa Prompt Search Bar
                Container(
                  height: 52,
                  padding: const EdgeInsets.only(left: 14, right: 6),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: primaryBlueColor.withValues(alpha: 0.35)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.search_rounded, color: textSecColor, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _promptController,
                          style: const TextStyle(color: Colors.white, fontSize: 13.5),
                          onSubmitted: (_) => _submitPrompt(),
                          decoration: InputDecoration(
                            hintText: 'Ask Nexa anything...',
                            hintStyle: TextStyle(color: textSecColor, fontSize: 13.5),
                            border: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const VoiceListeningScreen()),
                        ),
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: AppColors.buttonGradient,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primaryBlue.withValues(alpha: 0.4),
                                blurRadius: 10,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                          child: const Icon(Icons.mic_rounded, color: Colors.white, size: 20),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // Core 6 Feature Cards arranged in 2 Rows (3 Columns each)
                Column(
                  children: [
                    Row(
                      children: [
                        Expanded(child: _featureCard('AI Chat', 'Get answers &\nsolve problems', Icons.chat_bubble_outline_rounded, const Color(0xFF3B82F6), const AiChatScreen())),
                        const SizedBox(width: 10),
                        Expanded(child: _featureCard('Voice Assistant', 'Speak & get\nthings done', Icons.mic_none_rounded, const Color(0xFF8B5CF6), const VoiceListeningScreen())),
                        const SizedBox(width: 10),
                        Expanded(child: _featureCard('File Manager', 'Search & organize\nfiles', Icons.folder_open_rounded, const Color(0xFF10B981), const FilesFoldersScreen())),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(child: _featureCard('Email Assistant', 'Read, reply &\nmanage', Icons.mail_outline_rounded, const Color(0xFFF59E0B), const EmailAssistantScreen())),
                        const SizedBox(width: 10),
                        Expanded(child: _featureCard('Calendar', 'Schedule &\nmanage day', Icons.calendar_today_rounded, const Color(0xFF8B5CF6), const CalendarScreen())),
                        const SizedBox(width: 10),
                        Expanded(child: _featureCard('More', 'Explore all\nfeatures', Icons.grid_view_rounded, const Color(0xFF22D3EE), const QuickActionsScreen())),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Today's Tasks Section
                _todaysTasksCard(),
                const SizedBox(height: 16),

                // Weather Card
                _weatherCard(),
                const SizedBox(height: 20),

                // Quick Actions & Recent Activity
                LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth > 600) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: _quickActionsCard()),
                          const SizedBox(width: 14),
                          Expanded(child: _recentActivityCard()),
                        ],
                      );
                    } else {
                      return Column(
                        children: [
                          _quickActionsCard(),
                          const SizedBox(height: 16),
                          _recentActivityCard(),
                        ],
                      );
                    }
                  },
                ),
                const SizedBox(height: 20),

                // Subscription Pro Banner
                _upgradeProBanner(),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

  // Feature Card Container matching screenshot design
  Widget _featureCard(String title, String subtitle, IconData icon, Color color, Widget targetScreen) {
    final cardColor = AppColors.card;
    final dividerColor = AppColors.divider;
    final textSecColor = AppColors.textSecondary;

    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => targetScreen),
      ),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: dividerColor.withValues(alpha: 0.5)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: 10),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: Colors.white),
            ),
            const SizedBox(height: 3),
            Text(
              subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 10.5, color: textSecColor, height: 1.25),
            ),
          ],
        ),
      ),
    );
  }

  void _addDashboardTaskDialog() {
    final titleCtrl = TextEditingController();
    final timeCtrl = TextEditingController(text: '09:00 AM');
    String selectedPriority = 'High';
    Color selectedPriorityColor = const Color(0xFFEF4444);

    final primaryColor = AppColors.primaryBlue;
    final cardColor = AppColors.card;
    final dividerColor = AppColors.divider;
    final textSecColor = AppColors.textSecondary;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
                left: 20,
                right: 20,
                top: 16,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: dividerColor,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: primaryColor.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.add_task_rounded,
                          color: primaryColor,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'Add Today\'s Task',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Task Title',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: textSecColor),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: dividerColor),
                    ),
                    child: TextField(
                      controller: titleCtrl,
                      style: const TextStyle(color: Colors.white, fontSize: 13.5),
                      decoration: InputDecoration(
                        hintText: 'Enter task description...',
                        hintStyle: TextStyle(color: textSecColor),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Scheduled Time',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: textSecColor),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: dividerColor),
                    ),
                    child: TextField(
                      controller: timeCtrl,
                      style: const TextStyle(color: Colors.white, fontSize: 13.5),
                      decoration: InputDecoration(
                        hintText: 'e.g. 09:00 AM, 02:00 PM',
                        hintStyle: TextStyle(color: textSecColor),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Priority',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: textSecColor),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      _priorityOptionChip('High', const Color(0xFFEF4444), selectedPriority == 'High', () {
                        setModalState(() {
                          selectedPriority = 'High';
                          selectedPriorityColor = const Color(0xFFEF4444);
                        });
                      }),
                      const SizedBox(width: 8),
                      _priorityOptionChip('Medium', const Color(0xFFF59E0B), selectedPriority == 'Medium', () {
                        setModalState(() {
                          selectedPriority = 'Medium';
                          selectedPriorityColor = const Color(0xFFF59E0B);
                        });
                      }),
                      const SizedBox(width: 8),
                      _priorityOptionChip('Low', const Color(0xFF22C55E), selectedPriority == 'Low', () {
                        setModalState(() {
                          selectedPriority = 'Low';
                          selectedPriorityColor = const Color(0xFF22C55E);
                        });
                      }),
                    ],
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: ElevatedButton(
                      onPressed: () {
                        final title = titleCtrl.text.trim();
                        if (title.isEmpty) return;

                        setState(() {
                          _tasks.add(_DashboardTask(
                            title: title,
                            time: timeCtrl.text.trim().isEmpty ? 'Today' : timeCtrl.text.trim(),
                            priority: selectedPriority,
                            priorityColor: selectedPriorityColor,
                          ));
                        });

                        ActivityLogger.log(
                          title: 'Added task "$title"',
                          icon: Icons.task_alt_rounded,
                          color: const Color(0xFF22C55E),
                        );

                        Navigator.of(sheetContext).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Added task "$title"'),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryBlue,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Add Task', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _priorityOptionChip(String label, Color color, bool selected, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? color.withValues(alpha: 0.25) : AppColors.card,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: selected ? color : AppColors.divider),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: selected ? color : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _todaysTasksCard() {
    final primaryColor = AppColors.primaryBlue;
    final cardColor = AppColors.card;
    final dividerColor = AppColors.divider;
    final textSecColor = AppColors.textSecondary;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: dividerColor.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.check_box_outlined, color: primaryColor, size: 20),
              const SizedBox(width: 8),
              const Text(
                "Today's Tasks",
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: Colors.white),
              ),
              const Spacer(),
              // Add Task + Button
              GestureDetector(
                onTap: _addDashboardTaskDialog,
                child: Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: primaryColor.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.add_rounded, color: primaryColor, size: 16),
                ),
              ),
              const SizedBox(width: 10),
              GestureDetector(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const TaskManagerScreen()),
                ),
                child: Text(
                  'View All',
                  style: TextStyle(color: primaryColor, fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_tasks.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 24),
              alignment: Alignment.center,
              child: Column(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: primaryColor.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.check_circle_outline_rounded,
                      color: primaryColor,
                      size: 26,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'No tasks for today',
                    style: TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Tap "+" to add a task',
                    style: TextStyle(color: textSecColor, fontSize: 11.5),
                  ),
                ],
              ),
            )
          else
            ..._tasks.map((t) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceLight.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => setState(() => t.done = !t.done),
                          child: Icon(
                            t.done ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                            color: t.done ? AppColors.success : primaryColor,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            t.title,
                            style: TextStyle(
                              fontSize: 12.5,
                              decoration: t.done ? TextDecoration.lineThrough : null,
                              color: t.done ? textSecColor : Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        Text(
                          t.time,
                          style: TextStyle(fontSize: 10.5, color: textSecColor),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: t.priorityColor.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            t.priority,
                            style: TextStyle(fontSize: 9.5, color: t.priorityColor, fontWeight: FontWeight.w600),
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () {
                            final deletedTitle = t.title;
                            setState(() {
                              _tasks.remove(t);
                            });
                            ScaffoldMessenger.of(context).clearSnackBars();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                duration: const Duration(seconds: 3),
                                content: Text('Removed "$deletedTitle"'),
                              ),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEF4444).withValues(alpha: 0.15),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.delete_outline_rounded,
                              size: 16,
                              color: Color(0xFFEF4444),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )),
        ],
      ),
    );
  }

  Widget _weatherCard() {
    return ValueListenableBuilder<WeatherData?>(
      valueListenable: WeatherService.current,
      builder: (context, weatherData, _) {
        final currentDay = weatherData?.dateStr ?? _getCurrentDayString();
        final currentTime = weatherData?.timeStr ?? _getCurrentTimeString();
        final temp = weatherData?.temp ?? 28;
        final condition = weatherData?.condition ?? 'Partly Cloudy';
        final high = weatherData?.high ?? 32;
        final low = weatherData?.low ?? 19;
        final feelsLike = weatherData?.feelsLike ?? 30;
        final humidity = weatherData?.humidity ?? 62;
        final windKm = weatherData?.windKm ?? 12;
        final visibility = weatherData?.visibility ?? '10 km';
        final pressure = weatherData?.pressure ?? 1012;
        final sunrise = weatherData?.sunrise ?? '6:24 AM';
        final sunset = weatherData?.sunset ?? '5:32 PM';
        final List<Map<String, dynamic>> hourly = weatherData?.hourly ?? [
          {'time': '4:00 PM', 'temp': '29°C'},
          {'time': '5:00 PM', 'temp': '27°C'},
          {'time': '6:00 PM', 'temp': '28°C'},
          {'time': '7:00 PM', 'temp': '29°C'},
          {'time': '8:00 PM', 'temp': '28°C'},
          {'time': '9:00 PM', 'temp': '27°C'},
          {'time': '10:00 PM', 'temp': '29°C'},
          {'time': '11:00 PM', 'temp': '27°C'},
          {'time': '12:00 AM', 'temp': '28°C'},
          {'time': '1:00 AM', 'temp': '29°C'},
          {'time': '2:00 AM', 'temp': '28°C'},
        ];

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF2563EB), Color(0xFF1D4ED8), Color(0xFF1E40AF)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF1D4ED8).withValues(alpha: 0.4),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Location Header + Live API Badge
              Row(
                children: [
                  const Icon(Icons.location_on_rounded, color: Colors.white, size: 20),
                  const SizedBox(width: 6),
                  Text(
                    weatherData?.location ?? 'Islamabad, Pakistan',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: Color(0xFF22C55E),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                        const Text(
                          'Live API',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: _isWeatherRefreshing
                        ? null
                        : () {
                            final messenger = ScaffoldMessenger.of(context);
                            setState(() => _isWeatherRefreshing = true);
                            WeatherService.fetchWeather().then((_) {
                              if (mounted) {
                                setState(() => _isWeatherRefreshing = false);
                                messenger.showSnackBar(
                                  SnackBar(
                                    content: Text('Weather updated for Islamabad · $currentTime'),
                                  ),
                                );
                              }
                            });
                          },
                    child: AnimatedRotation(
                      turns: _isWeatherRefreshing ? 1.0 : 0.0,
                      duration: const Duration(milliseconds: 800),
                      child: const Icon(
                        Icons.refresh_rounded,
                        size: 18,
                        color: Colors.white70,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              Text(
                '$currentDay  •  $currentTime',
                style: const TextStyle(fontSize: 12, color: Colors.white70),
              ),
              const SizedBox(height: 16),

              // 2. Middle Row: Temp & Condition (Left) + Detailed Stats Card Grid (Right)
              LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth > 580;
                  final mainTempWidget = Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                Text(
                                  '$temp',
                                  style: const TextStyle(
                                    fontSize: 52,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                    height: 1.0,
                                  ),
                                ),
                                const Text(
                                  '°C',
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white70,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              condition,
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(Icons.arrow_upward_rounded, color: Color(0xFFEF4444), size: 14),
                                Text(' $high°C', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: Colors.white)),
                                const Text('   |   ', style: TextStyle(color: Colors.white60, fontSize: 12)),
                                const Icon(Icons.arrow_downward_rounded, color: Color(0xFF60A5FA), size: 14),
                                Text(' $low°C', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: Colors.white)),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.wb_sunny_rounded,
                        color: Color(0xFFF59E0B),
                        size: 64,
                      ),
                    ],
                  );

                  final statsCardWidget = Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
                    ),
                    child: Column(
                      children: [
                        // Top Row Stats
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _weatherStatTile(Icons.thermostat_rounded, 'Feels Like', '$feelsLike°C'),
                            _weatherStatTile(Icons.water_drop_rounded, 'Humidity', '$humidity%'),
                            _weatherStatTile(Icons.air_rounded, 'Wind', '$windKm km/h'),
                          ],
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: Divider(color: Colors.white24, height: 1),
                        ),
                        // Bottom Row Stats
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _weatherStatTile(Icons.visibility_rounded, 'Visibility', visibility),
                            _weatherStatTile(Icons.speed_rounded, 'Pressure', '$pressure hPa'),
                            _weatherStatTile(Icons.wb_twilight_rounded, 'Sunrise', sunrise),
                            _weatherStatTile(Icons.nightlight_round, 'Sunset', sunset),
                          ],
                        ),
                      ],
                    ),
                  );

                  if (isWide) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(flex: 4, child: mainTempWidget),
                        const SizedBox(width: 14),
                        Expanded(flex: 6, child: statsCardWidget),
                      ],
                    );
                  }

                  return Column(
                    children: [
                      mainTempWidget,
                      const SizedBox(height: 14),
                      statsCardWidget,
                    ],
                  );
                },
              ),
              const SizedBox(height: 18),

              // 3. Bottom Today's Hourly Forecast Section
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.access_time_rounded, color: Colors.white, size: 15),
                        SizedBox(width: 6),
                        Text(
                          "Today's Hourly Forecast (1-Hour Interval)",
                          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: Colors.white),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 100,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: hourly.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (context, i) {
                          final h = hourly[i];
                          return Container(
                            width: 72,
                            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  h['time'] ?? '',
                                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Colors.white70),
                                ),
                                const SizedBox(height: 6),
                                const Icon(Icons.wb_sunny_rounded, color: Color(0xFFF59E0B), size: 20),
                                const SizedBox(height: 6),
                                Text(
                                  h['temp'] ?? '',
                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.white),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _weatherStatTile(IconData icon, String label, String value) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white70, size: 14),
            const SizedBox(width: 4),
            Text(label, style: const TextStyle(fontSize: 10, color: Colors.white70)),
          ],
        ),
        const SizedBox(height: 3),
        Text(value, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: Colors.white)),
      ],
    );
  }

  Widget _quickActionsCard() {
    final primaryColor = AppColors.primaryBlue;
    final cardColor = AppColors.card;
    final dividerColor = AppColors.divider;
    final textSecColor = AppColors.textSecondary;

    final actions = [
      ('Create Folder', Icons.folder_open_rounded, const Color(0xFF06B6D4), const CreateFolderScreen()),
      ('Open App', Icons.apps_rounded, primaryColor, const SystemControlScreen()),
      ('Screenshot', Icons.camera_enhance_rounded, const Color(0xFF8B5CF6), null),
      ('Send Email', Icons.send_rounded, const Color(0xFF22C55E), const ComposeEmailScreen()),
      ('Add Task', Icons.add_task_rounded, const Color(0xFFF59E0B), const TaskManagerScreen()),
      ('Add Note', Icons.note_add_rounded, const Color(0xFFEC4899), const NotesScreen()),
      ('Open Website', Icons.public_rounded, primaryColor, null),
      ('System Info', Icons.developer_board_rounded, const Color(0xFF64748B), const SystemControlScreen()),
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: dividerColor.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.bolt_rounded, color: primaryColor, size: 20),
              const SizedBox(width: 8),
              const Text('Quick Actions', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: Colors.white)),
              const Spacer(),
              GestureDetector(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const QuickActionsScreen()),
                ),
                child: Text('View All', style: TextStyle(color: primaryColor, fontSize: 12, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 14),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: actions.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 0.85,
            ),
            itemBuilder: (context, i) {
              final a = actions[i];
              return GestureDetector(
                onTap: () {
                  if (a.$1 == 'Screenshot') {
                    ScreenshotHelper.captureAndShowPreview(context, _screenKey);
                  } else if (a.$4 != null) {
                    Navigator.of(context).push(MaterialPageRoute(builder: (_) => a.$4!));
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Triggered "${a.$1}" action')),
                    );
                  }
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLight.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: a.$3.withValues(alpha: 0.18),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(a.$2, color: a.$3, size: 18),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        a.$1,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 10, color: textSecColor, fontWeight: FontWeight.w500),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _recentActivityCard() {
    final primaryColor = AppColors.primaryBlue;
    final cardColor = AppColors.card;
    final dividerColor = AppColors.divider;
    final textSecColor = AppColors.textSecondary;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: dividerColor.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.access_time_rounded, color: primaryColor, size: 20),
              const SizedBox(width: 8),
              const Text('Recent Activity', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: Colors.white)),
              const Spacer(),
              GestureDetector(
                onTap: () => setState(() {}),
                child: Icon(Icons.refresh_rounded, size: 16, color: textSecColor),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (ActivityLogger.activities.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: Text(
                  'No recent activity yet.\nYour actions will appear here!',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: textSecColor, height: 1.4),
                ),
              ),
            )
          else
            ...ActivityLogger.activities.take(4).map((act) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: act.color.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(act.icon, color: act.color, size: 18),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(act.title, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Colors.white)),
                          Text(act.time, style: TextStyle(fontSize: 10.5, color: textSecColor)),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _upgradeProBanner() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1E1B4B), Color(0xFF312E81), Color(0xFF1E3A8A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF8B5CF6).withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF59E0B).withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.workspace_premium_rounded, color: Color(0xFFF59E0B), size: 28),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Upgrade to Nexa Pro',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: Colors.white),
                ),
                SizedBox(height: 2),
                Text(
                  'Unlock advanced features, higher AI limits and more productivity tools.',
                  style: TextStyle(fontSize: 11, color: Colors.white70, height: 1.3),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SubscriptionPlansScreen()),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('View Plans', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white)),
                SizedBox(width: 4),
                Icon(Icons.arrow_forward_rounded, size: 14, color: Colors.white),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
