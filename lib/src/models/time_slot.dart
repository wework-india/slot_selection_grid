import 'package:flutter/foundation.dart';

/// A time of day as an [hour] / [minute] pair, independent of any calendar date.
///
/// Deliberately **not** Flutter's `TimeOfDay`: that class is declared separately
/// in `package:flutter/material.dart` and in `package:material_ui/material_ui.dart`,
/// and the two are not assignable to each other. Keeping this package's public
/// API free of Material types lets it work with either library.
///
/// Convert to and from `TimeOfDay` in your own app, against whichever Material
/// library you import:
///
/// ```dart
/// extension SlotTimeX on SlotTime {
///   TimeOfDay get toTimeOfDay => TimeOfDay(hour: hour, minute: minute);
/// }
///
/// SlotTime fromTimeOfDay(TimeOfDay t) =>
///     SlotTime(hour: t.hour, minute: t.minute);
/// ```
@immutable
class SlotTime {
  /// Creates a [SlotTime] from an [hour] (0-23) and [minute] (0-59).
  const SlotTime({required this.hour, required this.minute})
      : assert(hour >= 0 && hour < 24, 'hour must be in 0..23'),
        assert(minute >= 0 && minute < 60, 'minute must be in 0..59');

  /// Hour of the day, in 0-23.
  final int hour;

  /// Minute of the hour, in 0-59.
  final int minute;

  /// Minutes elapsed since midnight.
  int get minutesSinceMidnight => hour * 60 + minute;

  /// Non-localized 12-hour string, e.g. `"9:00 AM"`.
  ///
  /// For locale-aware output, format in your own widget builder with the
  /// Material library your app imports — see the class docs for the conversion
  /// extension, then call `TimeOfDay.format(context)`.
  String get formatted {
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
    return '$displayHour:${minute.toString().padLeft(2, '0')} $period';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SlotTime && hour == other.hour && minute == other.minute;

  @override
  int get hashCode => Object.hash(hour, minute);

  @override
  String toString() =>
      'SlotTime(${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')})';
}

/// A time range within a single day, defined by a [startTime] and [endTime].
///
/// Used as the row descriptor in the [SlotSelectionGrid] grid. Two [TimeSlot]s are
/// equal when both [startTime] and [endTime] match.
///
/// ```dart
/// // 30-minute slot starting at 09:00 (default duration)
/// final slot = TimeSlot.fromTime(9, 0);
///
/// // 60-minute slot
/// final hour = TimeSlot.fromTime(9, 0, durationMinutes: 60);
/// ```
class TimeSlot {
  /// Creates a [TimeSlot] with explicit [startTime] and [endTime].
  const TimeSlot({required this.startTime, required this.endTime});

  /// Start of the time range.
  final SlotTime startTime;

  /// End of the time range.
  final SlotTime endTime;

  /// Creates a slot from a start [hour] and [minute] with an optional
  /// [durationMinutes] (default `30`).
  ///
  /// End time wraps past midnight when the duration crosses 24:00.
  factory TimeSlot.fromTime(int hour, int minute, {int durationMinutes = 30}) {
    final start = SlotTime(hour: hour, minute: minute);
    final totalStartMinutes = hour * 60 + minute;
    final totalEndMinutes = totalStartMinutes + durationMinutes;
    final endHour = totalEndMinutes ~/ 60;
    final endMinute = totalEndMinutes % 60;
    final end = SlotTime(hour: endHour % 24, minute: endMinute);
    return TimeSlot(startTime: start, endTime: end);
  }

  /// Non-localized 12-hour start time string (e.g. `"9:00 AM"`).
  ///
  /// For locale-aware output, format [startTime] yourself in the builder you
  /// pass to `SlotSelectionGrid.slotTitleBuilder` — see [SlotTime].
  String get formattedStartTime => startTime.formatted;

  /// Non-localized 12-hour end time string (e.g. `"9:30 AM"`).
  String get formattedEndTime => endTime.formatted;

  /// Non-localized time range string, e.g. `"9:00 AM–9:30 AM"`.
  String get formattedTimeRange => '$formattedStartTime–$formattedEndTime';

  /// Computed length of the slot.
  ///
  /// When [endTime] is earlier than [startTime] (i.e. the slot wraps past
  /// midnight), the duration is calculated as if [endTime] is on the next day.
  Duration get duration {
    final startM = startTime.minutesSinceMidnight;
    var endM = endTime.minutesSinceMidnight;
    if (endM <= startM) {
      endM += 24 * 60;
    }
    return Duration(minutes: endM - startM);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TimeSlot &&
          startTime == other.startTime &&
          endTime == other.endTime;

  @override
  int get hashCode => Object.hash(startTime, endTime);
}
