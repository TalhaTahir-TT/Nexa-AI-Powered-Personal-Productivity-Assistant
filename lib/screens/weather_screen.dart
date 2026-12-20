import 'package:flutter/material.dart';
import '../services/weather_service.dart';
import '../widgets/app_bottom_nav.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  @override
  void initState() {
    super.initState();
    WeatherService.fetchWeather();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const SubScreenTopBar(title: 'Weather Live API'),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1E88E5), Color(0xFF1565C0), Color(0xFF0D47A1)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          top: false,
          child: ValueListenableBuilder<WeatherData?>(
            valueListenable: WeatherService.current,
            builder: (context, data, _) {
              final weather = data ?? WeatherService.fetchWeather() as dynamic;
              final loc = weather?.location ?? 'Islamabad, Pakistan';
              final dateStr = weather?.dateStr ?? 'Friday, 11 Dec 2026';
              final timeStr = weather?.timeStr ?? '4:32:40 PM';
              final temp = weather?.temp ?? 28;
              final condition = weather?.condition ?? 'Partly Cloudy';
              final high = weather?.high ?? 32;
              final low = weather?.low ?? 19;
              final feelsLike = weather?.feelsLike ?? 30;
              final humidity = weather?.humidity ?? 62;
              final windKm = weather?.windKm ?? 12;
              final visibility = weather?.visibility ?? '10 km';
              final pressure = weather?.pressure ?? 1012;
              final sunrise = weather?.sunrise ?? '6:24 AM';
              final sunset = weather?.sunset ?? '5:32 PM';
              final List<Map<String, dynamic>> hourly = weather?.hourly ?? [];

              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Location & Live API Badge
                    Row(
                      children: [
                        const Icon(Icons.location_on_rounded, color: Colors.white, size: 22),
                        const SizedBox(width: 6),
                        Text(
                          loc,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.4)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 7,
                                height: 7,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF22C55E),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Text(
                                'Live API',
                                style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$dateStr • $timeStr',
                      style: const TextStyle(fontSize: 12.5, color: Colors.white70),
                    ),
                    const SizedBox(height: 20),

                    // Top Weather Main Card + Details Grid Card
                    LayoutBuilder(
                      builder: (context, constraints) {
                        if (constraints.maxWidth > 650) {
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(flex: 5, child: _buildMainTempSection(temp, condition, high, low)),
                              const SizedBox(width: 16),
                              Expanded(
                                flex: 7,
                                child: _buildDetailsGridCard(feelsLike, humidity, windKm, visibility, pressure, sunrise, sunset),
                              ),
                            ],
                          );
                        }
                        return Column(
                          children: [
                            _buildMainTempSection(temp, condition, high, low),
                            const SizedBox(height: 16),
                            _buildDetailsGridCard(feelsLike, humidity, windKm, visibility, pressure, sunrise, sunset),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 24),

                    // Today's Hourly Forecast Section
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: const [
                              Icon(Icons.access_time_rounded, color: Colors.white, size: 18),
                              SizedBox(width: 8),
                              Text(
                                "Today's Hourly Forecast (1-Hour Interval)",
                                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          SizedBox(
                            height: 120,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: hourly.length,
                              separatorBuilder: (_, __) => const SizedBox(width: 10),
                              itemBuilder: (context, i) {
                                final item = hourly[i];
                                return Container(
                                  width: 76,
                                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        item['time'] ?? '',
                                        style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: Colors.white70),
                                      ),
                                      const SizedBox(height: 8),
                                      const Icon(Icons.wb_sunny_rounded, color: Color(0xFFF59E0B), size: 24),
                                      const SizedBox(height: 8),
                                      Text(
                                        item['temp'] ?? '',
                                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Colors.white),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildMainTempSection(int temp, String condition, int high, int low) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '$temp',
                      style: const TextStyle(
                        fontSize: 64,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        height: 1.0,
                      ),
                    ),
                    const Text(
                      '°C',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  condition,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.arrow_upward_rounded, color: Color(0xFF22C55E), size: 16),
                    Text(' $high°C', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white)),
                    const Text('   |   ', style: TextStyle(color: Colors.white60)),
                    const Icon(Icons.arrow_downward_rounded, color: Color(0xFF3B82F6), size: 16),
                    Text(' $low°C', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white)),
                  ],
                ),
              ],
            ),
          ),
          const Icon(
            Icons.wb_sunny_rounded,
            color: Color(0xFFF59E0B),
            size: 76,
          ),
        ],
      ),
    );
  }

  Widget _buildDetailsGridCard(
    int feelsLike,
    int humidity,
    int windKm,
    String visibility,
    int pressure,
    String sunrise,
    String sunset,
  ) {
    final details = [
      (Icons.thermostat_rounded, 'Feels Like', '$feelsLike°C'),
      (Icons.water_drop_rounded, 'Humidity', '$humidity%'),
      (Icons.air_rounded, 'Wind', '$windKm km/h'),
      (Icons.visibility_rounded, 'Visibility', visibility),
      (Icons.speed_rounded, 'Pressure', '$pressure hPa'),
      (Icons.wb_twilight_rounded, 'Sunrise', sunrise),
      (Icons.nightlight_round, 'Sunset', sunset),
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
      ),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: details.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 2.2,
        ),
        itemBuilder: (context, i) {
          final item = details[i];
          return Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Icon(item.$1, color: Colors.white, size: 22),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      item.$2,
                      style: const TextStyle(fontSize: 11, color: Colors.white70),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.$3,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Colors.white),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
