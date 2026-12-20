import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../utils/activity_logger.dart';
import 'email_assistant_screen.dart';

class ComposeEmailScreen extends StatefulWidget {
  const ComposeEmailScreen({super.key});

  @override
  State<ComposeEmailScreen> createState() => _ComposeEmailScreenState();
}

class _ComposeEmailScreenState extends State<ComposeEmailScreen> {
  final _to = TextEditingController(text: 'client@example.com');
  final _subject = TextEditingController(text: 'Project Update');
  final _body = TextEditingController(
      text: 'Hi,\n\nI wanted to let you know that the project '
          'is expected to be completed by tomorrow.\n\nBest regards,\nTalha');

  @override
  void dispose() {
    _to.dispose();
    _subject.dispose();
    _body.dispose();
    super.dispose();
  }

  void _sendEmail() {
    final recipient = _to.text.trim();
    final subjectText = _subject.text.trim();
    final bodyText = _body.text.trim();

    if (recipient.isEmpty || subjectText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in recipient and subject'),
        ),
      );
      return;
    }

    // Add to Sent EmailStore
    EmailStore.addEmail(
      EmailItem(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        sender: recipient,
        email: recipient,
        subject: subjectText,
        body: bodyText,
        time: 'Just now',
        category: 'Sent',
        isRead: true,
        avatarColor: const Color(0xFF22C55E),
      ),
    );

    // Log user activity
    ActivityLogger.log(
      title: 'Sent email to $recipient',
      icon: Icons.email_rounded,
      color: const Color(0xFFF59E0B),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        duration: Duration(seconds: 3),
        content: Text('Email sent successfully!'),
      ),
    );

    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Compose Email',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
        actions: [
          IconButton(
            icon: const Icon(Icons.close_rounded),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        ],
      ),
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
                      const Text('To',
                          style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                      const SizedBox(height: 6),
                      TextField(controller: _to),
                      const SizedBox(height: 16),
                      const Text('Subject',
                          style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                      const SizedBox(height: 6),
                      TextField(controller: _subject),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceLight,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: TextField(
                          controller: _body,
                          maxLines: 10,
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          TextButton.icon(
                            onPressed: () {},
                            icon: const Icon(Icons.autorenew_rounded, size: 16),
                            label: const Text('Regenerate'),
                          ),
                          const SizedBox(width: 8),
                          TextButton.icon(
                            onPressed: () {},
                            icon: const Icon(Icons.copy_rounded, size: 16),
                            label: const Text('Copy'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          side: const BorderSide(color: AppColors.divider),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                        ),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: GradientButton(
                        label: 'Send',
                        height: 48,
                        onPressed: _sendEmail,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
