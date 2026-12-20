import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/settings_widgets.dart';

class AiPreferencesScreen extends StatefulWidget {
  const AiPreferencesScreen({super.key});
  @override
  State<AiPreferencesScreen> createState() => _AiPreferencesScreenState();
}

class _AiPreferencesScreenState extends State<AiPreferencesScreen> {
  String selectedResponseStyle = 'Friendly & Professional';
  String selectedCreativityLevel = 'Balanced';
  bool memory = true;
  bool contextAwareness = true;
  bool autoSummary = false;
  String selectedAiProvider = 'Google Gemini (1.5 Flash)';

  final List<String> responseStyles = [
    'Friendly & Professional',
    'Concise & Direct',
    'Detailed & Analytical',
    'Casual & Conversational',
  ];

  final List<String> creativityLevels = [
    'Precise',
    'Balanced',
    'Creative',
    'Experimental',
  ];

  final List<String> aiProviders = [
    'OpenAI (GPT-4o)',
    'Anthropic (Claude 3.5)',
    'Google Gemini (Pro)',
    'Local LLM (Ollama)',
  ];

  void _showPickerModal({
    required String title,
    required List<String> items,
    required String selectedItem,
    required ValueChanged<String> onSelected,
  }) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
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
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.black),
              ),
              const SizedBox(height: 12),
              ...items.map((item) {
                final isSelected = item == selectedItem;
                return ListTile(
                  title: Text(item, style: const TextStyle(fontSize: 14, color: Colors.black, fontWeight: FontWeight.w500)),
                  trailing: Icon(
                    isSelected ? Icons.radio_button_checked_rounded : Icons.radio_button_unchecked_rounded,
                    color: isSelected ? AppColors.primaryBlue : Colors.black45,
                  ),
                  onTap: () {
                    onSelected(item);
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('$title updated to $item')),
                    );
                  },
                );
              }),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: WallpaperBackground(
        child: SafeArea(
          child: Column(
            children: [
              const SettingsHeader(
                title: 'AI Preferences',
                subtitle: 'Customize how Nexa responds and works for you',
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    SettingsListRow(
                      icon: Icons.chat_bubble_outline_rounded,
                      title: 'Response Style',
                      subtitle: selectedResponseStyle,
                      onTap: () => _showPickerModal(
                        title: 'Select Response Style',
                        items: responseStyles,
                        selectedItem: selectedResponseStyle,
                        onSelected: (v) => setState(() => selectedResponseStyle = v),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SettingsListRow(
                      icon: Icons.auto_awesome_rounded,
                      iconColor: const Color(0xFF8B5CF6),
                      title: 'Creativity Level',
                      subtitle: selectedCreativityLevel,
                      onTap: () => _showPickerModal(
                        title: 'Select Creativity Level',
                        items: creativityLevels,
                        selectedItem: selectedCreativityLevel,
                        onSelected: (v) => setState(() => selectedCreativityLevel = v),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SettingsListRow(
                      icon: Icons.memory_rounded,
                      title: 'Memory',
                      subtitle: 'Remember important details',
                      trailing: Switch(
                        value: memory,
                        onChanged: (v) {
                          setState(() => memory = v);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(v ? 'Memory enabled' : 'Memory disabled')),
                          );
                        },
                        activeThumbColor: AppColors.primaryBlue,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SettingsListRow(
                      icon: Icons.psychology_alt_outlined,
                      title: 'Context Awareness',
                      subtitle: 'Use recent conversations',
                      trailing: Switch(
                        value: contextAwareness,
                        onChanged: (v) {
                          setState(() => contextAwareness = v);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(v ? 'Context Awareness enabled' : 'Context Awareness disabled')),
                          );
                        },
                        activeThumbColor: AppColors.primaryBlue,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SettingsListRow(
                      icon: Icons.short_text_rounded,
                      title: 'Auto Summary',
                      subtitle: 'Summarize long content',
                      trailing: Switch(
                        value: autoSummary,
                        onChanged: (v) {
                          setState(() => autoSummary = v);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(v ? 'Auto Summary enabled' : 'Auto Summary disabled')),
                          );
                        },
                        activeThumbColor: AppColors.primaryBlue,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SettingsListRow(
                      icon: Icons.hub_outlined,
                      iconColor: const Color(0xFF22D3EE),
                      title: 'AI Provider',
                      subtitle: selectedAiProvider,
                      onTap: () => _showPickerModal(
                        title: 'Select AI Provider',
                        items: aiProviders,
                        selectedItem: selectedAiProvider,
                        onSelected: (v) => setState(() => selectedAiProvider = v),
                      ),
                    ),
                  ],
                ),
              ),
              SettingsBottomNav(currentIndex: 4, onTap: (i) {
                if (i == 4) return;
                Navigator.of(context).maybePop();
              }),
            ],
          ),
        ),
      ),
    );
  }
}
