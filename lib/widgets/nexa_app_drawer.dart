import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../screens/dashboard_screen.dart';
import '../screens/ai_chat_screen.dart';
import '../screens/voice_listening_screen.dart';
import '../screens/task_manager_screen.dart';
import '../screens/calendar_screen.dart';
import '../screens/files_folders_screen.dart';
import '../screens/email_assistant_screen.dart';
import '../screens/notes_screen.dart';
import '../screens/automation_workflows_screen.dart';
import '../screens/quick_actions_screen.dart';

/// Side navigation drawer matching Image 3 design.
class NexaAppDrawer extends StatelessWidget {
  final String currentRoute;

  const NexaAppDrawer({
    super.key,
    this.currentRoute = 'Home',
  });

  Widget _drawerItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      decoration: BoxDecoration(
        gradient: isSelected ? AppColors.logoGradient : null,
        color: isSelected ? null : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: isSelected ? Colors.white : AppColors.textSecondary,
          size: 20,
        ),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? Colors.white : AppColors.textSecondary,
          ),
        ),
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(24)),
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Drawer Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
              child: Row(
                children: [
                  const NexaLogo(size: 32, showWordmark: false),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'NEXA',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                          letterSpacing: 3,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        'AI Assistant',
                        style: TextStyle(
                          fontSize: 10,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Divider(color: AppColors.divider, height: 24),

            // Navigation Items List
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  _drawerItem(
                    context: context,
                    icon: Icons.home_rounded,
                    title: 'Home',
                    isSelected: currentRoute == 'Home',
                    onTap: () {
                      Navigator.of(context).pop();
                      if (currentRoute != 'Home') {
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(builder: (_) => const DashboardScreen()),
                        );
                      }
                    },
                  ),
                  _drawerItem(
                    context: context,
                    icon: Icons.chat_bubble_outline_rounded,
                    title: 'Chat',
                    isSelected: currentRoute == 'Chat',
                    onTap: () {
                      Navigator.of(context).pop();
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const AiChatScreen()),
                      );
                    },
                  ),
                  _drawerItem(
                    context: context,
                    icon: Icons.mic_rounded,
                    title: 'Voice',
                    isSelected: currentRoute == 'Voice',
                    onTap: () {
                      Navigator.of(context).pop();
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const VoiceListeningScreen()),
                      );
                    },
                  ),
                  _drawerItem(
                    context: context,
                    icon: Icons.task_alt_rounded,
                    title: 'Tasks',
                    isSelected: currentRoute == 'Tasks',
                    onTap: () {
                      Navigator.of(context).pop();
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const TaskManagerScreen()),
                      );
                    },
                  ),
                  _drawerItem(
                    context: context,
                    icon: Icons.calendar_month_rounded,
                    title: 'Calendar',
                    isSelected: currentRoute == 'Calendar',
                    onTap: () {
                      Navigator.of(context).pop();
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const CalendarScreen()),
                      );
                    },
                  ),
                  _drawerItem(
                    context: context,
                    icon: Icons.folder_open_rounded,
                    title: 'Files',
                    isSelected: currentRoute == 'Files',
                    onTap: () {
                      Navigator.of(context).pop();
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const FilesFoldersScreen()),
                      );
                    },
                  ),
                  _drawerItem(
                    context: context,
                    icon: Icons.email_outlined,
                    title: 'Email',
                    isSelected: currentRoute == 'Email',
                    onTap: () {
                      Navigator.of(context).pop();
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const EmailAssistantScreen()),
                      );
                    },
                  ),
                  _drawerItem(
                    context: context,
                    icon: Icons.note_alt_outlined,
                    title: 'Notes',
                    isSelected: currentRoute == 'Notes',
                    onTap: () {
                      Navigator.of(context).pop();
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const NotesScreen()),
                      );
                    },
                  ),
                  _drawerItem(
                    context: context,
                    icon: Icons.bolt_rounded,
                    title: 'Automation',
                    isSelected: currentRoute == 'Automation',
                    onTap: () {
                      Navigator.of(context).pop();
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const AutomationWorkflowsScreen()),
                      );
                    },
                  ),
                  _drawerItem(
                    context: context,
                    icon: Icons.grid_view_rounded,
                    title: 'More',
                    isSelected: currentRoute == 'More',
                    onTap: () {
                      Navigator.of(context).pop();
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const QuickActionsScreen()),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
