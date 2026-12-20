import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/app_bottom_nav.dart';
import '../utils/activity_logger.dart';

class CreateFolderScreen extends StatefulWidget {
  const CreateFolderScreen({super.key});

  @override
  State<CreateFolderScreen> createState() => _CreateFolderScreenState();
}

class _CreateFolderScreenState extends State<CreateFolderScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _subfolderController = TextEditingController();
  
  String _selectedLocation = 'Documents';
  Color _selectedColor = const Color(0xFFF59E0B);
  final List<String> _subfolders = [];

  final List<Color> _colorOptions = [
    const Color(0xFFF59E0B), // Amber
    const Color(0xFF3B82F6), // Blue
    const Color(0xFF8B5CF6), // Purple
    const Color(0xFF22C55E), // Green
    const Color(0xFF06B6D4), // Cyan
    const Color(0xFFEF4444), // Red
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _subfolderController.dispose();
    super.dispose();
  }

  void _addSubfolder() {
    final sub = _subfolderController.text.trim();
    if (sub.isNotEmpty && !_subfolders.contains(sub)) {
      setState(() {
        _subfolders.add(sub);
        _subfolderController.clear();
      });
    }
  }

  void _createFolder() {
    final folderName = _nameController.text.trim();
    if (folderName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a folder name'),
        ),
      );
      return;
    }

    ActivityLogger.log(
      title: 'Created folder "$folderName" in $_selectedLocation',
      icon: Icons.folder_rounded,
      color: _selectedColor,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Folder "$folderName" created successfully!'),
      ),
    );

    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const SubScreenTopBar(title: 'Create New Folder'),
      body: WallpaperBackground(
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Folder Name Section
                const Text(
                  'FOLDER NAME',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.1, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.divider),
                  ),
                  child: TextField(
                    controller: _nameController,
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                    decoration: const InputDecoration(
                      hintText: 'e.g. Work, Projects, Notes...',
                      hintStyle: TextStyle(color: AppColors.textSecondary),
                      border: InputBorder.none,
                      icon: Icon(Icons.folder_rounded, color: Color(0xFFF59E0B), size: 20),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Location Directory Section
                const Text(
                  'SAVE LOCATION',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.1, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedLocation,
                      dropdownColor: Colors.white,
                      isExpanded: true,
                      icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.black),
                      items: ['Documents', 'Downloads', 'Desktop', 'Cloud Drive'].map((loc) {
                        return DropdownMenuItem(
                          value: loc,
                          child: Row(
                            children: [
                              const Icon(Icons.folder_open_rounded, size: 18, color: AppColors.primaryBlue),
                              const SizedBox(width: 10),
                              Text(loc, style: const TextStyle(color: Colors.black, fontSize: 13.5, fontWeight: FontWeight.w500)),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: (v) => setState(() => _selectedLocation = v ?? 'Documents'),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Folder Color Tag Section
                const Text(
                  'FOLDER COLOR TAG',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.1, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: _colorOptions.map((color) {
                    final selected = _selectedColor == color;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedColor = color),
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: selected ? Border.all(color: Colors.white, width: 3) : null,
                          boxShadow: selected
                              ? [BoxShadow(color: color.withValues(alpha: 0.5), blurRadius: 8, spreadRadius: 2)]
                              : null,
                        ),
                        child: selected ? const Icon(Icons.check_rounded, color: Colors.white, size: 20) : null,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),

                // Custom Subfolders Section
                const Text(
                  'CUSTOM SUBFOLDERS',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.1, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.divider),
                        ),
                        child: TextField(
                          controller: _subfolderController,
                          style: const TextStyle(color: Colors.white, fontSize: 13),
                          onSubmitted: (_) => _addSubfolder(),
                          decoration: const InputDecoration(
                            hintText: 'Add subfolder name...',
                            hintStyle: TextStyle(color: AppColors.textSecondary),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton(
                      onPressed: _addSubfolder,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryBlue,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      child: const Text('Add', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (_subfolders.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(16),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.divider),
                    ),
                    child: const Text(
                      'No subfolders added yet. Type above to add subfolders.',
                      style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                    ),
                  )
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _subfolders.map((sub) {
                      return Chip(
                        backgroundColor: AppColors.surfaceLight,
                        deleteIconColor: AppColors.textSecondary,
                        label: Text(sub, style: const TextStyle(fontSize: 12, color: Colors.white)),
                        onDeleted: () => setState(() => _subfolders.remove(sub)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      );
                    }).toList(),
                  ),
                const SizedBox(height: 36),

                // Create Folder Action Button
                GradientButton(
                  label: 'Create Folder',
                  height: 50,
                  onPressed: _createFolder,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
