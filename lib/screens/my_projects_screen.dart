import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/app_bottom_nav.dart';

class _Project {
  final IconData icon;
  final Color color;
  final String name;
  final double progress;
  const _Project(this.icon, this.color, this.name, this.progress);
}

class MyProjectsScreen extends StatelessWidget {
  const MyProjectsScreen({super.key});

  static const _projects = [
    _Project(Icons.language_rounded, Color(0xFF3B82F6), 'Website Redesign', 0.20),
    _Project(Icons.phone_iphone_rounded, Color(0xFF8B5CF6), 'Mobile App', 0.75),
    _Project(Icons.smart_toy_outlined, Color(0xFF22C55E), 'AI Assistant', 0.30),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const SubScreenTopBar(title: 'My Projects'),
      body: WallpaperBackground(
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: _projects.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    final p = _projects[i];
                    return Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            Container(
                              width: 38, height: 38,
                              decoration: BoxDecoration(color: p.color.withValues(alpha:0.18), borderRadius: BorderRadius.circular(10)),
                              child: Icon(p.icon, color: p.color, size: 18),
                            ),
                            const SizedBox(width: 12),
                            Expanded(child: Text(p.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13))),
                            Text('${(p.progress * 100).round()}%',
                                style: TextStyle(fontSize: 12, color: p.color, fontWeight: FontWeight.w600)),
                          ]),
                          const SizedBox(height: 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: p.progress, minHeight: 6,
                              backgroundColor: AppColors.surfaceLight,
                              valueColor: AlwaysStoppedAnimation(p.color),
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
                child: GradientButton(label: '+  New Project', onPressed: () {}),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
