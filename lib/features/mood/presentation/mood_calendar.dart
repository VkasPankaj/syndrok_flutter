import 'package:flutter/material.dart';
import 'package:syndrok/core/theme/context_x.dart';
import 'package:syndrok/features/mood/domain/mood_config.dart';
import 'package:syndrok/features/mood/data/mood_entry.dart';

class MoodCalendar extends StatefulWidget {
  final List<MoodEntry> moods;
  final ValueChanged<DateTime>? onDateSelected;

  const MoodCalendar({
    super.key,
    required this.moods,
    this.onDateSelected,
  });

  @override
  State<MoodCalendar> createState() => _MoodCalendarState();
}

class _MoodCalendarState extends State<MoodCalendar> {
  late DateTime _focusedMonth;
  DateTime? _selectedDay;
  
  // Cache for mood lookups - improves performance
  late Map<String, MoodEntry> _moodMap;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _focusedMonth = now;
    _selectedDay = DateTime(now.year, now.month, now.day);
    _buildMoodMap();
    
    // Notify parent about initial selection
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.onDateSelected?.call(_selectedDay!);
    });
  }

  @override
  void didUpdateWidget(MoodCalendar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.moods != widget.moods) {
      _buildMoodMap();
    }
  }

  // Build a map for O(1) lookups instead of O(n) searching
  void _buildMoodMap() {
    _moodMap = {};
    for (final mood in widget.moods) {
      final key = _dateKey(mood.timestamp);
      _moodMap[key] = mood;
    }
  }

  String _dateKey(DateTime date) {
    return '${date.year}-${date.month}-${date.day}';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildHeader(context),
        const SizedBox(height: 12),
        _buildWeekdays(context),
        const SizedBox(height: 8),
        _buildCalendarGrid(context),
      ],
    );
  }

  Widget _buildCalendarGrid(BuildContext context) {
    final daysInMonth = DateUtils.getDaysInMonth(
      _focusedMonth.year,
      _focusedMonth.month,
    );
    final firstDayOfMonth = DateTime(
      _focusedMonth.year,
      _focusedMonth.month,
      1,
    );
    final startWeekday = firstDayOfMonth.weekday % 7; // Sunday = 0
    final totalCells = startWeekday + daysInMonth;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
      ),
      itemCount: totalCells,
      itemBuilder: (context, index) {
        if (index < startWeekday) {
          return const SizedBox.shrink();
        }

        final day = index - startWeekday + 1;
        final date = DateTime(
          _focusedMonth.year,
          _focusedMonth.month,
          day,
        );

        // Use cached map for O(1) lookup
        final mood = _moodMap[_dateKey(date)];
        final isSelected = _isSameDay(date, _selectedDay);
        final isToday = _isSameDay(date, DateTime.now());

        return _CalendarDay(
          key: ValueKey(date),
          day: day,
          mood: mood,
          isSelected: isSelected,
          isToday: isToday,
          onTap: () {
            setState(() => _selectedDay = date);
            widget.onDateSelected?.call(date);
          },
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: _previousMonth,
          tooltip: 'Previous month',
        ),
        Expanded(
          child: InkWell(
            onTap: () => _showMonthYearPicker(context),
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _monthLabel(_focusedMonth),
                    style: context.titleMd,
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.arrow_drop_down,
                    color: context.text.withOpacity(0.6),
                  ),
                ],
              ),
            ),
          ),
        ),
        IconButton(
          icon: const Icon(Icons.chevron_right),
          onPressed: _nextMonth,
          tooltip: 'Next month',
        ),
      ],
    );
  }

  Widget _buildWeekdays(BuildContext context) {
    const labels = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: labels.map((label) {
        return Expanded(
          child: Center(
            child: Text(
              label,
              style: context.caption.copyWith(
                color: context.muted,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  void _previousMonth() {
    setState(() {
      _focusedMonth = DateTime(
        _focusedMonth.year,
        _focusedMonth.month - 1,
      );
    });
  }

  void _nextMonth() {
    setState(() {
      _focusedMonth = DateTime(
        _focusedMonth.year,
        _focusedMonth.month + 1,
      );
    });
  }

  Future<void> _showMonthYearPicker(BuildContext context) async {
    final now = DateTime.now();
    final initialDate = _focusedMonth;
    
    await showDialog<DateTime>(
      context: context,
      builder: (context) => _MonthYearPickerDialog(
        initialDate: initialDate,
        currentDate: now,
        onDateSelected: (date) {
          setState(() {
            _focusedMonth = date;
          });
        },
      ),
    );
  }

  bool _isSameDay(DateTime a, DateTime? b) {
    if (b == null) return false;
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  String _monthLabel(DateTime d) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return '${months[d.month - 1]} ${d.year}';
  }
}

// Optimized calendar day widget
class _CalendarDay extends StatelessWidget {
  final int day;
  final MoodEntry? mood;
  final bool isSelected;
  final bool isToday;
  final VoidCallback onTap;

  const _CalendarDay({
    super.key,
    required this.day,
    required this.mood,
    required this.isSelected,
    required this.isToday,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final moodConfig = mood != null ? getMoodConfig(mood!.mood) : null;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: isSelected
              ? context.primary.withOpacity(0.15)
              : Colors.transparent,
          border: isToday && !isSelected
              ? Border.all(
                  color: context.primary.withOpacity(0.3),
                  width: 1.5,
                )
              : null,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              day.toString(),
              style: context.body.copyWith(
                fontWeight: FontWeight.w600,
                color: isToday ? context.primary : null,
              ),
            ),
            const SizedBox(height: 6),
            if (moodConfig != null)
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: moodConfig.color,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// Month/Year picker dialog
class _MonthYearPickerDialog extends StatefulWidget {
  final DateTime initialDate;
  final DateTime currentDate;
  final ValueChanged<DateTime> onDateSelected;

  const _MonthYearPickerDialog({
    required this.initialDate,
    required this.currentDate,
    required this.onDateSelected,
  });

  @override
  State<_MonthYearPickerDialog> createState() => _MonthYearPickerDialogState();
}

class _MonthYearPickerDialogState extends State<_MonthYearPickerDialog> {
  late int _selectedYear;
  late int _selectedMonth;

  // Year range: 5 years back, current year + 1 year forward
  late int _minYear;
  late int _maxYear;

  @override
  void initState() {
    super.initState();
    _selectedYear = widget.initialDate.year;
    _selectedMonth = widget.initialDate.month;
    _minYear = widget.currentDate.year - 5;
    _maxYear = widget.currentDate.year + 1;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: context.bg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(context.radiusLg),
      ),
      child: Padding(
        padding: EdgeInsets.all(context.spaceLg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select Month & Year',
              style: context.titleMd.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: context.spaceLg),
            
            // Year selector
            _buildYearSelector(context),
            
            SizedBox(height: context.spaceLg),
            
            // Month grid
            _buildMonthGrid(context),
            
            SizedBox(height: context.spaceLg),
            
            // Action buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'Cancel',
                    style: TextStyle(color: context.muted),
                  ),
                ),
                SizedBox(width: context.spaceSm),
                ElevatedButton(
                  onPressed: () {
                    final selectedDate = DateTime(_selectedYear, _selectedMonth);
                    widget.onDateSelected(selectedDate);
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: context.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(context.radiusSm),
                    ),
                  ),
                  child: const Text('OK'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildYearSelector(BuildContext context) {
    return Row(
      children: [
        IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: _selectedYear > _minYear
              ? () => setState(() => _selectedYear--)
              : null,
        ),
        Expanded(
          child: Center(
            child: DropdownButton<int>(
              value: _selectedYear,
              underline: const SizedBox(),
              items: List.generate(
                _maxYear - _minYear + 1,
                (index) {
                  final year = _maxYear - index;
                  return DropdownMenuItem(
                    value: year,
                    child: Text(
                      year.toString(),
                      style: context.titleMd.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  );
                },
              ),
              onChanged: (year) {
                if (year != null) {
                  setState(() => _selectedYear = year);
                }
              },
            ),
          ),
        ),
        IconButton(
          icon: const Icon(Icons.chevron_right),
          onPressed: _selectedYear < _maxYear
              ? () => setState(() => _selectedYear++)
              : null,
        ),
      ],
    );
  }

  Widget _buildMonthGrid(BuildContext context) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 2.5,
      ),
      itemCount: 12,
      itemBuilder: (context, index) {
        final month = index + 1;
        final isSelected = month == _selectedMonth;

        return InkWell(
          onTap: () => setState(() => _selectedMonth = month),
          borderRadius: BorderRadius.circular(context.radiusSm),
          child: Container(
            decoration: BoxDecoration(
              color: isSelected
                  ? context.primary
                  : context.card,
              borderRadius: BorderRadius.circular(context.radiusSm),
            ),
            alignment: Alignment.center,
            child: Text(
              months[index],
              style: context.body.copyWith(
                color: isSelected ? Colors.white : context.text,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ),
        );
      },
    );
  }
}