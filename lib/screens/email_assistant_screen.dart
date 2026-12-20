import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/app_bottom_nav.dart';
import 'compose_email_screen.dart';

class EmailItem {
  final String id;
  final String sender;
  final String email;
  final String subject;
  final String body;
  final String time;
  final String category; // 'Inbox', 'Sent'
  bool isRead;
  final Color avatarColor;

  EmailItem({
    required this.id,
    required this.sender,
    required this.email,
    required this.subject,
    required this.body,
    required this.time,
    required this.category,
    this.isRead = false,
    required this.avatarColor,
  });
}

class EmailStore {
  static final List<EmailItem> emails = [
    EmailItem(
      id: '1',
      sender: 'Nexa AI Support',
      email: 'support@nexa.ai',
      subject: 'Welcome to Nexa AI Assistant',
      body: 'Hi Talha,\n\nWelcome to Nexa AI Assistant! You can now manage your tasks, emails, projects and notes seamlessly.\n\nBest regards,\nNexa Team',
      time: '09:00 AM',
      category: 'Inbox',
      isRead: false,
      avatarColor: const Color(0xFF3B82F6),
    ),
    EmailItem(
      id: '2',
      sender: 'Client Project Review',
      email: 'client@example.com',
      subject: 'Flutter App UI Design Approval',
      body: 'Hi, we reviewed the latest Flutter project UI design. It looks exceptional! Let us proceed with the backend integration.',
      time: 'Yesterday',
      category: 'Inbox',
      isRead: true,
      avatarColor: const Color(0xFF8B5CF6),
    ),
  ];

  static void addEmail(EmailItem item) {
    emails.insert(0, item);
  }

  static void deleteEmail(String id) {
    emails.removeWhere((e) => e.id == id);
  }

  static void markAsRead(String id) {
    final email = emails.firstWhere((e) => e.id == id, orElse: () => emails.first);
    email.isRead = true;
  }
}

class EmailAssistantScreen extends StatefulWidget {
  const EmailAssistantScreen({super.key});

  @override
  State<EmailAssistantScreen> createState() => _EmailAssistantScreenState();
}

class _EmailAssistantScreenState extends State<EmailAssistantScreen> {
  int _tab = 0;
  final _tabs = const ['Inbox', 'Unread', 'Sent'];
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<EmailItem> get _filteredEmails {
    List<EmailItem> list = [];
    if (_tab == 0) {
      list = EmailStore.emails.where((e) => e.category == 'Inbox').toList();
    } else if (_tab == 1) {
      list = EmailStore.emails.where((e) => e.category == 'Inbox' && !e.isRead).toList();
    } else {
      list = EmailStore.emails.where((e) => e.category == 'Sent').toList();
    }

    if (_searchQuery.isNotEmpty) {
      list = list.where((e) =>
          e.sender.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          e.subject.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          e.body.toLowerCase().contains(_searchQuery.toLowerCase())).toList();
    }
    return list;
  }

  void _readEmail(EmailItem email) {
    if (!email.isRead) {
      setState(() {
        EmailStore.markAsRead(email.id);
      });
    }

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.75,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          expand: false,
          builder: (context, scrollController) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: ListView(
                controller: scrollController,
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
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: email.avatarColor,
                        child: Text(
                          email.sender.isNotEmpty ? email.sender[0] : 'U',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              email.sender,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              email.email,
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        email.time,
                        style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(color: AppColors.divider),
                  const SizedBox(height: 12),
                  Text(
                    email.subject,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    email.body,
                    style: const TextStyle(
                      fontSize: 13.5,
                      color: Colors.white70,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 30),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.of(context).pop();
                            Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => const ComposeEmailScreen()),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryBlue,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          icon: const Icon(Icons.reply_rounded, size: 18, color: Colors.white),
                          label: const Text('Reply', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      IconButton(
                        onPressed: () {
                          setState(() {
                            EmailStore.deleteEmail(email.id);
                          });
                          Navigator.of(context).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              backgroundColor: AppColors.surfaceLight,
                              duration: Duration(seconds: 3),
                              content: Text('Email deleted'),
                            ),
                          );
                        },
                        icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFEF4444)),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _deleteEmail(EmailItem email) {
    setState(() {
      EmailStore.deleteEmail(email.id);
    });
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: AppColors.surfaceLight,
        duration: Duration(seconds: 3),
        content: Text('Email deleted successfully'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final emails = _filteredEmails;
    final unreadCount = EmailStore.emails.where((e) => e.category == 'Inbox' && !e.isRead).length;

    return Scaffold(
      appBar: SubScreenTopBar(
        title: 'Email Assistant',
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_note_rounded, size: 20),
            onPressed: () async {
              await Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ComposeEmailScreen()),
              );
              setState(() {});
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primaryBlue,
        onPressed: () async {
          await Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const ComposeEmailScreen()),
          );
          setState(() {});
        },
        icon: const Icon(Icons.edit_rounded, color: Colors.white),
        label: const Text('Compose', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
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
                    controller: _searchController,
                    style: const TextStyle(color: Colors.white, fontSize: 13.5),
                    onChanged: (v) => setState(() => _searchQuery = v),
                    decoration: const InputDecoration(
                      hintText: 'Search emails by sender, subject...',
                      hintStyle: TextStyle(color: AppColors.textSecondary),
                      border: InputBorder.none,
                      icon: Icon(Icons.search, size: 20, color: AppColors.textSecondary),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Tabs (Inbox, Unread, Sent)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLight.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.divider),
                  ),
                  child: Row(
                    children: List.generate(_tabs.length, (i) {
                      final selected = i == _tab;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _tab = i),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 9),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: selected ? AppColors.primaryBlue : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  _tabs[i],
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                                    color: selected ? Colors.white : AppColors.textSecondary,
                                  ),
                                ),
                                if (i == 1 && unreadCount > 0) ...[
                                  const SizedBox(width: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                                    decoration: BoxDecoration(
                                      color: selected ? Colors.white.withValues(alpha: 0.25) : AppColors.card,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      '$unreadCount',
                                      style: TextStyle(
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.bold,
                                        color: selected ? Colors.white : AppColors.primaryBlue,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Email List
              Expanded(
                child: emails.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.mark_email_unread_outlined, size: 48, color: AppColors.textSecondary),
                            SizedBox(height: 12),
                            Text(
                              'No emails found',
                              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Your inbox or sent items will appear here.',
                              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 80),
                        itemCount: emails.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, i) {
                          final e = emails[i];
                          return GestureDetector(
                            onTap: () => _readEmail(e),
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppColors.card,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: !e.isRead
                                      ? AppColors.primaryBlue.withValues(alpha: 0.4)
                                      : AppColors.divider,
                                ),
                              ),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 18,
                                    backgroundColor: e.avatarColor,
                                    child: Text(
                                      e.sender.isNotEmpty ? e.sender[0] : 'U',
                                      style: const TextStyle(fontSize: 13, color: Colors.white, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                e.sender,
                                                style: TextStyle(
                                                  fontWeight: !e.isRead ? FontWeight.w800 : FontWeight.w600,
                                                  fontSize: 13,
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                            Text(
                                              e.time,
                                              style: const TextStyle(fontSize: 10.5, color: AppColors.textSecondary),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          e.subject,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: !e.isRead ? FontWeight.w700 : FontWeight.normal,
                                            color: !e.isRead ? Colors.white : AppColors.textSecondary,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          e.body,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  GestureDetector(
                                    onTap: () => _deleteEmail(e),
                                    child: const Padding(
                                      padding: EdgeInsets.all(4),
                                      child: Icon(Icons.delete_outline_rounded, size: 18, color: Color(0xFFEF4444)),
                                    ),
                                  ),
                                ],
                              ),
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
