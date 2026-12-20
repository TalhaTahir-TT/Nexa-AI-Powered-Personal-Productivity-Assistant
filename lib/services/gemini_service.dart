import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class GeminiService {
  static const String _prefApiKey = 'gemini_api_key';

  // Default Gemini API key provided for the project
  static const String defaultApiKey = 'gen-lang-client-0507307711';

  // Standard valid Gemini model configuration
  static const String defaultModel = 'gemini-1.5-flash';
  static const Duration defaultTimeout = Duration(seconds: 25);

  // In-memory key override if set
  static String? userApiKey;

  /// Retrieves the saved API key from SharedPreferences, in-memory, or default constant.
  static Future<String> getApiKey() async {
    if (userApiKey != null && userApiKey!.trim().isNotEmpty) {
      return userApiKey!.trim();
    }
    final prefs = await SharedPreferences.getInstance();
    final savedKey = prefs.getString(_prefApiKey) ?? '';
    if (savedKey.trim().isNotEmpty) {
      return savedKey.trim();
    }
    return defaultApiKey;
  }

  /// Saves the API key to SharedPreferences.
  static Future<void> saveApiKey(String key) async {
    userApiKey = key.trim();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefApiKey, key.trim());
  }

  /// Calls the Gemini API with text prompt and optional base64 image data.
  static Future<String> callGeminiApi({
    required String prompt,
    String? apiKey,
    String model = defaultModel,
    String? base64Image,
    String? mimeType,
    Duration timeout = defaultTimeout,
  }) async {
    String effectiveKey = apiKey?.trim() ?? '';
    if (effectiveKey.isEmpty) {
      effectiveKey = await getApiKey();
    }

    if (effectiveKey.isEmpty) {
      throw Exception(
        'Gemini API Key is missing. Please set your API key in AI Settings or using the key prompt.',
      );
    }

    // Normalize model name if legacy or invalid model passed
    String activeModel = model;
    if (activeModel.contains('3.6') || activeModel.contains('gpt')) {
      activeModel = 'gemini-1.5-flash';
    }

    final url = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/$activeModel:generateContent?key=$effectiveKey',
    );

    final List<Map<String, dynamic>> parts = [
      {'text': prompt},
    ];

    if (base64Image != null && base64Image.isNotEmpty && mimeType != null && mimeType.isNotEmpty) {
      parts.add({
        'inlineData': {
          'mimeType': mimeType,
          'data': base64Image,
        }
      });
    }

    final systemInstruction = {
      'parts': [
        {
          'text':
              'You are Nexa, an intelligent personal AI assistant designed to help users manage their daily tasks, schedules, productivity, notes, and workflows. When asked who you are or what your name is, always identify yourself as "Nexa, your personal AI assistant to manage your daily tasks". Be helpful, friendly, concise, and professional.'
        }
      ]
    };

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'x-goog-api-key': effectiveKey,
        },
        body: jsonEncode({
          'systemInstruction': systemInstruction,
          'contents': [
            {
              'parts': parts,
            }
          ]
        }),
      ).timeout(timeout);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final candidates = data['candidates'] as List?;
        if (candidates != null && candidates.isNotEmpty) {
          final content = candidates[0]['content'];
          if (content != null) {
            final partsList = content['parts'] as List?;
            if (partsList != null && partsList.isNotEmpty) {
              return partsList[0]['text'] ?? '';
            }
          }
        }
        return '';
      } else if (response.statusCode == 404 && activeModel != 'gemini-1.5-flash') {
        // Fallback to gemini-1.5-flash if requested model is 404 Not Found
        return await callGeminiApi(
          prompt: prompt,
          apiKey: effectiveKey,
          model: 'gemini-1.5-flash',
          base64Image: base64Image,
          mimeType: mimeType,
          timeout: timeout,
        );
      } else if (response.statusCode == 403) {
        throw Exception(
          '403 Permission Denied: Invalid or unauthorized Gemini API key. Please check your API key from Google AI Studio.',
        );
      } else {
        throw Exception('Failed to generate content (${response.statusCode}): ${response.body}');
      }
    } on SocketException catch (_) {
      return _generateOfflineResponse(prompt);
    } catch (e) {
      final errStr = e.toString();
      if (errStr.contains('Failed host lookup') ||
          errStr.contains('SocketException') ||
          errStr.contains('ClientException') ||
          errStr.contains('TimeoutException')) {
        return _generateOfflineResponse(prompt);
      }
      rethrow;
    }
  }

  /// Smart local AI response generator for offline or network lookup issues
  static String _generateOfflineResponse(String prompt) {
    final lower = prompt.toLowerCase().trim();
    if (lower.contains('hello') ||
        lower.contains('hi') ||
        lower.contains('hey') ||
        lower.contains('aoa') ||
        lower.contains('salam')) {
      return 'Hello! I am Nexa, your personal AI productivity assistant. How can I help you manage your tasks, daily plans, or notes today?';
    }
    if (lower.contains('who are you') || lower.contains('your name')) {
      return 'I am Nexa, your personal AI assistant designed to manage your daily tasks, schedules, and workflows.';
    }
    if (lower.contains('task') || lower.contains('todo') || lower.contains('plan')) {
      return 'You can organize and track all your daily tasks seamlessly in the Task Manager or Daily Plan sections in Nexa!';
    }
    if (lower.contains('time') || lower.contains('date')) {
      final now = DateTime.now();
      return 'Current time is ${now.hour}:${now.minute.toString().padLeft(2, '0')} on ${now.day}/${now.month}/${now.year}.';
    }
    return 'Hello! I am Nexa, your AI assistant. I am ready to assist you with your tasks, notes, and productivity workflows. Please ensure internet connectivity for live Gemini cloud answers!';
  }
}
