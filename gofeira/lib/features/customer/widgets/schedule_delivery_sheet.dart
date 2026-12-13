import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/dates.dart';
import '../../../core/widgets/primary_button.dart';
import '../home/sheets/sheet_frame.dart';
import '../models/delivery_schedule.dart';
import 'day_picker.dart';
import 'select_chip.dart';

/// "Schedule delivery" sheet. Resolves to the chosen slot, or null if
/// dismissed.
Future<DeliverySchedule?> showScheduleDeliverySheet(
  BuildContext context, {
  DeliverySchedule? initial,
}) {
  return showModalBottomSheet<DeliverySchedule>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (_) => _ScheduleDeliverySheet(initial: initial),
  );
}

/// Whether [window] on [day] can still be booked. Frontend only: slots in
/// the next hour are closed and one slot a day is shown as fully booked.
bool isWindowAvailable(DateTime day, TimeWindow window, {DateTime? now}) {
  final current = now ?? DateTime.now();
  if (isSameDay(day, current) && window.startHour <= current.hour + 1) {
    return false;
  }
  final fullIndex = (day.day + 4) % TimeWindow.all.length;
  return TimeWindow.all.indexOf(window) != fullIndex;
}

class _ScheduleDeliverySheet extends StatefulWidget {
  const _ScheduleDeliverySheet({this.initial});

  final DeliverySchedule? initial;

  @override
  State<_ScheduleDeliverySheet> createState() => _ScheduleDeliverySheetState();
}

class _ScheduleDeliverySheetState extends State<_ScheduleDeliverySheet> {
  final _days = upcomingDays(5);
  late DateTime _day;
  TimeWindow? _window;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    if (initial != null) {
      _day = initial.day;
      _window = initial.window;
      return;
    }
    // Start on the first day that still has an open slot.
    _day = _days.firstWhere(
      (day) => TimeWindow.all.any((w) => isWindowAvailable(day, w)),
      orElse: () => _days.last,
    );
    _window = _firstOpenWindow(_day);
  }

  TimeWindow? _firstOpenWindow(DateTime day) {
    for (final window in TimeWindow.all) {
      if (isWindowAvailable(day, window)) return window;
    }
    return null;
  }

  void _selectDay(DateTime day) {
    setState(() {
      _day = day;
      if (_window == null || !isWindowAvailable(day, _window!)) {
        _window = _firstOpenWindow(day);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final window = _window;
    return SheetFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Schedule delivery',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Close',
                onPressed: () => Navigator.of(context).pop(),
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0xFFF4F4F4),
                ),
                icon: const Icon(Icons.close, size: 18),
              ),
            ],
          ),
          const Text(
            'Pick the day and time window that suits you.',
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 18),
          const _Label('Day'),
          const SizedBox(height: 8),
          DayPicker(days: _days, selected: _day, onSelected: _selectDay),
          const SizedBox(height: 18),
          const _Label('Time window'),
          const SizedBox(height: 8),
          LayoutBuilder(
            builder: (context, constraints) {
              final width = (constraints.maxWidth - 10) / 2;
              return Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final w in TimeWindow.all)
                    SizedBox(
                      width: width,
                      child: SelectChip(
                        label: w.label,
                        style: SelectChipStyle.tinted,
                        expand: true,
                        height: 44,
                        selected: w == window,
                        onTap: isWindowAvailable(_day, w)
                            ? () => setState(() => _window = w)
                            : null,
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 22),
          PrimaryButton(
            label: window == null
                ? 'No slots left this day'
                : 'Confirm ${shortDate(_day)}, ${window.label}',
            onPressed: window == null
                ? null
                : () => Navigator.of(
                    context,
                  ).pop(DeliverySchedule(day: _day, window: window)),
          ),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
    );
  }
}
