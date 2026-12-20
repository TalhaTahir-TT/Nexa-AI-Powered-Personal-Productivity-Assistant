import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/app_bottom_nav.dart';

class _Tool {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  const _Tool(this.icon, this.color, this.title, this.subtitle);
}

class AiProductivityToolsScreen extends StatelessWidget {
  const AiProductivityToolsScreen({super.key});

  static const _tools = [
    _Tool(Icons.summarize_outlined, Color(0xFF3B82F6), 'Summarize Text', 'Paste or upload a doc'),
    _Tool(Icons.mail_outline_rounded, Color(0xFF22C55E), 'Write Email', 'Draft in seconds'),
    _Tool(Icons.data_object_rounded, Color(0xFF8B5CF6), 'Generate Code', 'Any language'),
    _Tool(Icons.school_outlined, Color(0xFFF59E0B), 'Explain Topic', 'Ask Nexa anything'),
    _Tool(Icons.favorite_border_rounded, Color(0xFFEF4444), 'Favorite Content', 'Saved for later'),
    _Tool(Icons.event_note_outlined, Color(0xFF22D3EE), 'Create Plan', 'Day, week or project'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const SubScreenTopBar(title: 'AI Productivity Tools'),
      body: WallpaperBackground(
        child: SafeArea(
          top: false,
          child: GridView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _tools.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.95,
            ),
            itemBuilder: (context, i) {
              final t = _tools[i];
              return Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 40, height: 40,
                      decoration: BoxDecoration(color: t.color.withValues(alpha:0.18), borderRadius: BorderRadius.circular(12)),
                      child: Icon(t.icon, color: t.color, size: 19),
                    ),
                    const Spacer(),
                    Text(t.title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    const SizedBox(height: 4),
                    Text(t.subtitle, style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary)),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
