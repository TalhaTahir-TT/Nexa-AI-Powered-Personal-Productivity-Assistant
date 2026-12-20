import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../utils/session_manager.dart';
import 'dashboard_screen.dart';

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _nameCtrl = TextEditingController(text: 'Nexa');
  String _language = 'English';
  String _voice = 'Nexa (Female)';
  String? _selectedAvatarAsset;

  @override
  void initState() {
    super.initState();
    _nameCtrl.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  String get _firstInitial {
    final text = _nameCtrl.text.trim();
    if (text.isEmpty) return 'N';
    return text[0].toUpperCase();
  }

  void _showImageSourcePicker() {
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
                'Select Profile Photo',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              _pickerOptionTile(
                icon: Icons.camera_alt_rounded,
                color: AppColors.primaryBlue,
                title: 'Take Photo (Camera)',
                subtitle: 'Capture new photo using camera',
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  setState(() => _selectedAvatarAsset = 'assets/logo.jpeg');
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      backgroundColor: AppColors.surfaceLight,
                      content: Text('Profile photo captured with Camera'),
                    ),
                  );
                },
              ),
              const SizedBox(height: 8),
              _pickerOptionTile(
                icon: Icons.photo_library_rounded,
                color: const Color(0xFF8B5CF6),
                title: 'Choose from Gallery',
                subtitle: 'Select image from device storage',
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  setState(() => _selectedAvatarAsset = 'assets/splash_bg.jpg');
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      backgroundColor: AppColors.surfaceLight,
                      content: Text('Image selected from Gallery'),
                    ),
                  );
                },
              ),
              const SizedBox(height: 8),
              _pickerOptionTile(
                icon: Icons.travel_explore_rounded,
                color: const Color(0xFFEA4335),
                title: 'Google Images & Avatars',
                subtitle: 'Browse Google account avatars',
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  _showGoogleImagesPresetPicker();
                },
              ),
              if (_selectedAvatarAsset != null) ...[
                const SizedBox(height: 8),
                _pickerOptionTile(
                  icon: Icons.delete_outline_rounded,
                  color: const Color(0xFFEF4444),
                  title: 'Remove Photo',
                  subtitle: 'Revert to initial letter avatar',
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    setState(() => _selectedAvatarAsset = null);
                  },
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  void _showGoogleImagesPresetPicker() {
    final presets = [
      ('assets/logo.jpeg', 'Nexa Brand Avatar'),
      ('assets/splash_bg.jpg', 'Futuristic Cyber Ambient'),
      ('assets/logo.jpg', 'Google Connected Profile'),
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
                'Google Images & Avatars',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 14),
              ...presets.map((p) {
                return GestureDetector(
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    setState(() => _selectedAvatarAsset = p.$1);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        backgroundColor: AppColors.surfaceLight,
                        content: Text('Selected "${p.$2}" from Google Images'),
                      ),
                    );
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.asset(
                            p.$1,
                            width: 42,
                            height: 42,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            p.$2,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 14,
                          color: AppColors.textSecondary,
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  Widget _pickerOptionTile({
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

  Widget _dropdownField(
    String value,
    List<String> options,
    ValueChanged<String?> onChanged,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          dropdownColor: Colors.white,
          icon: const Icon(Icons.keyboard_arrow_down,
              color: Colors.black),
          style: const TextStyle(color: Colors.black, fontSize: 15, fontWeight: FontWeight.w600),
          items: options
              .map((o) => DropdownMenuItem(
                    value: o,
                    child: Text(o, style: const TextStyle(color: Colors.black, fontSize: 15, fontWeight: FontWeight.w500)),
                  ))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: WallpaperBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                const NexaLogo(size: 46, wordmarkFontSize: 18),
                const SizedBox(height: 24),
                const Text(
                  'What should Nexa call you?',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                const Text(
                  'This will help personalize your experience.',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 28),

                // Interactive Dynamic Initial Avatar + Image Picker Button
                Center(
                  child: GestureDetector(
                    onTap: _showImageSourcePicker,
                    child: Stack(
                      children: [
                        Container(
                          width: 90,
                          height: 90,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: AppColors.logoGradient,
                          ),
                          child: _selectedAvatarAsset != null
                              ? ClipOval(
                                  child: Image.asset(
                                    _selectedAvatarAsset!,
                                    fit: BoxFit.cover,
                                  ),
                                )
                              : Center(
                                  child: Text(
                                    _firstInitial,
                                    style: const TextStyle(
                                      fontSize: 34,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(
                              color: AppColors.primaryBlue,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.camera_alt,
                              size: 16,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                const Text(
                  'Your Name',
                  style:
                      TextStyle(color: AppColors.textSecondary, fontSize: 13),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _nameCtrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    hintText: 'Enter your name',
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Preferred Language',
                  style:
                      TextStyle(color: AppColors.textSecondary, fontSize: 13),
                ),
                const SizedBox(height: 8),
                _dropdownField(
                  _language,
                  [
                    'Arabic',
                    'Chinese',
                    'English',
                    'French',
                    'German',
                    'Hindi',
                    'Spanish',
                    'Urdu'
                  ],
                  (v) => setState(() => _language = v ?? _language),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Voice',
                  style:
                      TextStyle(color: AppColors.textSecondary, fontSize: 13),
                ),
                const SizedBox(height: 8),
                _dropdownField(
                  _voice,
                  ['Nexa (Female)', 'Nexa (Male)', 'Default'],
                  (v) => setState(() => _voice = v ?? _voice),
                ),
                const SizedBox(height: 32),
                GradientButton(
                  label: 'Continue',
                  onPressed: () {
                    final enteredName = _nameCtrl.text.trim();
                    if (enteredName.isNotEmpty) {
                      CurrentUser.setUser(enteredName, CurrentUser.email.value);
                    }
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const DashboardScreen()),
                      (route) => false,
                    );
                  },
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
