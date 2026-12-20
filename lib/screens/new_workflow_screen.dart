import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/app_bottom_nav.dart';

class WorkflowData {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final bool isActive;
  final List<String> actions;

  const WorkflowData({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    this.isActive = true,
    required this.actions,
  });
}

class NewWorkflowScreen extends StatefulWidget {
  const NewWorkflowScreen({super.key});

  @override
  State<NewWorkflowScreen> createState() => _NewWorkflowScreenState();
}

class _NewWorkflowScreenState extends State<NewWorkflowScreen> {
  final _nameController = TextEditingController(text: 'My Custom Workflow');
  String _selectedTrigger = 'Time of Day  ·  8:00 AM';
  IconData _selectedTriggerIcon = Icons.schedule_rounded;

  final List<String> _actionsList = [
    'Open Files & Photos',
    'Check Emails',
    'Show Today\'s Tasks',
  ];

  static const _availableTriggers = [
    (Icons.schedule_rounded, 'Time of Day  ·  8:00 AM'),
    (Icons.mic_rounded, 'Voice Command  ·  "Start Day"'),
    (Icons.power_settings_new_rounded, 'Device Startup  ·  On Boot'),
    (Icons.location_on_rounded, 'Geofence  ·  Arrive at Office'),
  ];

  static const _availableActions = [
    'Open Files & Photos',
    'Check Emails',
    'Show Today\'s Tasks',
    'Set Device Mute Mode',
    'Summarize Daily Agenda',
    'Launch Web Browser',
    'Play Morning Music',
  ];

  void _showTriggerPicker() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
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
                    color: AppColors.divider,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Select Workflow Trigger',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 14),
              ..._availableTriggers.map((t) {
                final isSelected = _selectedTrigger == t.$2;
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedTriggerIcon = t.$1;
                      _selectedTrigger = t.$2;
                    });
                    Navigator.of(sheetContext).pop();
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primaryBlue.withValues(alpha: 0.18)
                          : AppColors.card,
                      borderRadius: BorderRadius.circular(14),
                      border: isSelected
                          ? Border.all(color: AppColors.primaryBlue)
                          : null,
                    ),
                    child: Row(
                      children: [
                        Icon(t.$1, color: AppColors.primaryBlue, size: 20),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            t.$2,
                            style: const TextStyle(
                              fontSize: 13.5,
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        if (isSelected)
                          const Icon(
                            Icons.check_circle_rounded,
                            color: AppColors.primaryBlue,
                            size: 18,
                          ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  void _showAddActionPicker() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        final remaining = _availableActions
            .where((a) => !_actionsList.contains(a))
            .toList();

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
                    color: AppColors.divider,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Add Action to Workflow',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 14),
              if (remaining.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Center(
                    child: Text(
                      'All actions added already.',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                )
              else
                ...remaining.map((act) {
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _actionsList.add(act);
                      });
                      Navigator.of(sheetContext).pop();
                    },
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.add_circle_outline_rounded,
                            color: AppColors.primaryBlue,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              act,
                              style: const TextStyle(
                                fontSize: 13.5,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
            ],
          ),
        );
      },
    );
  }

  void _saveWorkflow() {
    final title = _nameController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a workflow name')),
      );
      return;
    }

    final newWorkflow = WorkflowData(
      icon: Icons.bolt_rounded,
      color: const Color(0xFF3B82F6),
      title: title,
      subtitle: '${_actionsList.length} actions · Active',
      isActive: true,
      actions: List.from(_actionsList),
    );

    Navigator.of(context).pop(newWorkflow);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const SubScreenTopBar(title: 'New Workflow'),
      body: WallpaperBackground(
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Workflow Name',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _nameController,
                  style: const TextStyle(color: Colors.white, fontSize: 15),
                  decoration: const InputDecoration(
                    hintText: 'e.g. Daily Review Routine',
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Trigger Condition',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: _showTriggerPicker,
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Icon(_selectedTriggerIcon,
                            color: AppColors.primaryBlue, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _selectedTrigger,
                            style: const TextStyle(
                              fontSize: 13.5,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.expand_more_rounded,
                          color: AppColors.textSecondary,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Actions Sequence',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    Text(
                      '${_actionsList.length} items',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.primaryBlue,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ..._actionsList.asMap().entries.map((entry) {
                  final idx = entry.key;
                  final actionName = entry.value;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.check_circle_rounded,
                          color: AppColors.success,
                          size: 18,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            actionName,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              _actionsList.removeAt(idx);
                            });
                          },
                          child: const Icon(
                            Icons.remove_circle_outline_rounded,
                            color: Color(0xFFEF4444),
                            size: 18,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 4),
                OutlinedButton.icon(
                  onPressed: _showAddActionPicker,
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Add Action'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primaryBlue,
                    side: const BorderSide(color: AppColors.divider),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                GradientButton(
                  label: 'Save Workflow',
                  onPressed: _saveWorkflow,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
