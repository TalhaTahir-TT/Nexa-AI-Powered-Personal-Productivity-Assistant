import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/app_bottom_nav.dart';


class _TaskItem {
  final String id;
  String title;
  String due;
  String category; // 'Today', 'Upcoming'
  String priority; // 'High', 'Medium', 'Low'
  Color priorityColor;
  bool done;

  _TaskItem({
    required this.id,
    required this.title,
    required this.due,
    required this.category,
    required this.priority,
    required this.priorityColor,
    this.done = false,
  });
}

class TaskManagerScreen extends StatefulWidget {
  final int initialTab;

  const TaskManagerScreen({
    super.key,
    this.initialTab = 0,
  });

  @override
  State<TaskManagerScreen> createState() => _TaskManagerScreenState();
}

class _TaskManagerScreenState extends State<TaskManagerScreen> {
  late int _tab;
  final _tabs = const ['Today', 'Upcoming', 'Completed'];

  final List<_TaskItem> _allTasks = [
    _TaskItem(
      id: '1',
      title: 'Complete Flutter project UI',
      due: 'Today, 09:00 AM',
      category: 'Today',
      priority: 'High',
      priorityColor: const Color(0xFFEF4444),
      done: true,
    ),
    _TaskItem(
      id: '2',
      title: 'Reply to client email',
      due: 'Today, 11:00 AM',
      category: 'Today',
      priority: 'Medium',
      priorityColor: const Color(0xFFF59E0B),
      done: false,
    ),
    _TaskItem(
      id: '3',
      title: 'Study Dart & APIs',
      due: 'Today, 02:00 PM',
      category: 'Today',
      priority: 'Low',
      priorityColor: const Color(0xFF22C55E),
      done: false,
    ),
    _TaskItem(
      id: '4',
      title: 'Review PR & code architecture',
      due: 'Today, 05:00 PM',
      category: 'Today',
      priority: 'High',
      priorityColor: const Color(0xFFEF4444),
      done: false,
    ),
    _TaskItem(
      id: '5',
      title: 'Plan next week roadmap',
      due: 'Tomorrow, 10:00 AM',
      category: 'Upcoming',
      priority: 'High',
      priorityColor: const Color(0xFFEF4444),
      done: false,
    ),
    _TaskItem(
      id: '6',
      title: 'Database optimization & backup',
      due: 'In 2 Days, 03:00 PM',
      category: 'Upcoming',
      priority: 'Medium',
      priorityColor: const Color(0xFFF59E0B),
      done: false,
    ),
    _TaskItem(
      id: '7',
      title: 'Team sync & sprint meeting',
      due: 'Next Monday, 11:00 AM',
      category: 'Upcoming',
      priority: 'Medium',
      priorityColor: const Color(0xFFF59E0B),
      done: false,
    ),
    _TaskItem(
      id: '8',
      title: 'Prepare monthly analytics report',
      due: 'Next Week',
      category: 'Upcoming',
      priority: 'Low',
      priorityColor: const Color(0xFF22C55E),
      done: false,
    ),
    _TaskItem(
      id: '9',
      title: 'Setup project architecture',
      due: 'Yesterday',
      category: 'Today',
      priority: 'High',
      priorityColor: const Color(0xFFEF4444),
      done: true,
    ),
    _TaskItem(
      id: '10',
      title: 'Configure theme & wallpapers',
      due: '2 Days Ago',
      category: 'Today',
      priority: 'Medium',
      priorityColor: const Color(0xFFF59E0B),
      done: true,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _tab = widget.initialTab.clamp(0, 2);
  }

  List<_TaskItem> get _filteredTasks {
    if (_tab == 0) {
      // Today Tasks
      return _allTasks
          .where((t) => t.category == 'Today' && !t.done)
          .toList();
    } else if (_tab == 1) {
      // Upcoming Tasks
      return _allTasks
          .where((t) => t.category == 'Upcoming' && !t.done)
          .toList();
    } else {
      // Completed Tasks
      return _allTasks.where((t) => t.done).toList();
    }
  }

  void _addNewTaskDialog() {
    final titleCtrl = TextEditingController();
    final dueCtrl = TextEditingController(text: _tab == 1 ? 'Tomorrow' : 'Today');
    String selectedPriority = 'Medium';
    Color selectedPriorityColor = const Color(0xFFF59E0B);
    String selectedCategory = _tab == 1 ? 'Upcoming' : 'Today';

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
                        color: AppColors.divider,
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
                          color: AppColors.primaryBlue.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.add_task_rounded,
                          color: AppColors.primaryBlue,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'Create New Task',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // Title Input
                  const Text(
                    'Task Title',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: titleCtrl,
                    style: const TextStyle(color: Colors.white, fontSize: 13.5),
                    decoration: const InputDecoration(
                      hintText: 'Enter task title or action...',
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Category Selector (Today vs Upcoming)
                  const Text(
                    'Schedule Category',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            setModalState(() {
                              selectedCategory = 'Today';
                              dueCtrl.text = 'Today';
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: selectedCategory == 'Today'
                                  ? AppColors.primaryBlue
                                  : AppColors.card,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: selectedCategory == 'Today'
                                    ? AppColors.primaryBlue
                                    : AppColors.divider,
                              ),
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.today_rounded, size: 16, color: Colors.white),
                                SizedBox(width: 6),
                                Text(
                                  'Today',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            setModalState(() {
                              selectedCategory = 'Upcoming';
                              dueCtrl.text = 'Tomorrow, 10:00 AM';
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: selectedCategory == 'Upcoming'
                                  ? AppColors.accentPurple
                                  : AppColors.card,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: selectedCategory == 'Upcoming'
                                    ? AppColors.accentPurple
                                    : AppColors.divider,
                              ),
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.event_rounded, size: 16, color: Colors.white),
                                SizedBox(width: 6),
                                Text(
                                  'Upcoming',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Due Info Input
                  const Text(
                    'Due Time / Date Description',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: dueCtrl,
                    style: const TextStyle(color: Colors.black, fontSize: 13.5),
                    decoration: const InputDecoration(
                      hintText: 'e.g. Today 04:00 PM, Tomorrow, Next Monday',
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Priority Selector
                  Text(
                    'Priority Level',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      _priorityChip(
                        label: 'High',
                        color: const Color(0xFFEF4444),
                        selected: selectedPriority == 'High',
                        onTap: () {
                          setModalState(() {
                            selectedPriority = 'High';
                            selectedPriorityColor = const Color(0xFFEF4444);
                          });
                        },
                      ),
                      const SizedBox(width: 8),
                      _priorityChip(
                        label: 'Medium',
                        color: const Color(0xFFF59E0B),
                        selected: selectedPriority == 'Medium',
                        onTap: () {
                          setModalState(() {
                            selectedPriority = 'Medium';
                            selectedPriorityColor = const Color(0xFFF59E0B);
                          });
                        },
                      ),
                      const SizedBox(width: 8),
                      _priorityChip(
                        label: 'Low',
                        color: const Color(0xFF22C55E),
                        selected: selectedPriority == 'Low',
                        onTap: () {
                          setModalState(() {
                            selectedPriority = 'Low';
                            selectedPriorityColor = const Color(0xFF22C55E);
                          });
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Submit Button
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: ElevatedButton(
                      onPressed: () {
                        final text = titleCtrl.text.trim();
                        if (text.isEmpty) return;

                        setState(() {
                          _allTasks.insert(
                            0,
                            _TaskItem(
                              id: DateTime.now().millisecondsSinceEpoch.toString(),
                              title: text,
                              due: dueCtrl.text.trim().isEmpty
                                  ? selectedCategory
                                  : dueCtrl.text.trim(),
                              category: selectedCategory,
                              priority: selectedPriority,
                              priorityColor: selectedPriorityColor,
                              done: false,
                            ),
                          );
                        });

                        Navigator.of(sheetContext).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: Colors.white,
                            content: Text('Task "$text" added to $selectedCategory!', style: const TextStyle(color: Colors.black)),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryBlue,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Add Task',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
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

  Widget _priorityChip({
    required String label,
    required Color color,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? color.withValues(alpha: 0.25) : Colors.grey.shade100,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? color : Colors.grey.shade300,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: selected ? color : Colors.grey.shade700,
            ),
          ),
        ),
      ),
    );
  }

  void _deleteTask(_TaskItem task) {
    final removedIndex = _allTasks.indexOf(task);
    setState(() {
      _allTasks.remove(task);
    });

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.card,
        duration: const Duration(seconds: 3),
        content: Text(
          'Deleted "${task.title}"',
          style: const TextStyle(color: Colors.white),
        ),
        action: SnackBarAction(
          label: 'UNDO',
          textColor: AppColors.primaryBlue,
          onPressed: () {
            setState(() {
              if (removedIndex >= 0 && removedIndex <= _allTasks.length) {
                _allTasks.insert(removedIndex, task);
              } else {
                _allTasks.add(task);
              }
            });
          },
        ),
      ),
    );
  }

  void _confirmDeleteDialog(_TaskItem task) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: AppColors.divider),
          ),
          title: const Row(
            children: [
              Icon(Icons.delete_outline_rounded, color: Color(0xFFEF4444), size: 22),
              SizedBox(width: 8),
              Text(
                'Delete Task?',
                style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          content: Text(
            'Are you sure you want to delete "${task.title}"? This action can be undone.',
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                _deleteTask(task);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEF4444),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('Delete', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final tasksToDisplay = _filteredTasks;

    // Counts for badge indicators
    final todayCount = _allTasks.where((t) => t.category == 'Today' && !t.done).length;
    final upcomingCount = _allTasks.where((t) => t.category == 'Upcoming' && !t.done).length;
    final completedCount = _allTasks.where((t) => t.done).length;
    final counts = [todayCount, upcomingCount, completedCount];

    return Scaffold(
      appBar: const SubScreenTopBar(title: 'Tasks & Schedule'),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primaryBlue,
        elevation: 6,
        onPressed: _addNewTaskDialog,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text(
          'Add Task',
          style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white),
        ),
      ),
      body: WallpaperBackground(
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              // Navigation Tabs (Today, Upcoming, Completed)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLight.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.divider),
                  ),
                  child: Row(
                    children: List.generate(_tabs.length, (i) {
                      final selected = i == _tab;
                      final count = counts[i];
                      return Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _tab = i),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: selected ? AppColors.primaryBlue : Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  _tabs[i],
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                                    color: selected ? Colors.white : AppColors.textSecondary,
                                  ),
                                ),
                                if (count > 0) ...[
                                  const SizedBox(width: 5),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? Colors.white.withValues(alpha: 0.25)
                                          : AppColors.card,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      '$count',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: selected ? Colors.white : AppColors.primaryBlue,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ),
              const SizedBox(height: 8),

              // Filter Header Title
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Text(
                      _tab == 0
                          ? 'Today\'s Pending Tasks'
                          : _tab == 1
                              ? 'Upcoming Planned Tasks'
                              : 'Completed Tasks',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${tasksToDisplay.length} item${tasksToDisplay.length == 1 ? '' : 's'}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // Task List View
              Expanded(
                child: tasksToDisplay.isEmpty
                    ? _buildEmptyState()
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 80),
                        itemCount: tasksToDisplay.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, i) {
                          final t = tasksToDisplay[i];
                          return Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.card,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: t.done
                                    ? AppColors.success.withValues(alpha: 0.3)
                                    : AppColors.divider,
                              ),
                            ),
                            child: Row(
                              children: [
                                // Checkbox Toggle
                                GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      t.done = !t.done;
                                    });
                                    ScaffoldMessenger.of(context).clearSnackBars();
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        duration: const Duration(seconds: 2),
                                        backgroundColor: Colors.white,
                                        content: Text(
                                          t.done
                                              ? 'Marked "${t.title}" as Completed!'
                                              : 'Moved "${t.title}" back to Pending',
                                          style: const TextStyle(color: Colors.black),
                                        ),
                                      ),
                                    );
                                  },
                                  child: Container(
                                    width: 26,
                                    height: 26,
                                    decoration: BoxDecoration(
                                      color: t.done
                                          ? AppColors.success.withValues(alpha: 0.2)
                                          : Colors.transparent,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: t.done
                                            ? AppColors.success
                                            : AppColors.textSecondary,
                                        width: 2,
                                      ),
                                    ),
                                    child: t.done
                                        ? const Icon(
                                            Icons.check_rounded,
                                            size: 16,
                                            color: AppColors.success,
                                          )
                                        : null,
                                  ),
                                ),
                                const SizedBox(width: 12),

                                // Task Title & Meta Info
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        t.title,
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 13.5,
                                          decoration:
                                              t.done ? TextDecoration.lineThrough : null,
                                          color: t.done
                                              ? AppColors.textSecondary
                                              : Colors.white,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.schedule_rounded,
                                            size: 13,
                                            color: AppColors.textSecondary,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            t.due,
                                            style: const TextStyle(
                                              fontSize: 11,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: t.priorityColor.withValues(alpha: 0.18),
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              t.priority,
                                              style: TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w600,
                                                color: t.priorityColor,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),

                                // Delete Button
                                GestureDetector(
                                  onTap: () => _confirmDeleteDialog(t),
                                  child: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFEF4444).withValues(alpha: 0.12),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.delete_outline_rounded,
                                      size: 18,
                                      color: Color(0xFFEF4444),
                                    ),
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
      bottomNavigationBar: const AppBottomNav(currentIndex: 2),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.card,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.divider),
              ),
              child: Icon(
                _tab == 0
                    ? Icons.task_alt_rounded
                    : _tab == 1
                        ? Icons.event_available_rounded
                        : Icons.fact_check_rounded,
                size: 40,
                color: _tab == 0
                    ? AppColors.primaryBlue
                    : _tab == 1
                        ? AppColors.accentPurple
                        : AppColors.success,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _tab == 0
                  ? 'All Today\'s Tasks Done!'
                  : _tab == 1
                      ? 'No Upcoming Tasks Scheduled'
                      : 'No Completed Tasks Yet',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _tab == 0
                  ? 'You have finished all tasks for today or haven\'t added any yet.'
                  : _tab == 1
                      ? 'Plan ahead by tapping "Add Task" to schedule upcoming work.'
                      : 'Complete tasks from Today or Upcoming to view them here.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _addNewTaskDialog,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              ),
              icon: const Icon(Icons.add_rounded, size: 18, color: Colors.white),
              label: const Text(
                'Add New Task',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
