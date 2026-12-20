import 'package:flutter/material.dart';

class UserActivity {
  final String title;
  final String time;
  final IconData icon;
  final Color color;

  UserActivity({
    required this.title,
    required this.time,
    required this.icon,
    required this.color,
  });
}

class ActivityLogger {
  static final List<UserActivity> activities = [];

  static void log({
    required String title,
    required IconData icon,
    required Color color,
  }) {
    activities.insert(
      0,
      UserActivity(
        title: title,
        time: 'Just now',
        icon: icon,
        color: color,
      ),
    );
    if (activities.length > 10) {
      activities.removeLast();
    }
  }
}
