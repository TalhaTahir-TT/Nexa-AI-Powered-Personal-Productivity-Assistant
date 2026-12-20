import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class WeatherData {
  final String location;
  final String dateStr;
  final String timeStr;
  final int temp;
  final String condition;
  final int high;
  final int low;
  final int feelsLike;
  final int humidity;
  final int windKm;
  final String visibility;
  final int pressure;
  final String sunrise;
  final String sunset;
  final List<Map<String, dynamic>> hourly;

  WeatherData({
    required this.location,
    required this.dateStr,
    required this.timeStr,
    required this.temp,
    required this.condition,
    required this.high,
    required this.low,
    required this.feelsLike,
    required this.humidity,
    required this.windKm,
    required this.visibility,
    required this.pressure,
    required this.sunrise,
    required this.sunset,
    required this.hourly,
  });
}

class WeatherService {
  static const String apiKey = String.fromEnvironment('WEATHER_API_KEY', defaultValue: '');

  static final ValueNotifier<WeatherData?> current = ValueNotifier<WeatherData?>(null);
  static final ValueNotifier<bool> isLoading = ValueNotifier<bool>(false);

  static String _getWeatherCondition(int code) {
    if (code == 0) return 'Clear Sky';
    if (code == 1 || code == 2 || code == 3) return 'Partly Cloudy';
    if (code >= 45 && code <= 48) return 'Foggy';
    if (code >= 51 && code <= 67) return 'Rainy';
    if (code >= 71 && code <= 77) return 'Snowy';
    if (code >= 80 && code <= 82) return 'Showers';
    if (code >= 95) return 'Thunderstorm';
    return 'Partly Cloudy';
  }

  static Future<WeatherData> fetchWeather() async {
    isLoading.value = true;
    try {
      // 1. Try API key endpoint
      try {
        final url = Uri.parse('https://api.weatherapi.com/v1/forecast.json?key=$apiKey&q=Islamabad&days=1&aqi=no');
        final response = await http.get(url).timeout(const Duration(seconds: 4));
        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          final currentData = data['current'];
          final locationData = data['location'];
          final forecastDay = data['forecast']['forecastday'][0];

          final now = DateTime.now();
          final days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
          final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
          final dateStr = '${days[now.weekday - 1]}, ${now.day} ${months[now.month - 1]} ${now.year}';
          final timeStr = '${now.hour > 12 ? now.hour - 12 : (now.hour == 0 ? 12 : now.hour)}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')} ${now.hour >= 12 ? 'PM' : 'AM'}';

          final List<dynamic> hourlyJson = forecastDay['hour'] ?? [];
          final List<Map<String, dynamic>> hourlyList = [];
          for (final h in hourlyJson) {
            final String time = h['time'] ?? '';
            final hourPart = time.split(' ').length > 1 ? time.split(' ')[1] : time;
            final hourNum = int.tryParse(hourPart.split(':').first) ?? 12;
            final formattedTime = hourNum >= 12
                ? '${hourNum > 12 ? hourNum - 12 : 12}:00 PM'
                : '${hourNum == 0 ? 12 : hourNum}:00 AM';

            hourlyList.add({
              'time': formattedTime,
              'temp': '${(h['temp_c'] as num).round()}°C',
            });
          }

          final result = WeatherData(
            location: '${locationData['name']}, ${locationData['country']}',
            dateStr: dateStr,
            timeStr: timeStr,
            temp: (currentData['temp_c'] as num).round(),
            condition: currentData['condition']['text'] ?? 'Partly Cloudy',
            high: (forecastDay['day']['maxtemp_c'] as num).round(),
            low: (forecastDay['day']['mintemp_c'] as num).round(),
            feelsLike: (currentData['feelslike_c'] as num).round(),
            humidity: (currentData['humidity'] as num).round(),
            windKm: (currentData['wind_kph'] as num).round(),
            visibility: '${(currentData['vis_km'] as num).round()} km',
            pressure: (currentData['pressure_mb'] as num).round(),
            sunrise: forecastDay['astro']['sunrise'] ?? '6:24 AM',
            sunset: forecastDay['astro']['sunset'] ?? '5:32 PM',
            hourly: hourlyList.isNotEmpty ? hourlyList : _defaultHourly(),
          );
          current.value = result;
          isLoading.value = false;
          return result;
        }
      } catch (_) {}

      // 2. Open-Meteo Live API Fallback for Islamabad (Lat: 33.6844, Lon: 73.0479)
      final url = Uri.parse(
        'https://api.open-meteo.com/v1/forecast?latitude=33.6844&longitude=73.0479&current=temperature_2m,relative_humidity_2m,apparent_temperature,is_day,weather_code,surface_pressure,wind_speed_10m&hourly=temperature_2m,weather_code&daily=temperature_2m_max,temperature_2m_min,sunrise,sunset&timezone=Asia%2FKarachi',
      );

      final res = await http.get(url).timeout(const Duration(seconds: 5));
      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        final currentJson = data['current'];
        final dailyJson = data['daily'];
        final hourlyJson = data['hourly'];

        final now = DateTime.now();
        final days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
        final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
        final dateStr = '${days[now.weekday - 1]}, ${now.day} ${months[now.month - 1]} ${now.year}';
        final timeStr = '${now.hour > 12 ? now.hour - 12 : (now.hour == 0 ? 12 : now.hour)}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')} ${now.hour >= 12 ? 'PM' : 'AM'}';

        final List<dynamic> hourlyTimes = hourlyJson['time'] ?? [];
        final List<dynamic> hourlyTemps = hourlyJson['temperature_2m'] ?? [];
        final List<Map<String, dynamic>> hourlyList = [];

        final currentHour = now.hour;
        for (int i = currentHour; i < currentHour + 12 && i < hourlyTimes.length; i++) {
          final String rawTime = hourlyTimes[i].toString();
          final hourNum = int.tryParse(rawTime.split('T').last.split(':').first) ?? i;
          final formattedTime = hourNum >= 12
              ? '${hourNum > 12 ? hourNum - 12 : 12}:00 PM'
              : '${hourNum == 0 ? 12 : hourNum}:00 AM';

          hourlyList.add({
            'time': formattedTime,
            'temp': '${(hourlyTemps[i] as num).round()}°C',
          });
        }

        final sunriseRaw = (dailyJson['sunrise'] as List).first.toString().split('T').last;
        final sunsetRaw = (dailyJson['sunset'] as List).first.toString().split('T').last;

        final result = WeatherData(
          location: 'Islamabad, Pakistan',
          dateStr: dateStr,
          timeStr: timeStr,
          temp: (currentJson['temperature_2m'] as num).round(),
          condition: _getWeatherCondition((currentJson['weather_code'] as num).toInt()),
          high: ((dailyJson['temperature_2m_max'] as List).first as num).round(),
          low: ((dailyJson['temperature_2m_min'] as List).first as num).round(),
          feelsLike: (currentJson['apparent_temperature'] as num).round(),
          humidity: (currentJson['relative_humidity_2m'] as num).round(),
          windKm: (currentJson['wind_speed_10m'] as num).round(),
          visibility: '10 km',
          pressure: (currentJson['surface_pressure'] as num).round(),
          sunrise: sunriseRaw,
          sunset: sunsetRaw,
          hourly: hourlyList.isNotEmpty ? hourlyList : _defaultHourly(),
        );

        current.value = result;
        isLoading.value = false;
        return result;
      }
    } catch (e) {
      debugPrint('Weather fetch error: $e');
    }

    final fallback = _defaultData();
    current.value = fallback;
    isLoading.value = false;
    return fallback;
  }

  static WeatherData _defaultData() {
    final now = DateTime.now();
    final days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final dateStr = '${days[now.weekday - 1]}, ${now.day} ${months[now.month - 1]} ${now.year}';
    final timeStr = '${now.hour > 12 ? now.hour - 12 : (now.hour == 0 ? 12 : now.hour)}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')} ${now.hour >= 12 ? 'PM' : 'AM'}';

    return WeatherData(
      location: 'Islamabad, Pakistan',
      dateStr: dateStr,
      timeStr: timeStr,
      temp: 28,
      condition: 'Partly Cloudy',
      high: 32,
      low: 19,
      feelsLike: 30,
      humidity: 62,
      windKm: 12,
      visibility: '10 km',
      pressure: 1012,
      sunrise: '6:24 AM',
      sunset: '5:32 PM',
      hourly: _defaultHourly(),
    );
  }

  static List<Map<String, dynamic>> _defaultHourly() {
    return [
      {'time': '4:00 PM', 'temp': '29°C'},
      {'time': '5:00 PM', 'temp': '27°C'},
      {'time': '6:00 PM', 'temp': '28°C'},
      {'time': '7:00 PM', 'temp': '29°C'},
      {'time': '8:00 PM', 'temp': '28°C'},
      {'time': '9:00 PM', 'temp': '27°C'},
      {'time': '10:00 PM', 'temp': '29°C'},
      {'time': '11:00 PM', 'temp': '27°C'},
      {'time': '12:00 AM', 'temp': '28°C'},
      {'time': '1:00 AM', 'temp': '29°C'},
      {'time': '2:00 AM', 'temp': '28°C'},
      {'time': '3:00 AM', 'temp': '27°C'},
    ];
  }
}
