import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../theme/app_theme.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/settings_widgets.dart';

class VoiceSpeechScreen extends StatefulWidget {
  const VoiceSpeechScreen({super.key});
  @override
  State<VoiceSpeechScreen> createState() => _VoiceSpeechScreenState();
}

class _VoiceSpeechScreenState extends State<VoiceSpeechScreen> {
  bool voiceActivation = true;
  bool pushToTalk = false;
  String selectedLanguage = 'English (US)';
  String selectedVoice = 'Nexa (Female)';
  double speechRate = 0.5;
  double speechPitch = 0.5;

  final List<String> languages = [
    'English (US)',
    'English (UK)',
    'Spanish',
    'French',
    'German',
    'Hindi',
    'Urdu',
  ];

  final List<String> voices = [
    'Nexa (Female)',
    'Nexa (Male)',
    'Default',
  ];

  void _showLanguagePicker() {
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
              const Text(
                'Select Voice Language',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.black),
              ),
              const SizedBox(height: 12),
              ...languages.map((lang) {
                final isSelected = lang == selectedLanguage;
                return ListTile(
                  title: Text(lang, style: const TextStyle(fontSize: 14, color: Colors.black, fontWeight: FontWeight.w500)),
                  trailing: Icon(
                    isSelected ? Icons.radio_button_checked_rounded : Icons.radio_button_unchecked_rounded,
                    color: isSelected ? AppColors.primaryBlue : Colors.black45,
                  ),
                  onTap: () {
                    setState(() => selectedLanguage = lang);
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Voice language set to $lang')),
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

  void _showVoicePicker() {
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
              const Text(
                'Select Assistant Voice',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.black),
              ),
              const SizedBox(height: 12),
              ...voices.map((v) {
                final isSelected = v == selectedVoice;
                return ListTile(
                  title: Text(v, style: const TextStyle(fontSize: 14, color: Colors.black, fontWeight: FontWeight.w500)),
                  trailing: Icon(
                    isSelected ? Icons.radio_button_checked_rounded : Icons.radio_button_unchecked_rounded,
                    color: isSelected ? AppColors.primaryBlue : Colors.black45,
                  ),
                  onTap: () {
                    setState(() => selectedVoice = v);
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Voice persona set to $v')),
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

  String _getRateLabel(double rate) {
    if (rate < 0.3) return 'Very Slow';
    if (rate < 0.45) return 'Slow';
    if (rate < 0.6) return 'Normal';
    if (rate < 0.8) return 'Fast';
    return 'Very Fast';
  }

  String _getPitchLabel(double pitch) {
    if (pitch < 0.3) return 'Very Low';
    if (pitch < 0.45) return 'Low';
    if (pitch < 0.6) return 'Normal';
    if (pitch < 0.8) return 'High';
    return 'Very High';
  }

  void _testVoiceSample() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return _VoiceTestModal(
          selectedVoice: selectedVoice,
          selectedLanguage: selectedLanguage,
          speechRate: speechRate,
          speechPitch: speechPitch,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const SubScreenTopBar(title: 'Voice & Speech'),
      body: WallpaperBackground(
        child: SafeArea(
          top: false,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.primaryBlue.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.primaryBlue.withValues(alpha: 0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionLabel('Voice Assistant'),
                    const Text(
                      'Choose how Nexa listens and speaks',
                      style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 14),
                    SettingsListRow(
                      icon: Icons.mic_none_rounded,
                      title: 'Voice Activation',
                      subtitle: "Say 'Hey Nexa' to start",
                      trailing: Switch(
                        value: voiceActivation,
                        onChanged: (v) {
                          setState(() => voiceActivation = v);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                  v ? 'Voice Activation enabled ("Hey Nexa")' : 'Voice Activation disabled'),
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        },
                        activeThumbColor: AppColors.primaryBlue,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SettingsListRow(
                      icon: Icons.record_voice_over_outlined,
                      title: 'Push to Talk',
                      subtitle: 'Hold mic button to speak',
                      trailing: Switch(
                        value: pushToTalk,
                        onChanged: (v) {
                          setState(() => pushToTalk = v);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                  v ? 'Push to Talk enabled (Hold orb)' : 'Push to Talk disabled'),
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        },
                        activeThumbColor: AppColors.primaryBlue,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SettingsListRow(
                      icon: Icons.translate_rounded,
                      title: 'Voice Language',
                      subtitle: selectedLanguage,
                      onTap: _showLanguagePicker,
                    ),
                    const SizedBox(height: 10),
                    SettingsListRow(
                      icon: Icons.graphic_eq_rounded,
                      title: 'Voice',
                      subtitle: selectedVoice,
                      onTap: _showVoicePicker,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              const SectionLabel('Speech Settings'),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.speed_rounded, color: AppColors.primaryBlue, size: 18),
                        const SizedBox(width: 10),
                        const Expanded(child: Text('Speech Rate', style: TextStyle(fontSize: 13))),
                        Text(_getRateLabel(speechRate),
                            style: const TextStyle(fontSize: 11, color: AppColors.primaryBlue, fontWeight: FontWeight.w600)),
                      ],
                    ),
                    Slider(
                      value: speechRate,
                      onChanged: (v) => setState(() => speechRate = v),
                      activeColor: AppColors.primaryBlue,
                      inactiveColor: AppColors.surfaceLight,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.multitrack_audio_rounded, color: AppColors.primaryBlue, size: 18),
                        const SizedBox(width: 10),
                        const Expanded(child: Text('Speech Pitch', style: TextStyle(fontSize: 13))),
                        Text(_getPitchLabel(speechPitch),
                            style: const TextStyle(fontSize: 11, color: AppColors.primaryBlue, fontWeight: FontWeight.w600)),
                      ],
                    ),
                    Slider(
                      value: speechPitch,
                      onChanged: (v) => setState(() => speechPitch = v),
                      activeColor: AppColors.primaryBlue,
                      inactiveColor: AppColors.surfaceLight,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              SettingsListRow(
                icon: Icons.play_circle_fill_rounded,
                title: 'Test Voice',
                subtitle: 'Nexa will say a sample message',
                trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
                onTap: _testVoiceSample,
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 4),
    );
  }
}

/// Immersive Audio Waveform Player Modal adapted to selected voice persona
class _VoiceTestModal extends StatefulWidget {
  final String selectedVoice;
  final String selectedLanguage;
  final double speechRate;
  final double speechPitch;

  const _VoiceTestModal({
    required this.selectedVoice,
    required this.selectedLanguage,
    required this.speechRate,
    required this.speechPitch,
  });

  @override
  State<_VoiceTestModal> createState() => _VoiceTestModalState();
}

class _VoiceTestModalState extends State<_VoiceTestModal> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  bool isPlaying = true;
  late FlutterTts _flutterTts;

  @override
  void initState() {
    super.initState();
    final int animDuration = (1200 - (widget.speechRate * 600)).toInt();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: animDuration),
    )..repeat(reverse: true);

    _initTts();
  }

  Future<void> _initTts() async {
    _flutterTts = FlutterTts();

    String langCode = "en-US";
    if (widget.selectedLanguage.contains("UK")) {
      langCode = "en-GB";
    } else if (widget.selectedLanguage.contains("Spanish")) {
      langCode = "es-ES";
    } else if (widget.selectedLanguage.contains("French")) {
      langCode = "fr-FR";
    } else if (widget.selectedLanguage.contains("German")) {
      langCode = "de-DE";
    } else if (widget.selectedLanguage.contains("Hindi")) {
      langCode = "hi-IN";
    } else if (widget.selectedLanguage.contains("Urdu")) {
      langCode = "ur-PK";
    }

    await _flutterTts.setLanguage(langCode);

    // Try to set specific native male or female voice engine if available
    try {
      final List<dynamic>? voicesList = await _flutterTts.getVoices;
      if (voicesList != null) {
        final langPrefix = langCode.split('-')[0].toLowerCase();
        for (var voiceMap in voicesList) {
          if (voiceMap is Map) {
            final name = voiceMap['name'].toString().toLowerCase();
            final locale = voiceMap['locale'].toString().toLowerCase();
            if (locale.contains(langPrefix)) {
              if (widget.selectedVoice == 'Nexa (Female)' &&
                  (name.contains('female') || name.contains('woman') || name.contains('-a') || name.contains('zira'))) {
                await _flutterTts.setVoice({"name": voiceMap['name'].toString(), "locale": voiceMap['locale'].toString()});
                break;
              } else if (widget.selectedVoice == 'Nexa (Male)' &&
                  (name.contains('male') || name.contains('man') || name.contains('-b') || name.contains('david'))) {
                await _flutterTts.setVoice({"name": voiceMap['name'].toString(), "locale": voiceMap['locale'].toString()});
                break;
              }
            }
          }
        }
      }
    } catch (_) {}

    // Apply specific pitch and rate modifiers for each voice persona
    double targetRate = widget.speechRate;
    double targetPitch = 1.0;

    switch (widget.selectedVoice) {
      case 'Nexa (Female)':
        targetPitch = 1.25 + (widget.speechPitch * 0.2);
        targetRate = widget.speechRate;
        break;
      case 'Nexa (Male)':
        targetPitch = 0.70 + (widget.speechPitch * 0.2);
        targetRate = widget.speechRate;
        break;
      case 'Default':
      default:
        targetPitch = 1.0 + (widget.speechPitch * 0.2);
        targetRate = widget.speechRate;
        break;
    }

    await _flutterTts.setSpeechRate(targetRate);
    await _flutterTts.setPitch(targetPitch);

    _flutterTts.setCompletionHandler(() {
      if (mounted) {
        setState(() => isPlaying = false);
        _controller.stop();
      }
    });

    _speakIntro();
  }

  Future<void> _speakIntro() async {
    final introText = _getPersonaIntro(widget.selectedVoice, widget.selectedLanguage);
    await _flutterTts.speak(introText);
  }

  @override
  void dispose() {
    _flutterTts.stop();
    _controller.dispose();
    super.dispose();
  }

  String _getPersonaIntro(String voice, String language) {
    if (language.contains("Hindi")) {
      switch (voice) {
        case 'Nexa (Female)':
          return 'नमस्ते! मैं नेक्सा हूँ, आपकी एआई सहायक। मैं आपके कार्यों, नोट्स और दिनचर्या को प्रबंधित करने में मदद कर सकती हूँ।';
        case 'Nexa (Male)':
          return 'नमस्ते! मैं नेक्सा हूँ, आपका एआई असिस्टेंट। मैं आपके कार्यों को प्रबंधित करने और उत्पादकता बढ़ाने में आपकी मदद करूँगा।';
        case 'Default':
        default:
          return 'नमस्ते! मैं नेक्सा हूँ, आपका एआई असिस्टेंट। आज मैं आपकी क्या मदद कर सकता हूँ?';
      }
    } else if (language.contains("Urdu")) {
      switch (voice) {
        case 'Nexa (Female)':
          return 'سلام! میں نیکسا ہوں، آپ کی AI اسسٹنٹ۔ میں آپ کے تمام کام اور نوٹس سنبھالنے میں آپ کی مدد کر سکتی ہوں۔';
        case 'Nexa (Male)':
          return 'سلام! میں نیکسا ہوں، آپ کا AI اسسٹنٹ۔ میں آپ کے روزمرہ کاموں کو آسان اور منظم بنانے میں مدد کروں گا۔';
        case 'Default':
        default:
          return 'سلام! میں نیکسا ہوں، آپ کا AI اسسٹنٹ۔ بتائیے آج میں آپ کی کیا مدد کر سکتا ہوں؟';
      }
    } else if (language.contains("Spanish")) {
      switch (voice) {
        case 'Nexa (Female)':
          return '¡Hola! Soy Nexa, tu asistente de inteligencia artificial. Estoy lista para ayudarte con tus tareas y organización diaria.';
        case 'Nexa (Male)':
          return '¡Hola! Soy Nexa, tu asistente ejecutivo de IA. Te ayudaré a gestionar tu flujo de trabajo y productividad.';
        case 'Default':
        default:
          return '¡Hola! Soy Nexa, tu asistente virtual. ¿En qué te puedo ayudar hoy?';
      }
    } else if (language.contains("French")) {
      switch (voice) {
        case 'Nexa (Female)':
          return 'Bonjour ! Je suis Nexa, votre assistante virtuelle. Je suis là pour vous aider à gérer vos tâches et votre journée.';
        case 'Nexa (Male)':
          return 'Bonjour ! Je suis Nexa, votre assistant IA. Je suis prêt à optimiser votre productivité et vos rendez-vous.';
        case 'Default':
        default:
          return 'Bonjour ! Je suis Nexa, votre assistant IA. Comment puis-je vous aider aujourd\'hui ?';
      }
    } else if (language.contains("German")) {
      switch (voice) {
        case 'Nexa (Female)':
          return 'Hallo! Ich bin Nexa, deine KI-Produktivitätsassistentin. Ich helfe dir gerne bei deinen Aufgaben und Notizen.';
        case 'Nexa (Male)':
          return 'Hallo! Ich bin Nexa, dein KI-Assistent. Ich unterstütze dich bei der Organisation deines Arbeitsablaufs.';
        case 'Default':
        default:
          return 'Hallo! Ich bin Nexa, dein KI-Assistent. Wie kann ich dir heute helfen?';
      }
    } else if (language.contains("UK")) {
      switch (voice) {
        case 'Nexa (Female)':
          return 'Hello! I am Nexa, your personal AI productivity assistant. I shall help you manage your tasks and daily workflow.';
        case 'Nexa (Male)':
          return 'Hello there! I am Nexa, your executive AI assistant. Ready to assist with your daily tasks and workflow.';
        case 'Default':
        default:
          return 'Hello! I am Nexa, your AI assistant. Ready to help you get things done.';
      }
    } else {
      switch (voice) {
        case 'Nexa (Female)':
          return 'Hello! I am Nexa, your personal AI productivity assistant. I can help you manage tasks, write notes, schedule calendar events, and handle daily workflows.';
        case 'Nexa (Male)':
          return 'Hello! I am Nexa, your executive AI assistant. I will assist you in streamlining tasks, schedule events, and boost productivity.';
        case 'Default':
        default:
          return 'Hello! I am Nexa, your AI assistant. I am here to help you manage tasks, notes, calendar, and get things done.';
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final introText = _getPersonaIntro(widget.selectedVoice, widget.selectedLanguage);
    final ratePct = (widget.speechRate * 100).toInt();
    final pitchPct = (widget.speechPitch * 100).toInt();

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        left: 24,
        right: 24,
        top: 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.divider,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),
          // Glowing Speaker / Orb Icon
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.logoGradient,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryBlue.withValues(alpha: 0.5),
                  blurRadius: 24,
                  spreadRadius: 4,
                ),
              ],
            ),
            child: const Icon(Icons.volume_up_rounded, color: Colors.white, size: 34),
          ),
          const SizedBox(height: 16),
          Text(
            widget.selectedVoice,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            'Language: ${widget.selectedLanguage} • Rate: $ratePct% • Pitch: $pitchPct%',
            style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 20),
          // Animated Audio Waveform Equalizer Bars
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(7, (i) {
                  final heightFactor = isPlaying ? ((i % 2 == 0 ? _controller.value : (1 - _controller.value)) * (24 + widget.speechRate * 16) + 10) : 8.0;
                  return Container(
                    width: 6,
                    height: heightFactor,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primaryBlue,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  );
                }),
              );
            },
          ),
          const SizedBox(height: 20),
          // Persona Intro Voice Message Box
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.primaryBlue.withValues(alpha: 0.3)),
            ),
            child: Text(
              '"$introText"',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13.5,
                fontStyle: FontStyle.italic,
                color: Colors.white,
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () async {
                    setState(() => isPlaying = !isPlaying);
                    if (isPlaying) {
                      _controller.repeat(reverse: true);
                      await _speakIntro();
                    } else {
                      _controller.stop();
                      await _flutterTts.stop();
                    }
                  },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    side: const BorderSide(color: AppColors.primaryBlue),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: Text(isPlaying ? 'Pause' : 'Play again', style: const TextStyle(color: Colors.white)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GradientButton(
                  label: 'Done',
                  height: 48,
                  onPressed: () async {
                    await _flutterTts.stop();
                    if (context.mounted) Navigator.pop(context);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}
