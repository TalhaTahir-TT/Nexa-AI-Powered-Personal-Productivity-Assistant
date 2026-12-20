import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/app_bottom_nav.dart';
import 'notes_screen.dart';
import 'system_control_screen.dart';
import 'automation_workflows_screen.dart';
import 'productivity_analytics_screen.dart';
import 'files_folders_screen.dart';
import 'document_summarizer_screen.dart';
import 'create_folder_screen.dart';
import 'custom_commands_screen.dart';
import 'daily_plan_screen.dart';
import 'focus_session_screen.dart';
import 'calendar_screen.dart';
import 'task_manager_screen.dart';
import 'email_assistant_screen.dart';
import 'dashboard_screen.dart';
import 'permissions_screen.dart';
import '../utils/screenshot_helper.dart';

enum ActionCategory { system, files, productivity }

class _QuickActionItem {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final ActionCategory category;
  final Widget targetScreen;

  const _QuickActionItem({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.targetScreen,
  });
}

class QuickActionsScreen extends StatefulWidget {
  const QuickActionsScreen({super.key});

  @override
  State<QuickActionsScreen> createState() => _QuickActionsScreenState();
}

class _QuickActionsScreenState extends State<QuickActionsScreen> {
  int _filter = 0; // 0 = All, 1 = System, 2 = Files, 3 = Productivity
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  final _filters = const ['All', 'System', 'Files', 'Productivity'];

  static final List<_QuickActionItem> _allActions = [
    // System Category
    const _QuickActionItem(
      icon: Icons.dns_outlined,
      color: Color(0xFF3B82F6),
      title: 'System Control Center',
      subtitle: 'Open apps, power, volume & brightness',
      category: ActionCategory.system,
      targetScreen: SystemControlScreen(),
    ),
    const _QuickActionItem(
      icon: Icons.security_rounded,
      color: Color(0xFF6366F1),
      title: 'Permissions & Security',
      subtitle: 'Manage mic, storage & app lock',
      category: ActionCategory.system,
      targetScreen: PermissionsScreen(),
    ),
    const _QuickActionItem(
      icon: Icons.camera_enhance_rounded,
      color: Color(0xFF8B5CF6),
      title: 'Take App Screenshot',
      subtitle: 'Capture current screen & save preview',
      category: ActionCategory.system,
      targetScreen: DashboardScreen(),
    ),

    // Files Category
    const _QuickActionItem(
      icon: Icons.folder_open_rounded,
      color: Color(0xFF06B6D4),
      title: 'Files & Folders',
      subtitle: 'Manage local documents & media',
      category: ActionCategory.files,
      targetScreen: FilesFoldersScreen(),
    ),
    const _QuickActionItem(
      icon: Icons.summarize_outlined,
      color: Color(0xFF10B981),
      title: 'Document Summarizer',
      subtitle: 'Extract AI key insights from PDFs & docs',
      category: ActionCategory.files,
      targetScreen: DocumentSummarizerScreen(),
    ),
    const _QuickActionItem(
      icon: Icons.create_new_folder_outlined,
      color: Color(0xFFF59E0B),
      title: 'Create Folder',
      subtitle: 'Organize files into custom folders',
      category: ActionCategory.files,
      targetScreen: CreateFolderScreen(),
    ),
    const _QuickActionItem(
      icon: Icons.note_alt_outlined,
      color: Color(0xFFEC4899),
      title: 'Notes & Saved Docs',
      subtitle: 'Quick notes, meeting summaries & ideas',
      category: ActionCategory.files,
      targetScreen: NotesScreen(),
    ),

    // Productivity Category
    const _QuickActionItem(
      icon: Icons.insights_rounded,
      color: Color(0xFF22D3EE),
      title: 'Productivity Analytics',
      subtitle: 'Weekly stats, focus time & tasks',
      category: ActionCategory.productivity,
      targetScreen: ProductivityAnalyticsScreen(),
    ),
    const _QuickActionItem(
      icon: Icons.auto_awesome_motion_rounded,
      color: Color(0xFF8B5CF6),
      title: 'Automation / Workflows',
      subtitle: 'Custom daily routines & triggers',
      category: ActionCategory.productivity,
      targetScreen: AutomationWorkflowsScreen(),
    ),
    const _QuickActionItem(
      icon: Icons.graphic_eq_rounded,
      color: Color(0xFFF59E0B),
      title: 'Custom Voice Commands',
      subtitle: 'Configure quick voice shortcuts',
      category: ActionCategory.productivity,
      targetScreen: CustomCommandsScreen(),
    ),
    const _QuickActionItem(
      icon: Icons.today_rounded,
      color: Color(0xFF3B82F6),
      title: 'Daily Plan & Agenda',
      subtitle: 'Schedule day, set priorities & time blocks',
      category: ActionCategory.productivity,
      targetScreen: DailyPlanScreen(),
    ),
    const _QuickActionItem(
      icon: Icons.timer_outlined,
      color: Color(0xFFEF4444),
      title: 'Focus Session',
      subtitle: 'Pomodoro timer with ambient sounds',
      category: ActionCategory.productivity,
      targetScreen: FocusSessionScreen(),
    ),
    const _QuickActionItem(
      icon: Icons.calendar_month_rounded,
      color: Color(0xFF8B5CF6),
      title: 'Calendar & Schedule',
      subtitle: 'Upcoming events & reminders',
      category: ActionCategory.productivity,
      targetScreen: CalendarScreen(),
    ),
    const _QuickActionItem(
      icon: Icons.task_alt_rounded,
      color: Color(0xFF10B981),
      title: 'Tasks Manager',
      subtitle: 'Manage to-do lists & deadlines',
      category: ActionCategory.productivity,
      targetScreen: TaskManagerScreen(),
    ),
    const _QuickActionItem(
      icon: Icons.mark_email_unread_outlined,
      color: Color(0xFF3B82F6),
      title: 'AI Email Assistant',
      subtitle: 'Compose, summarize & reply to emails',
      category: ActionCategory.productivity,
      targetScreen: EmailAssistantScreen(),
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }


  List<_QuickActionItem> _getFilteredActions() {
    return _allActions.where((item) {
      // Category filter
      if (_filter == 1 && item.category != ActionCategory.system) return false;
      if (_filter == 2 && item.category != ActionCategory.files) return false;
      if (_filter == 3 && item.category != ActionCategory.productivity) return false;

      // Search query filter
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        final matchTitle = item.title.toLowerCase().contains(query);
        final matchSubtitle = item.subtitle.toLowerCase().contains(query);
        return matchTitle || matchSubtitle;
      }

      return true;
    }).toList();
  }

  Widget _buildActionTile(_QuickActionItem action) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GestureDetector(
        onTap: () {
          if (action.title == 'Take App Screenshot') {
            ScreenshotHelper.captureAndShowPreview(context, GlobalKey());
          } else {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => action.targetScreen),
            );
          }
        },
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: action.color.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(action.icon, color: action.color, size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      action.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      action.subtitle,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredActions = _getFilteredActions();

    return Scaffold(
      appBar: const SubScreenTopBar(title: 'Quick Actions'),
      body: WallpaperBackground(
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              // Search Input Box
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: TextField(
                    controller: _searchController,
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                    onChanged: (val) => setState(() => _searchQuery = val.trim()),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Search actions...',
                      hintStyle: const TextStyle(color: AppColors.textSecondary),
                      prefixIcon: const Icon(Icons.search, size: 20, color: AppColors.textSecondary),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? GestureDetector(
                              onTap: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                              child: const Icon(Icons.close, size: 18, color: AppColors.textSecondary),
                            )
                          : null,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Filter Chips Row (All / System / Files / Productivity)
              SizedBox(
                height: 38,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  scrollDirection: Axis.horizontal,
                  itemCount: _filters.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, i) {
                    final selected = i == _filter;
                    return GestureDetector(
                      onTap: () => setState(() => _filter = i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: selected ? AppColors.primaryBlue : AppColors.card,
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: selected
                              ? [
                                  BoxShadow(
                                    color: AppColors.primaryBlue.withValues(alpha: 0.35),
                                    blurRadius: 10,
                                    offset: const Offset(0, 3),
                                  )
                                ]
                              : null,
                        ),
                        child: Text(
                          _filters[i],
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                            color: selected ? Colors.white : AppColors.textSecondary,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),

              // Action List Output
              Expanded(
                child: filteredActions.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.search_off_rounded,
                              size: 48,
                              color: AppColors.textSecondary.withValues(alpha: 0.5),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'No actions found for "${_filters[_filter]}"',
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13.5,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: filteredActions.length,
                        itemBuilder: (context, i) {
                          return _buildActionTile(filteredActions[i]);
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
