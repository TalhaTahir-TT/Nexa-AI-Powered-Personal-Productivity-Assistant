import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/app_bottom_nav.dart';


class _TaskDetailItem {
  final String title;
  final String category;
  final String timeText;
  final bool isCompleted;

  const _TaskDetailItem({
    required this.title,
    required this.category,
    required this.timeText,
    required this.isCompleted,
  });
}

class ProductivityAnalyticsScreen extends StatefulWidget {
  const ProductivityAnalyticsScreen({super.key});

  @override
  State<ProductivityAnalyticsScreen> createState() =>
      _ProductivityAnalyticsScreenState();
}

class _ProductivityAnalyticsScreenState
    extends State<ProductivityAnalyticsScreen> {
  int _range = 0; // 0 = This Week, 1 = This Month, 2 = All Time
  int? _selectedBarIndex;

  final _ranges = const ['This Week', 'This Month', 'All Time'];

  // Sample tasks details per range
  List<_TaskDetailItem> get _taskDetailsList {
    if (_range == 0) {
      // This Week
      return const [
        _TaskDetailItem(
          title: 'Complete Nexa App UI Architecture',
          category: 'Development',
          timeText: 'Today, 10:30 AM',
          isCompleted: true,
        ),
        _TaskDetailItem(
          title: 'Update App Display Launcher Icon',
          category: 'Branding',
          timeText: 'Today, 11:45 AM',
          isCompleted: true,
        ),
        _TaskDetailItem(
          title: 'Add Interactive Notes Functionality',
          category: 'Feature',
          timeText: 'Yesterday, 4:20 PM',
          isCompleted: true,
        ),
        _TaskDetailItem(
          title: 'Implement Dynamic Productivity Analytics',
          category: 'Analytics',
          timeText: 'Yesterday, 6:15 PM',
          isCompleted: true,
        ),
        _TaskDetailItem(
          title: 'Refactor Theme Palette to AppColors',
          category: 'Design',
          timeText: 'Sep 22, 2:00 PM',
          isCompleted: true,
        ),
        _TaskDetailItem(
          title: 'Client Demo & Feedback Review',
          category: 'Meeting',
          timeText: 'Sep 22, 11:00 AM',
          isCompleted: true,
        ),
        _TaskDetailItem(
          title: 'Integrate SharedPreferences Storage Cache',
          category: 'Storage',
          timeText: 'Sep 21, 5:30 PM',
          isCompleted: true,
        ),
        _TaskDetailItem(
          title: 'Configure Custom AI Voice Triggers',
          category: 'AI Assistant',
          timeText: 'Due Tomorrow',
          isCompleted: false,
        ),
        _TaskDetailItem(
          title: 'Setup Push Notification Triggers',
          category: 'Notifications',
          timeText: 'Due Friday',
          isCompleted: false,
        ),
      ];
    } else if (_range == 1) {
      // This Month
      return const [
        _TaskDetailItem(
          title: 'Sprint Q4 Deliverables & Milestone Sync',
          category: 'Planning',
          timeText: 'Sep 23, 10:00 AM',
          isCompleted: true,
        ),
        _TaskDetailItem(
          title: 'User Profile Setup & Voice Customization',
          category: 'Feature',
          timeText: 'Sep 20, 3:30 PM',
          isCompleted: true,
        ),
        _TaskDetailItem(
          title: 'Custom Command Shortcuts Module',
          category: 'Development',
          timeText: 'Sep 18, 1:15 PM',
          isCompleted: true,
        ),
        _TaskDetailItem(
          title: 'Document Summarizer Engine Integration',
          category: 'AI Assistant',
          timeText: 'Sep 15, 11:20 AM',
          isCompleted: true,
        ),
        _TaskDetailItem(
          title: 'Calendar Sync & Agenda Manager',
          category: 'Calendar',
          timeText: 'Sep 12, 4:45 PM',
          isCompleted: true,
        ),
        _TaskDetailItem(
          title: 'Dark Mode Contrast Audit',
          category: 'Design',
          timeText: 'Sep 10, 2:00 PM',
          isCompleted: true,
        ),
        _TaskDetailItem(
          title: 'Automated Daily Focus Sessions',
          category: 'Productivity',
          timeText: 'Due Sep 28',
          isCompleted: false,
        ),
      ];
    } else {
      // All Time
      return const [
        _TaskDetailItem(
          title: 'Initial Nexa App MVP Release',
          category: 'Release',
          timeText: 'Aug 15, 2026',
          isCompleted: true,
        ),
        _TaskDetailItem(
          title: 'Google Fonts & Material 3 Theming',
          category: 'Design',
          timeText: 'Jul 28, 2026',
          isCompleted: true,
        ),
        _TaskDetailItem(
          title: 'Authentication & Sign Up Flow',
          category: 'Security',
          timeText: 'Jun 14, 2026',
          isCompleted: true,
        ),
        _TaskDetailItem(
          title: 'AI Chat Engine & Conversational Prompts',
          category: 'AI Engine',
          timeText: 'May 08, 2026',
          isCompleted: true,
        ),
        _TaskDetailItem(
          title: 'Email Assistant & Smart Composer',
          category: 'Feature',
          timeText: 'Apr 22, 2026',
          isCompleted: true,
        ),
        _TaskDetailItem(
          title: 'Cross-Platform Android & iOS Builds',
          category: 'DevOps',
          timeText: 'Mar 10, 2026',
          isCompleted: true,
        ),
      ];
    }
  }

  // Dynamic Date range calculation helpers
  String _getRangeSubtitle() {
    final now = DateTime.now();
    const shortMonths = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    const fullMonths = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];

    if (_range == 0) {
      final monday = now.subtract(Duration(days: now.weekday - 1));
      final sunday = monday.add(const Duration(days: 6));
      return '${shortMonths[monday.month - 1]} ${monday.day} – ${shortMonths[sunday.month - 1]} ${sunday.day}, ${sunday.year}';
    } else if (_range == 1) {
      return '${fullMonths[now.month - 1]} ${now.year}';
    } else {
      return 'Jan 2026 – ${shortMonths[now.month - 1]} ${now.year} (${now.month} Months)';
    }
  }

  double get _completionRate {
    switch (_range) {
      case 0:
        return 0.78;
      case 1:
        return 0.83;
      case 2:
      default:
        return 0.88;
    }
  }

  String get _taskCompletionText {
    switch (_range) {
      case 0:
        return '28 / 36';
      case 1:
        return '112 / 135';
      case 2:
      default:
        return '842 / 960';
    }
  }

  String get _focusTime {
    switch (_range) {
      case 0:
        return '18h 24m';
      case 1:
        return '76h 40m';
      case 2:
      default:
        return '580h 15m';
    }
  }

  String get _aiActions {
    switch (_range) {
      case 0:
        return '142';
      case 1:
        return '584';
      case 2:
      default:
        return '4,210';
    }
  }

  String get _emailsHandled {
    switch (_range) {
      case 0:
        return '48';
      case 1:
        return '196';
      case 2:
      default:
        return '1,580';
    }
  }

  List<String> get _chartLabels {
    switch (_range) {
      case 0:
        return ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      case 1:
        return ['Week 1', 'Week 2', 'Week 3', 'Week 4'];
      case 2:
      default:
        return ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep'];
    }
  }

  List<double> get _chartValues {
    switch (_range) {
      case 0:
        return [0.55, 0.75, 0.45, 0.90, 0.65, 0.35, 0.50];
      case 1:
        return [0.70, 0.85, 0.65, 0.92];
      case 2:
      default:
        return [0.40, 0.52, 0.65, 0.72, 0.80, 0.85, 0.78, 0.90, 0.95];
    }
  }

  List<String> get _chartTooltips {
    switch (_range) {
      case 0:
        return ['3.2 hrs', '4.5 hrs', '2.8 hrs', '5.4 hrs', '3.9 hrs', '2.1 hrs', '3.0 hrs'];
      case 1:
        return ['18.2 hrs', '22.4 hrs', '16.8 hrs', '24.1 hrs'];
      case 2:
      default:
        return ['45 hrs', '52 hrs', '60 hrs', '68 hrs', '75 hrs', '82 hrs', '74 hrs', '88 hrs', '92 hrs'];
    }
  }

  void _showTaskDetailsModal() {
    final tasks = _taskDetailsList;
    final rangeTitle = _ranges[_range];
    final dateRangeText = _getRangeSubtitle();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.82,
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.divider,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.primaryBlue.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.task_alt_rounded,
                          color: AppColors.primaryBlue,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Task Completion Details ($rangeTitle)',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '$dateRangeText  •  $_taskCompletionText Completed',
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(sheetContext).pop(),
                        icon: const Icon(Icons.close_rounded,
                            color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Recent Tasks Breakdown',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryBlue,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: ListView.separated(
                      itemCount: tasks.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, i) {
                        final t = tasks[i];
                        return Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.card,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                t.isCompleted
                                    ? Icons.check_circle_rounded
                                    : Icons.radio_button_unchecked_rounded,
                                color: t.isCompleted
                                    ? AppColors.success
                                    : AppColors.textSecondary,
                                size: 22,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      t.title,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13,
                                        color: t.isCompleted
                                            ? Colors.white
                                            : AppColors.textSecondary,
                                        decoration: t.isCompleted
                                            ? TextDecoration.none
                                            : TextDecoration.none,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: AppColors.primaryBlue
                                                .withValues(alpha: 0.15),
                                            borderRadius:
                                                BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            t.category,
                                            style: const TextStyle(
                                              fontSize: 10,
                                              color: AppColors.primaryBlue,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          t.timeText,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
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
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final labels = _chartLabels;
    final values = _chartValues;
    final tooltips = _chartTooltips;

    return Scaffold(
      appBar: const SubScreenTopBar(title: 'Productivity'),
      body: WallpaperBackground(
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Range Tabs (This Week / This Month / All Time)
                Row(
                  children: List.generate(_ranges.length, (i) {
                    final selected = i == _range;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _range = i;
                            _selectedBarIndex = null;
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 9),
                          decoration: BoxDecoration(
                            color: selected
                                ? AppColors.primaryBlue
                                : AppColors.card,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: selected
                                ? [
                                    BoxShadow(
                                      color: AppColors.primaryBlue
                                          .withValues(alpha: 0.35),
                                      blurRadius: 10,
                                      offset: const Offset(0, 3),
                                    )
                                  ]
                                : null,
                          ),
                          child: Text(
                            _ranges[i],
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight:
                                  selected ? FontWeight.w600 : FontWeight.w500,
                              color: selected
                                  ? Colors.white
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 12),

                // Live Date / Time Subtitle Badge
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.primaryBlue.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.calendar_today_rounded,
                          size: 14, color: AppColors.primaryBlue),
                      const SizedBox(width: 8),
                      Text(
                        _getRangeSubtitle(),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Tasks Completed Card (Tappable with Details Modal)
                GestureDetector(
                  onTap: _showTaskDetailsModal,
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: AppColors.primaryBlue.withValues(alpha: 0.3),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 84,
                            height: 84,
                            child: TweenAnimationBuilder<double>(
                              tween:
                                  Tween<double>(begin: 0, end: _completionRate),
                              duration: const Duration(milliseconds: 600),
                              curve: Curves.easeOutCubic,
                              builder: (context, value, _) {
                                return Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    SizedBox(
                                      width: 84,
                                      height: 84,
                                      child: CircularProgressIndicator(
                                        value: value,
                                        strokeWidth: 8,
                                        backgroundColor: AppColors.surfaceLight,
                                        valueColor: const AlwaysStoppedAnimation(
                                            AppColors.primaryBlue),
                                      ),
                                    ),
                                    Text(
                                      '${(value * 100).toInt()}%',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 16,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 18),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Row(
                                  children: [
                                    Text(
                                      'Tasks Completed',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    SizedBox(width: 6),
                                    Icon(
                                      Icons.info_outline_rounded,
                                      size: 14,
                                      color: AppColors.primaryBlue,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _taskCompletionText,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                const Row(
                                  children: [
                                    Text(
                                      'Tap to view task breakdown',
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        color: AppColors.primaryBlue,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    SizedBox(width: 2),
                                    Icon(
                                      Icons.chevron_right_rounded,
                                      size: 14,
                                      color: AppColors.primaryBlue,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Metrics Grid
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        label: 'Focus Time',
                        value: _focusTime,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatCard(
                        label: 'AI Actions',
                        value: _aiActions,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _StatCard(
                  label: 'Emails Handled',
                  value: _emailsHandled,
                  fullWidth: true,
                ),
                const SizedBox(height: 20),

                // Interactive Activity Chart
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Activity Overview',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          if (_selectedBarIndex != null &&
                              _selectedBarIndex! < tooltips.length)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.primaryBlue
                                    .withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                    color: AppColors.primaryBlue, width: 1),
                              ),
                              child: Text(
                                '${labels[_selectedBarIndex!]}: ${tooltips[_selectedBarIndex!]}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primaryBlue,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 130,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: List.generate(labels.length, (i) {
                            final isBarSelected = _selectedBarIndex == i;
                            return Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _selectedBarIndex =
                                        isBarSelected ? null : i;
                                  });
                                },
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 4),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      AnimatedContainer(
                                        duration:
                                            const Duration(milliseconds: 250),
                                        height: 85 * values[i],
                                        decoration: BoxDecoration(
                                          gradient: isBarSelected
                                              ? const LinearGradient(
                                                  colors: [
                                                    AppColors.cyan,
                                                    AppColors.primaryBlue,
                                                  ],
                                                  begin: Alignment.topCenter,
                                                  end: Alignment.bottomCenter,
                                                )
                                              : AppColors.logoGradient,
                                          borderRadius:
                                              BorderRadius.circular(6),
                                          boxShadow: isBarSelected
                                              ? [
                                                  BoxShadow(
                                                    color: AppColors.cyan
                                                        .withValues(alpha: 0.5),
                                                    blurRadius: 8,
                                                    spreadRadius: 1,
                                                  )
                                                ]
                                              : null,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        labels[i],
                                        style: TextStyle(
                                          fontSize: labels.length > 7 ? 8 : 10,
                                          fontWeight: isBarSelected
                                              ? FontWeight.w700
                                              : FontWeight.w500,
                                          color: isBarSelected
                                              ? Colors.white
                                              : AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 3),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final bool fullWidth;
  const _StatCard({
    required this.label,
    required this.value,
    this.fullWidth = false,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: fullWidth ? double.infinity : null,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
