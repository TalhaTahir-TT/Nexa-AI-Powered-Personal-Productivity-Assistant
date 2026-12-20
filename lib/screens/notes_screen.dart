import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/app_bottom_nav.dart';
import '../utils/activity_logger.dart';


class _NoteItem {
  final String id;
  String title;
  String content;
  String category;
  DateTime date;
  bool isFavorite;

  _NoteItem(
    this.id,
    this.title,
    this.content,
    this.category,
    this.date, {
    bool? isFavorite,
  }) : isFavorite = isFavorite ?? false;
}

class _NoteCategory {
  final IconData icon;
  final Color color;
  final String title;

  const _NoteCategory(this.icon, this.color, this.title);
}

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  static const _categories = [
    _NoteCategory(Icons.lightbulb_outline_rounded, Color(0xFFF59E0B), 'Project Ideas'),
    _NoteCategory(Icons.groups_outlined, Color(0xFF3B82F6), 'Meeting Notes'),
    _NoteCategory(Icons.school_outlined, Color(0xFF8B5CF6), 'Flutter Learning'),
    _NoteCategory(Icons.link_rounded, Color(0xFF22C55E), 'Important Links'),
  ];

  final List<_NoteItem> _notesList = []; // Dummy data removed!
  String _searchQuery = '';

  int _getCategoryCount(String category) {
    return _notesList.where((n) => n.category == category).length;
  }

  void _addNewNote({
    required String title,
    required String content,
    required String category,
  }) {
    setState(() {
      _notesList.insert(
        0,
        _NoteItem(
          DateTime.now().millisecondsSinceEpoch.toString(),
          title,
          content,
          category,
          DateTime.now(),
        ),
      );
    });

    ActivityLogger.log(
      title: 'Created note "$title"',
      icon: Icons.note_add_rounded,
      color: const Color(0xFFEC4899),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: Colors.white,
        duration: Duration(seconds: 3),
        content: Text('Note created successfully!', style: TextStyle(color: Colors.black)),
      ),
    );
  }

  void _deleteNote(String id) {
    final note = _notesList.firstWhere((n) => n.id == id, orElse: () => _notesList.first);
    setState(() {
      _notesList.removeWhere((n) => n.id == id);
    });

    ActivityLogger.log(
      title: 'Deleted note "${note.title}"',
      icon: Icons.delete_outline_rounded,
      color: const Color(0xFFEF4444),
    );

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: Colors.white,
        duration: Duration(seconds: 3),
        content: Text('Note deleted', style: TextStyle(color: Colors.black)),
      ),
    );
  }

  void _toggleFavorite(String id) {
    setState(() {
      final index = _notesList.indexWhere((n) => n.id == id);
      if (index != -1) {
        _notesList[index].isFavorite = !_notesList[index].isFavorite;
      }
    });
  }

  void _showNewNoteModal({String? initialCategory}) {
    final titleCtrl = TextEditingController();
    final contentCtrl = TextEditingController();
    String selectedCategory = initialCategory ?? _categories.first.title;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
                left: 20,
                right: 20,
                top: 16,
              ),
              child: SingleChildScrollView(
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
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Create New Note',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.of(sheetContext).pop(),
                          icon: const Icon(Icons.close_rounded, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Text('Category', style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.divider),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: selectedCategory,
                          dropdownColor: AppColors.surface,
                          isExpanded: true,
                          icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.textSecondary),
                          items: _categories.map((c) {
                            return DropdownMenuItem(
                              value: c.title,
                              child: Text(c.title, style: const TextStyle(color: Colors.white, fontSize: 13.5)),
                            );
                          }).toList(),
                          onChanged: (v) => setSheetState(() => selectedCategory = v ?? selectedCategory),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text('Note Title', style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: titleCtrl,
                      style: const TextStyle(color: Colors.white, fontSize: 13.5),
                      decoration: const InputDecoration(
                        hintText: 'Enter note title...',
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text('Note Content', style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: contentCtrl,
                      maxLines: 5,
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                      decoration: const InputDecoration(
                        hintText: 'Type your notes here...',
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: ElevatedButton(
                        onPressed: () {
                          final title = titleCtrl.text.trim();
                          final content = contentCtrl.text.trim();
                          if (title.isEmpty) return;

                          _addNewNote(
                            title: title,
                            content: content.isEmpty ? 'No additional notes.' : content,
                            category: selectedCategory,
                          );

                          Navigator.of(sheetContext).pop();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryBlue,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text('Save Note', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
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
    final filteredNotes = _notesList.where((n) {
      if (_searchQuery.isEmpty) return true;
      return n.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          n.content.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();

    return Scaffold(
      appBar: const SubScreenTopBar(title: 'Notes & Save Docs'),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primaryBlue,
        onPressed: () => _showNewNoteModal(),
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('New Note', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: WallpaperBackground(
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              // Search Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: TextField(
                    style: const TextStyle(color: Colors.white, fontSize: 13.5),
                    onChanged: (v) => setState(() => _searchQuery = v),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Search notes and saved docs...',
                      hintStyle: TextStyle(color: AppColors.textSecondary),
                      prefixIcon: Icon(Icons.search, size: 20, color: AppColors.textSecondary),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Categories Grid
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _categories.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 2.2,
                  ),
                  itemBuilder: (context, i) {
                    final cat = _categories[i];
                    final count = _getCategoryCount(cat.title);
                    return GestureDetector(
                      onTap: () => _showNewNoteModal(initialCategory: cat.title),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.divider),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: cat.color.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(cat.icon, color: cat.color, size: 20),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    cat.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5, color: Colors.white),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '$count note${count == 1 ? '' : 's'}',
                                    style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),

              // Notes List Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    const Text(
                      'Your Saved Notes',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5, color: Colors.white),
                    ),
                    const Spacer(),
                    Text(
                      '${filteredNotes.length} note${filteredNotes.length == 1 ? '' : 's'}',
                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // Notes List
              Expanded(
                child: filteredNotes.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.note_alt_outlined, size: 48, color: AppColors.textSecondary),
                            SizedBox(height: 12),
                            Text(
                              'No notes created yet',
                              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Tap "New Note" below to write and save documents.',
                              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 80),
                        itemCount: filteredNotes.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, i) {
                          final note = filteredNotes[i];
                          return Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.card,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.divider),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: AppColors.primaryBlue.withValues(alpha: 0.15),
                                              borderRadius: BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              note.category,
                                              style: const TextStyle(fontSize: 9.5, color: AppColors.primaryBlue, fontWeight: FontWeight.bold),
                                            ),
                                          ),
                                          const Spacer(),
                                          Text(
                                            '${note.date.hour}:${note.date.minute.toString().padLeft(2, '0')}',
                                            style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        note.title,
                                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5, color: Colors.white),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        note.content,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary, height: 1.3),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Column(
                                  children: [
                                    GestureDetector(
                                      onTap: () => _toggleFavorite(note.id),
                                      child: Icon(
                                        note.isFavorite ? Icons.star_rounded : Icons.star_outline_rounded,
                                        color: note.isFavorite ? const Color(0xFFF59E0B) : AppColors.textSecondary,
                                        size: 20,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    GestureDetector(
                                      onTap: () => _deleteNote(note.id),
                                      child: const Icon(Icons.delete_outline_rounded, color: Color(0xFFEF4444), size: 18),
                                    ),
                                  ],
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
      bottomNavigationBar: const AppBottomNav(currentIndex: 1),
    );
  }
}
