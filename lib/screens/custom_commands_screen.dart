import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/app_bottom_nav.dart';
import '../utils/activity_logger.dart';

class CustomCommandItem {
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;

  CustomCommandItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
  });
}

class CustomCommandStore {
  static final List<CustomCommandItem> commands = [];

  static void addCommand(CustomCommandItem cmd) {
    commands.add(cmd);
  }

  static void deleteCommand(String id) {
    commands.removeWhere((c) => c.id == id);
  }
}

class CustomCommandsScreen extends StatefulWidget {
  const CustomCommandsScreen({super.key});

  @override
  State<CustomCommandsScreen> createState() => _CustomCommandsScreenState();
}

class _CustomCommandsScreenState extends State<CustomCommandsScreen> {
  void _addCommandDialog() {
    final titleCtrl = TextEditingController();
    final subtitleCtrl = TextEditingController();
    IconData selectedIcon = Icons.mic_rounded;
    Color selectedColor = AppColors.primaryBlue;

    final icons = [
      Icons.mic_rounded,
      Icons.code_rounded,
      Icons.terminal_rounded,
      Icons.bolt_rounded,
      Icons.play_arrow_rounded,
      Icons.music_note_rounded,
      Icons.folder_open_rounded,
    ];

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
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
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
                        child: const Icon(Icons.mic_none_rounded, color: AppColors.primaryBlue, size: 20),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'Add Custom Voice Command',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text('Voice Command Phrase', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.divider),
                    ),
                    child: TextField(
                      controller: titleCtrl,
                      style: const TextStyle(color: Colors.white, fontSize: 13.5),
                      decoration: const InputDecoration(
                        hintText: 'e.g. "Hey Nexa, start coding"...',
                        hintStyle: TextStyle(color: AppColors.textSecondary),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text('Action Description', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.divider),
                    ),
                    child: TextField(
                      controller: subtitleCtrl,
                      style: const TextStyle(color: Colors.white, fontSize: 13.5),
                      decoration: const InputDecoration(
                        hintText: 'e.g. Open workspace & launch terminals',
                        hintStyle: TextStyle(color: AppColors.textSecondary),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text('Icon', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 42,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: icons.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (context, i) {
                        final icon = icons[i];
                        final selected = selectedIcon == icon;
                        return GestureDetector(
                          onTap: () => setModalState(() => selectedIcon = icon),
                          child: Container(
                            width: 42,
                            decoration: BoxDecoration(
                              color: selected ? AppColors.primaryBlue : AppColors.card,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: selected ? AppColors.primaryBlue : AppColors.divider),
                            ),
                            child: Icon(icon, color: selected ? Colors.white : AppColors.textSecondary, size: 20),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: ElevatedButton(
                      onPressed: () {
                        final title = titleCtrl.text.trim();
                        if (title.isEmpty) return;

                        final newCmd = CustomCommandItem(
                          id: DateTime.now().millisecondsSinceEpoch.toString(),
                          title: title,
                          subtitle: subtitleCtrl.text.trim().isEmpty ? 'Custom voice command' : subtitleCtrl.text.trim(),
                          icon: selectedIcon,
                          color: selectedColor,
                        );

                        setState(() {
                          CustomCommandStore.addCommand(newCmd);
                        });

                        ActivityLogger.log(
                          title: 'Created voice command "$title"',
                          icon: selectedIcon,
                          color: selectedColor,
                        );

                        Navigator.of(sheetContext).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            duration: const Duration(seconds: 3),
                            content: Text('Voice command "$title" added successfully!'),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryBlue,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Save Command', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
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

  void _deleteCommand(CustomCommandItem cmd) {
    setState(() {
      CustomCommandStore.deleteCommand(cmd.id);
    });
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        duration: Duration(seconds: 3),
        content: Text('Command deleted'),
      ),
    );
  }

  void _executeCommand(CustomCommandItem cmd) {
    ActivityLogger.log(
      title: 'Executed voice command "${cmd.title}"',
      icon: cmd.icon,
      color: cmd.color,
    );
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 3),
        content: Text('Executing voice command: "${cmd.title}"...'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final commands = CustomCommandStore.commands;

    return Scaffold(
      appBar: const SubScreenTopBar(title: 'Custom Voice Commands'),
      body: WallpaperBackground(
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              Expanded(
                child: commands.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.mic_off_rounded, size: 48, color: AppColors.textSecondary),
                            SizedBox(height: 12),
                            Text(
                              'No custom voice commands added yet',
                              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Tap "+ Add Command" below to create custom voice triggers.',
                              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: commands.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, i) {
                          final c = commands[i];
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
                                  onTap: () => _executeCommand(c),
                                  child: const Padding(
                                    padding: EdgeInsets.all(4),
                                    child: Icon(Icons.play_circle_outline_rounded, color: AppColors.primaryBlue, size: 24),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                GestureDetector(
                                  onTap: () => _deleteCommand(c),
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
              Padding(
                padding: const EdgeInsets.all(16),
                child: GradientButton(
                  label: '+  Add Command',
                  onPressed: _addCommandDialog,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
