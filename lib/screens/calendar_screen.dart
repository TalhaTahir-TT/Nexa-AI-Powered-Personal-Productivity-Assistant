import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/app_bottom_nav.dart';
import '../utils/activity_logger.dart';

class CalendarEvent {
  final String id;
  final DateTime date; // Year, Month, Day
  final String time;
  final String title;
  final String tag;
  final Color tagColor;

  CalendarEvent({
    required this.id,
    required this.date,
    required this.time,
    required this.title,
    required this.tag,
    required this.tagColor,
  });
}

class CalendarStore {
  static final List<CalendarEvent> events = [];

  static void addEvent(CalendarEvent event) {
    events.add(event);
  }

  static void deleteEvent(String id) {
    events.removeWhere((e) => e.id == id);
  }
}

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late DateTime _selectedDate;
  late DateTime _displayedMonth;

  static const _weekDays = ['Su', 'Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa'];
  static const _monthNames = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December'
  ];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day);
    _displayedMonth = DateTime(now.year, now.month, 1);
  }

  void _previousMonth() {
    setState(() {
      _displayedMonth = DateTime(_displayedMonth.year, _displayedMonth.month - 1, 1);
    });
  }

  void _nextMonth() {
    setState(() {
      _displayedMonth = DateTime(_displayedMonth.year, _displayedMonth.month + 1, 1);
    });
  }

  void _showMonthYearPicker() async {
    int selectedYear = _displayedMonth.year;
    int selectedMonth = _displayedMonth.month;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setPickerState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Select Month & Year',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<int>(
                          initialValue: selectedMonth,
                          dropdownColor: Colors.white,
                          style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w500),
                          iconEnabledColor: Colors.black,
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
                          ),
                          items: List.generate(12, (i) {
                            return DropdownMenuItem(
                              value: i + 1,
                              child: Text(_monthNames[i], style: const TextStyle(color: Colors.black)),
                            );
                          }),
                          onChanged: (v) => setPickerState(() => selectedMonth = v ?? selectedMonth),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<int>(
                          initialValue: selectedYear,
                          dropdownColor: Colors.white,
                          style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w500),
                          iconEnabledColor: Colors.black,
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
                          ),
                          items: List.generate(101, (i) {
                            int y = 2000 + i;
                            return DropdownMenuItem(
                              value: y,
                              child: Text('$y', style: const TextStyle(color: Colors.black)),
                            );
                          }),
                          onChanged: (v) => setPickerState(() => selectedYear = v ?? selectedYear),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _displayedMonth = DateTime(selectedYear, selectedMonth, 1);
                          _selectedDate = DateTime(selectedYear, selectedMonth, 1);
                        });
                        Navigator.of(context).pop();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryBlue,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text('Go to Date', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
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

  void _addEventDialog() {
    final titleCtrl = TextEditingController();
    final timeCtrl = TextEditingController(text: '10:00 AM');
    String selectedTag = 'Work';
    Color selectedColor = AppColors.primaryBlue;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
                left: 20,
                right: 20,
                top: 16,
              ),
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
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.primaryBlue.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.event_available_rounded, color: AppColors.primaryBlue, size: 20),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Add Event for ${_monthNames[_selectedDate.month - 1]} ${_selectedDate.day}, ${_selectedDate.year}',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text('Event Title', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: titleCtrl,
                    style: const TextStyle(color: Colors.white, fontSize: 13.5),
                    decoration: const InputDecoration(
                      hintText: 'e.g. Team Meeting, Doctor Visit...',
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text('Time', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: timeCtrl,
                    style: const TextStyle(color: Colors.white, fontSize: 13.5),
                    decoration: const InputDecoration(
                      hintText: 'e.g. 10:00 AM, 02:30 PM',
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text('Category / Tag', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      _tagOption('Work', AppColors.primaryBlue, selectedTag == 'Work', () {
                        setModalState(() {
                          selectedTag = 'Work';
                          selectedColor = AppColors.primaryBlue;
                        });
                      }),
                      const SizedBox(width: 8),
                      _tagOption('Study', AppColors.accentPurple, selectedTag == 'Study', () {
                        setModalState(() {
                          selectedTag = 'Study';
                          selectedColor = AppColors.accentPurple;
                        });
                      }),
                      const SizedBox(width: 8),
                      _tagOption('Personal', AppColors.success, selectedTag == 'Personal', () {
                        setModalState(() {
                          selectedTag = 'Personal';
                          selectedColor = AppColors.success;
                        });
                      }),
                    ],
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: ElevatedButton(
                      onPressed: () {
                        final title = titleCtrl.text.trim();
                        if (title.isEmpty) return;

                        final newEvent = CalendarEvent(
                          id: DateTime.now().millisecondsSinceEpoch.toString(),
                          date: DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day),
                          time: timeCtrl.text.trim().isEmpty ? '10:00 AM' : timeCtrl.text.trim(),
                          title: title,
                          tag: selectedTag,
                          tagColor: selectedColor,
                        );

                        setState(() {
                          CalendarStore.addEvent(newEvent);
                        });

                        ActivityLogger.log(
                          title: 'Scheduled "$title" for ${_monthNames[_selectedDate.month - 1]} ${_selectedDate.day}, ${_selectedDate.year}',
                          icon: Icons.calendar_month_rounded,
                          color: selectedColor,
                        );

                        Navigator.of(sheetContext).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            duration: const Duration(seconds: 3),
                            content: Text('Event "$title" added successfully!'),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryBlue,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Add Event', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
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

  Widget _tagOption(String label, Color color, bool selected, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? color.withValues(alpha: 0.25) : AppColors.card,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: selected ? color : AppColors.divider),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: selected ? color : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  void _deleteEvent(CalendarEvent event) {
    setState(() {
      CalendarStore.deleteEvent(event.id);
    });
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        duration: Duration(seconds: 3),
        content: Text('Event deleted'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final year = _displayedMonth.year;
    final month = _displayedMonth.month;
    final firstDayWeekday = DateTime(year, month, 1).weekday % 7; // Sunday = 0, Monday = 1...
    final daysInMonth = DateTime(year, month + 1, 0).day;

    final dayEvents = CalendarStore.events.where((e) =>
        e.date.year == _selectedDate.year &&
        e.date.month == _selectedDate.month &&
        e.date.day == _selectedDate.day).toList();

    return Scaffold(
      appBar: const SubScreenTopBar(title: 'Calendar & Events'),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primaryBlue,
        onPressed: _addEventDialog,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('Add Event', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: WallpaperBackground(
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Calendar Card with Month/Year Navigation
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.divider),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.chevron_left_rounded, color: Colors.white),
                            onPressed: _previousMonth,
                          ),
                          Expanded(
                            child: GestureDetector(
                              onTap: _showMonthYearPicker,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    '${_monthNames[month - 1]} $year',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: Colors.white),
                                  ),
                                  const SizedBox(width: 4),
                                  const Icon(Icons.arrow_drop_down_rounded, color: AppColors.primaryBlue),
                                ],
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.chevron_right_rounded, color: Colors.white),
                            onPressed: _nextMonth,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: _weekDays
                            .map((d) => Expanded(
                                  child: Center(
                                    child: Text(
                                      d,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                ))
                            .toList(),
                      ),
                      const SizedBox(height: 8),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: firstDayWeekday + daysInMonth,
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 7,
                          mainAxisSpacing: 6,
                          crossAxisSpacing: 6,
                        ),
                        itemBuilder: (context, i) {
                          if (i < firstDayWeekday) return const SizedBox.shrink();
                          final day = i - firstDayWeekday + 1;
                          final isSelected = day == _selectedDate.day &&
                              month == _selectedDate.month &&
                              year == _selectedDate.year;
                          final hasEvents = CalendarStore.events.any((e) =>
                              e.date.year == year &&
                              e.date.month == month &&
                              e.date.day == day);

                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedDate = DateTime(year, month, day);
                              });
                            },
                            child: Container(
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.primaryBlue
                                    : hasEvents
                                        ? AppColors.surfaceLight
                                        : Colors.transparent,
                                shape: BoxShape.circle,
                                border: hasEvents && !isSelected
                                    ? Border.all(color: AppColors.primaryBlue.withValues(alpha: 0.5))
                                    : null,
                              ),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  Text(
                                    '$day',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: isSelected || hasEvents ? FontWeight.w700 : FontWeight.normal,
                                      color: isSelected ? Colors.white : Colors.white70,
                                    ),
                                  ),
                                  if (hasEvents && !isSelected)
                                    Positioned(
                                      bottom: 4,
                                      child: Container(
                                        width: 4,
                                        height: 4,
                                        decoration: const BoxDecoration(
                                          color: AppColors.primaryBlue,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Selected Day Header
                Row(
                  children: [
                    Text(
                      'Events on ${_monthNames[_selectedDate.month - 1]} ${_selectedDate.day}, ${_selectedDate.year}',
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5, color: Colors.white),
                    ),
                    const Spacer(),
                    Text(
                      '${dayEvents.length} event${dayEvents.length == 1 ? '' : 's'}',
                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Events List
                dayEvents.isEmpty
                    ? Container(
                        padding: const EdgeInsets.symmetric(vertical: 30),
                        alignment: Alignment.center,
                        child: const Column(
                          children: [
                            Icon(Icons.event_busy_rounded, size: 36, color: AppColors.textSecondary),
                            SizedBox(height: 10),
                            Text(
                              'No events scheduled for this day',
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Tap "Add Event" below to schedule an event.',
                              style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      )
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: dayEvents.map((e) => Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.card,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: AppColors.divider),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 4,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color: e.tagColor,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    e.time,
                                    style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          e.title,
                                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Colors.white),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          e.tag,
                                          style: TextStyle(fontSize: 10, color: e.tagColor, fontWeight: FontWeight.bold),
                                        ),
                                      ],
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () => _deleteEvent(e),
                                    child: const Padding(
                                      padding: EdgeInsets.all(4),
                                      child: Icon(Icons.delete_outline_rounded, size: 18, color: Color(0xFFEF4444)),
                                    ),
                                  ),
                                ],
                              ),
                            )).toList(),
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
