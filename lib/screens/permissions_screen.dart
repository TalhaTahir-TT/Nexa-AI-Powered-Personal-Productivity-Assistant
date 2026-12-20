import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'login_screen.dart';

class _PermissionItem {
  final IconData icon;
  final String title;
  final String subtitle;
  final String key;

  const _PermissionItem(this.icon, this.title, this.subtitle, this.key);
}

class PermissionsScreen extends StatefulWidget {
  const PermissionsScreen({super.key});

  @override
  State<PermissionsScreen> createState() => _PermissionsScreenState();
}

class _PermissionsScreenState extends State<PermissionsScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _staggerController;

  final Map<String, bool> _permissionStates = {
    'mic': true,
    'notifications': true,
    'storage': true,
    'system': true,
  };

  final List<_PermissionItem> _permissions = const [
    _PermissionItem(
      Icons.mic_rounded,
      'Microphone Access',
      'For voice commands and AI conversations',
      'mic',
    ),
    _PermissionItem(
      Icons.notifications_active_rounded,
      'Notifications',
      'For smart reminders and daily briefings',
      'notifications',
    ),
    _PermissionItem(
      Icons.folder_special_rounded,
      'Files & Storage',
      'To access pictures, videos, documents, music & downloads',
      'storage',
    ),
    _PermissionItem(
      Icons.shield_rounded,
      'System Control',
      'To execute automated productivity workflows',
      'system',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);

    _staggerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..forward();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _staggerController.dispose();
    super.dispose();
  }

  Widget _buildPermissionCard(int index, _PermissionItem p) {
    final isGranted = _permissionStates[p.key] ?? false;

    final slideAnimation = Tween<Offset>(
      begin: const Offset(0.2, 0),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _staggerController,
        curve: Interval(
          (index * 0.18).clamp(0.0, 1.0),
          1.0,
          curve: Curves.easeOutCubic,
        ),
      ),
    );

    final fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _staggerController,
        curve: Interval(
          (index * 0.18).clamp(0.0, 1.0),
          1.0,
          curve: Curves.easeIn,
        ),
      ),
    );

    return SlideTransition(
      position: slideAnimation,
      child: FadeTransition(
        opacity: fadeAnimation,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isGranted
                  ? AppColors.primaryBlue.withValues(alpha: 0.4)
                  : AppColors.divider,
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isGranted
                      ? AppColors.primaryBlue.withValues(alpha: 0.22)
                      : Colors.white10,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  p.icon,
                  color: isGranted ? AppColors.primaryBlue : AppColors.textSecondary,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      p.subtitle,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: isGranted,
                activeTrackColor: AppColors.primaryBlue,
                activeThumbColor: Colors.white,
                onChanged: (val) {
                  setState(() {
                    _permissionStates[p.key] = val;
                  });
                  ScaffoldMessenger.of(context).clearSnackBars();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      duration: const Duration(seconds: 2),
                      backgroundColor: Colors.white,
                      content: Text(
                        '${p.title} ${val ? "Granted" : "Disabled"}',
                        style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: WallpaperBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.chevron_left, color: Colors.white),
                    ),
                    const SizedBox(width: 4),
                    const NexaLogo(size: 34, showWordmark: false),
                    const SizedBox(width: 10),
                    const Text(
                      'NEXA',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        letterSpacing: 3,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Animated Security Shield Header
                Center(
                  child: AnimatedBuilder(
                    animation: _pulseController,
                    builder: (context, _) {
                      final pulse = math.sin(_pulseController.value * math.pi);
                      return Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.primaryBlue
                                  .withValues(alpha: 0.12),
                              border: Border.all(
                                color: AppColors.cyan.withValues(
                                  alpha: 0.3 + (pulse * 0.2),
                                ),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primaryBlue.withValues(
                                    alpha: 0.35,
                                  ),
                                  blurRadius: 20 + (pulse * 8),
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.verified_user_rounded,
                              size: 36,
                              color: AppColors.cyan,
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Allow Nexa to Access',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Secured & Encrypted Local AI Assistant',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),

                // Animated Staggered Permission Cards
                Expanded(
                  child: ListView.separated(
                    itemCount: _permissions.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, i) {
                      return _buildPermissionCard(i, _permissions[i]);
                    },
                  ),
                ),

                GradientButton(
                  label: 'Next',
                  onPressed: () => Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
