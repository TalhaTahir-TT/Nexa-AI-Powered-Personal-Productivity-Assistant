import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/app_bottom_nav.dart';
import 'new_workflow_screen.dart';
import '../utils/activity_logger.dart';

class _WorkflowItem {
  final String id;
  final IconData icon;
  final Color color;
  final String title;
  String subtitle;
  bool isActive;
  List<String> actions;

  _WorkflowItem({
    required this.id,
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    this.isActive = true,
    required this.actions,
  });
}

class AutomationWorkflowsScreen extends StatefulWidget {
  const AutomationWorkflowsScreen({super.key});

  @override
  State<AutomationWorkflowsScreen> createState() =>
      _AutomationWorkflowsScreenState();
}

class _AutomationWorkflowsScreenState
    extends State<AutomationWorkflowsScreen> {
  final List<_WorkflowItem> _workflows = []; // Dummy data removed!

  void _addNewWorkflow() async {
    final result = await Navigator.of(context).push<WorkflowData>(
      MaterialPageRoute(builder: (_) => const NewWorkflowScreen()),
    );

    if (result != null) {
      setState(() {
        _workflows.insert(
          0,
          _WorkflowItem(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            icon: result.icon,
            color: result.color,
            title: result.title,
            subtitle: result.subtitle,
            isActive: result.isActive,
            actions: result.actions,
          ),
        );
      });

      ActivityLogger.log(
        title: 'Created workflow "${result.title}"',
        icon: result.icon,
        color: result.color,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 3),
          content: Text('Workflow "${result.title}" created successfully!'),
        ),
      );
    }
  }

  void _deleteWorkflow(_WorkflowItem workflow) {
    setState(() {
      _workflows.remove(workflow);
    });
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        duration: Duration(seconds: 3),
        content: Text('Workflow deleted'),
      ),
    );
  }

  void _runWorkflow(_WorkflowItem workflow) {
    ActivityLogger.log(
      title: 'Executed workflow "${workflow.title}"',
      icon: workflow.icon,
      color: workflow.color,
    );

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: workflow.color.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(workflow.icon, color: workflow.color, size: 32),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Running "${workflow.title}"',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Executing ${workflow.actions.length} automated actions...',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 20),
                    const CircularProgressIndicator(color: AppColors.primaryBlue),
                    const SizedBox(height: 20),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.divider),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        Navigator.of(dialogContext).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            duration: const Duration(seconds: 3),
                            content: Text('Workflow "${workflow.title}" completed!'),
                          ),
                        );
                      },
                      child: const Text('Close', style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const SubScreenTopBar(title: 'Custom Workflows'),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primaryBlue,
        onPressed: _addNewWorkflow,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('New Workflow', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: WallpaperBackground(
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              Expanded(
                child: _workflows.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.bolt_rounded, size: 48, color: AppColors.textSecondary),
                            SizedBox(height: 12),
                            Text(
                              'No custom workflows created yet',
                              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Tap "New Workflow" below to automate your routine.',
                              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 80),
                        itemCount: _workflows.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, i) {
                          final c = _workflows[i];
                          return Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.card,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.divider),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 42,
                                  height: 42,
                                  decoration: BoxDecoration(
                                    color: c.color.withValues(alpha: 0.18),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(c.icon, color: c.color, size: 20),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(c.title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Colors.white)),
                                      const SizedBox(height: 2),
                                      Text(c.subtitle, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                                    ],
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () => _runWorkflow(c),
                                  child: const Padding(
                                    padding: EdgeInsets.all(4),
                                    child: Icon(Icons.play_circle_outline_rounded, color: AppColors.primaryBlue, size: 24),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                GestureDetector(
                                  onTap: () => _deleteWorkflow(c),
                                  child: const Padding(
                                    padding: EdgeInsets.all(4),
                                    child: Icon(Icons.delete_outline_rounded, color: Color(0xFFEF4444), size: 18),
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
  }
}
