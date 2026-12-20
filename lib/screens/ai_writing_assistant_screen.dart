import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/app_bottom_nav.dart';

class AiWritingAssistantScreen extends StatefulWidget {
  const AiWritingAssistantScreen({super.key});
  @override
  State<AiWritingAssistantScreen> createState() => _AiWritingAssistantScreenState();
}

class _AiWritingAssistantScreenState extends State<AiWritingAssistantScreen> {
  int _type = 0;
  final _types = const [
    (Icons.mail_outline_rounded, 'Email'),
    (Icons.description_outlined, 'Report'),
    (Icons.article_outlined, 'Blog'),
    (Icons.badge_outlined, 'Resume'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const SubScreenTopBar(title: 'AI Writing Assistant'),
      body: WallpaperBackground(
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(color: AppColors.surfaceLight, borderRadius: BorderRadius.circular(16)),
                        child: const TextField(
                          maxLines: 5,
                          decoration: InputDecoration(border: InputBorder.none, hintText: 'Write anything...'),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Wrap(
                        spacing: 10, runSpacing: 10,
                        children: List.generate(_types.length, (i) {
                          final selected = i == _type;
                          final t = _types[i];
                          return GestureDetector(
                            onTap: () => setState(() => _type = i),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                              decoration: BoxDecoration(
                                color: selected ? AppColors.primaryBlue : AppColors.card,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(mainAxisSize: MainAxisSize.min, children: [
                                Icon(t.$1, size: 16, color: selected ? Colors.white : AppColors.textSecondary),
                                const SizedBox(width: 6),
                                Text(t.$2, style: const TextStyle(fontSize: 12)),
                              ]),
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: GradientButton(label: 'Generate', onPressed: () {}),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
