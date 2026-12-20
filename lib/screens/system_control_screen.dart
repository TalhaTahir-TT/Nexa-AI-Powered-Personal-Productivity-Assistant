import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';
import '../widgets/app_bottom_nav.dart';
import '../utils/activity_logger.dart';
import 'ai_chat_screen.dart';
import 'calendar_screen.dart';
import 'email_assistant_screen.dart';
import 'notes_screen.dart';
import 'files_folders_screen.dart';
import 'web_browser_screen.dart';
import 'settings_screen.dart';

class _SysAction {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  const _SysAction(this.icon, this.color, this.title, this.subtitle);
}

class SystemControlScreen extends StatefulWidget {
  const SystemControlScreen({super.key});

  @override
  State<SystemControlScreen> createState() => _SystemControlScreenState();
}

class _SystemControlScreenState extends State<SystemControlScreen> {
  static const MethodChannel _channel = MethodChannel('com.example.nexa_app/system_control');

  double _volumeLevel = 0.75;
  bool _isMuted = false;

  double _brightnessLevel = 0.80;
  bool _autoBrightness = true;

  @override
  void initState() {
    super.initState();
    _fetchSystemLevels();
  }

  Future<void> _fetchSystemLevels() async {
    try {
      final double? vol = await _channel.invokeMethod('getVolume');
      final double? bright = await _channel.invokeMethod('getBrightness');
      if (mounted) {
        setState(() {
          if (vol != null) _volumeLevel = vol;
          if (bright != null) _brightnessLevel = bright;
        });
      }
    } catch (e) {
      debugPrint('Error fetching system levels: $e');
    }
  }

  Future<void> _setVolume(double val) async {
    setState(() {
      _volumeLevel = val;
      _isMuted = false;
    });
    try {
      await _channel.invokeMethod('setVolume', {'volume': val});
    } catch (e) {
      debugPrint('Error setting volume: $e');
    }
  }

  Future<void> _setBrightness(double val) async {
    setState(() {
      _brightnessLevel = val;
    });
    try {
      await _channel.invokeMethod('setBrightness', {'brightness': val});
    } catch (e) {
      debugPrint('Error setting brightness: $e');
    }
  }

  static const _actions = [
    _SysAction(Icons.apps_rounded, Color(0xFF3B82F6), 'Open Application',
        'Launch any installed app'),
    _SysAction(Icons.volume_up_outlined, Color(0xFF8B5CF6), 'Volume Control',
        'Adjust volume level'),
    _SysAction(Icons.brightness_6_outlined, Color(0xFFF59E0B), 'Brightness',
        'Adjust screen brightness'),
    _SysAction(Icons.lock_outline_rounded, Color(0xFF6366F1), 'Lock Computer',
        'Lock device screen'),
    _SysAction(Icons.power_settings_new_rounded, Color(0xFFEF4444), 'Restart',
        'Power options & reboot'),
  ];

  // 1. Open Application Modal with actual navigation
  void _showOpenAppModal() {
    final apps = [
      ('Nexa Assistant', Icons.assistant_rounded, AppColors.primaryBlue, const AiChatScreen()),
      ('Calendar & Agenda', Icons.calendar_month_rounded, const Color(0xFF8B5CF6), const CalendarScreen()),
      ('Email Inbox', Icons.email_outlined, const Color(0xFF22C55E), const EmailAssistantScreen()),
      ('Notes & Docs', Icons.edit_note_rounded, const Color(0xFFF59E0B), const NotesScreen()),
      ('Files & Folders', Icons.folder_open_rounded, const Color(0xFF06B6D4), const FilesFoldersScreen()),
      ('Web Browser', Icons.public_rounded, const Color(0xFFEC4899), const WebBrowserScreen()),
      ('System Settings', Icons.settings_outlined, const Color(0xFF64748B), const SettingsScreen()),
    ];

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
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
              const Text(
                'Open Application',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 14),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: apps.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, i) {
                    final app = apps[i];
                    return GestureDetector(
                      onTap: () {
                        Navigator.of(sheetContext).pop();
                        ActivityLogger.log(
                          title: 'Launched app "${app.$1}"',
                          icon: app.$2,
                          color: app.$3,
                        );
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => app.$4),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: app.$3.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(app.$2, color: app.$3, size: 20),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              app.$1,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                            const Spacer(),
                            const Icon(Icons.arrow_forward_ios_rounded,
                                size: 14, color: AppColors.textSecondary),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // 2. Volume Control Modal
  void _showVolumeModal() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final pct = (_isMuted ? 0 : (_volumeLevel * 100)).toInt();
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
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
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Volume Control',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        _isMuted ? 'Muted' : '$pct%',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryBlue,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      IconButton(
                        icon: Icon(
                          _isMuted || _volumeLevel == 0
                              ? Icons.volume_off_rounded
                              : Icons.volume_down_rounded,
                          color: AppColors.primaryBlue,
                        ),
                        onPressed: () {
                          setState(() => _isMuted = !_isMuted);
                          setSheetState(() {});
                          final muteVal = _isMuted ? 0.0 : _volumeLevel;
                          _setVolume(muteVal);
                          ActivityLogger.log(
                            title: _isMuted ? 'Muted volume' : 'Unmuted volume',
                            icon: Icons.volume_up_rounded,
                            color: const Color(0xFF8B5CF6),
                          );
                        },
                      ),
                      Expanded(
                        child: Slider(
                          value: _isMuted ? 0 : _volumeLevel,
                          activeColor: AppColors.primaryBlue,
                          inactiveColor: AppColors.surfaceLight,
                          onChanged: (val) {
                            setState(() {
                              _volumeLevel = val;
                              _isMuted = false;
                            });
                            setSheetState(() {});
                            _setVolume(val);
                          },
                          onChangeEnd: (val) {
                            final p = (val * 100).toInt();
                            ActivityLogger.log(
                              title: 'Adjusted volume to $p%',
                              icon: Icons.volume_up_rounded,
                              color: const Color(0xFF8B5CF6),
                            );
                          },
                        ),
                      ),
                      const Icon(Icons.volume_up_rounded,
                          color: AppColors.primaryBlue),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [25, 50, 75, 100].map((level) {
                      return OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppColors.divider),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: () {
                          final val = level / 100.0;
                          setState(() {
                            _volumeLevel = val;
                            _isMuted = false;
                          });
                          setSheetState(() {});
                          _setVolume(val);
                          ActivityLogger.log(
                            title: 'Set volume to $level%',
                            icon: Icons.volume_up_rounded,
                            color: const Color(0xFF8B5CF6),
                          );
                        },
                        child: Text(
                          '$level%',
                          style: const TextStyle(color: Colors.white),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // 3. Brightness Control Modal
  void _showBrightnessModal() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final pct = (_brightnessLevel * 100).toInt();
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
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
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Brightness Control',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        '$pct%',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFF59E0B),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      const Icon(Icons.brightness_low_rounded,
                          color: Color(0xFFF59E0B)),
                      Expanded(
                        child: Slider(
                          value: _brightnessLevel,
                          activeColor: const Color(0xFFF59E0B),
                          inactiveColor: AppColors.surfaceLight,
                          onChanged: (val) {
                            setState(() {
                              _brightnessLevel = val;
                            });
                            setSheetState(() {});
                            _setBrightness(val);
                          },
                          onChangeEnd: (val) {
                            final p = (val * 100).toInt();
                            ActivityLogger.log(
                              title: 'Adjusted brightness to $p%',
                              icon: Icons.brightness_6_rounded,
                              color: const Color(0xFFF59E0B),
                            );
                          },
                        ),
                      ),
                      const Icon(Icons.brightness_high_rounded,
                          color: Color(0xFFF59E0B)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Auto Brightness',
                          style: TextStyle(color: Colors.white, fontSize: 13),
                        ),
                        Switch(
                          value: _autoBrightness,
                          activeThumbColor: const Color(0xFFF59E0B),
                          onChanged: (val) {
                            setState(() {
                              _autoBrightness = val;
                            });
                            setSheetState(() {});
                            ActivityLogger.log(
                              title: val ? 'Enabled Auto Brightness' : 'Disabled Auto Brightness',
                              icon: Icons.brightness_6_rounded,
                              color: const Color(0xFFF59E0B),
                            );
                          },
                        ),
                      ],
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

  // 4. Lock Computer Screen Overlay Simulator
  void _lockComputer() {
    ActivityLogger.log(
      title: 'Locked device screen',
      icon: Icons.lock_rounded,
      color: const Color(0xFF6366F1),
    );

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (lockContext) {
        return Dialog.fullscreen(
          backgroundColor: AppColors.background,
          child: WallpaperBackground(
            child: SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.primaryBlue.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.lock_rounded,
                          size: 48,
                          color: AppColors.primaryBlue,
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Device Locked',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Nexa Security System Active',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 36),
                      GradientButton(
                        label: 'Unlock with Biometrics / PIN',
                        onPressed: () {
                          Navigator.of(lockContext).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              backgroundColor: AppColors.surfaceLight,
                              duration: Duration(seconds: 3),
                              content: Text('Device Unlocked'),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // 5. Restart / Power Options Modal with Countdown Simulator
  void _showRestartModal() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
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
              const Text(
                'Power Options',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 14),
              _powerOptionTile(
                icon: Icons.restart_alt_rounded,
                color: const Color(0xFFEF4444),
                title: 'Restart System',
                subtitle: 'Reboot Nexa OS & reload services',
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  _startPowerCountdown('Restarting System');
                },
              ),
              const SizedBox(height: 8),
              _powerOptionTile(
                icon: Icons.bedtime_rounded,
                color: const Color(0xFF8B5CF6),
                title: 'Sleep Mode',
                subtitle: 'Low power state with quick resume',
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  ActivityLogger.log(
                    title: 'System entered Sleep Mode',
                    icon: Icons.bedtime_rounded,
                    color: const Color(0xFF8B5CF6),
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      backgroundColor: AppColors.surfaceLight,
                      duration: Duration(seconds: 3),
                      content: Text('System entered Sleep Mode'),
                    ),
                  );
                },
              ),
              const SizedBox(height: 8),
              _powerOptionTile(
                icon: Icons.power_settings_new_rounded,
                color: const Color(0xFF64748B),
                title: 'Shut Down',
                subtitle: 'Power off device completely',
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  _startPowerCountdown('Shutting Down');
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _powerOptionTile({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _startPowerCountdown(String actionTitle) {
    int seconds = 3;
    Timer? timer;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            timer ??= Timer.periodic(const Duration(seconds: 1), (t) {
              if (seconds > 1) {
                setDialogState(() => seconds--);
              } else {
                t.cancel();
                Navigator.of(dialogContext).pop();
                ActivityLogger.log(
                  title: '$actionTitle executed',
                  icon: Icons.power_settings_new_rounded,
                  color: const Color(0xFFEF4444),
                );
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    backgroundColor: AppColors.surfaceLight,
                    duration: const Duration(seconds: 3),
                    content: Text('$actionTitle completed successfully!'),
                  ),
                );
              }
            });

            return Dialog(
              backgroundColor: AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.power_settings_new_rounded,
                      color: Color(0xFFEF4444),
                      size: 40,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '$actionTitle in $seconds...',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Saving current session state...',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 20),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.divider),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        timer?.cancel();
                        Navigator.of(dialogContext).pop();
                      },
                      child: const Text('Cancel',
                          style: TextStyle(color: Colors.white)),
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

  void _handleActionTap(int index) {
    switch (index) {
      case 0:
        _showOpenAppModal();
        break;
      case 1:
        _showVolumeModal();
        break;
      case 2:
        _showBrightnessModal();
        break;
      case 3:
        _lockComputer();
        break;
      case 4:
        _showRestartModal();
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const SubScreenTopBar(title: 'System Control'),
      body: WallpaperBackground(
        child: SafeArea(
          top: false,
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: _actions.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final a = _actions[i];
              return GestureDetector(
                onTap: () => _handleActionTap(i),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: a.color.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(a.icon, color: a.color, size: 20),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              a.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              a.subtitle,
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: AppColors.textSecondary,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
