// Guards the premise of 1.0.0: this package's public API carries no Material
// types, so it must work in apps built on EITHER Material library. The two
// declare separate, mutually unassignable TimeOfDay classes, so a regression
// that leaked one of them back into the public API would fail to compile here.
//
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as legacy;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' as standalone;
import 'package:slot_selection_grid/slot_selection_grid.dart';

SlotTime fromLegacy(legacy.TimeOfDay t) =>
    SlotTime(hour: t.hour, minute: t.minute);

SlotTime fromStandalone(standalone.TimeOfDay t) =>
    SlotTime(hour: t.hour, minute: t.minute);

void main() {
  test('SlotTime bridges to and from both Material libraries', () {
    const legacyTime = legacy.TimeOfDay(hour: 9, minute: 0);
    const standaloneTime = standalone.TimeOfDay(hour: 9, minute: 0);

    expect(fromLegacy(legacyTime), fromStandalone(standaloneTime));
    expect(fromLegacy(legacyTime), const SlotTime(hour: 9, minute: 0));
  });

  test('a TimeSlot built from either library compares equal', () {
    final viaLegacy = TimeSlot(
      startTime: fromLegacy(const legacy.TimeOfDay(hour: 9, minute: 0)),
      endTime: fromLegacy(const legacy.TimeOfDay(hour: 9, minute: 30)),
    );
    final viaStandalone = TimeSlot(
      startTime: fromStandalone(const standalone.TimeOfDay(hour: 9, minute: 0)),
      endTime: fromStandalone(const standalone.TimeOfDay(hour: 9, minute: 30)),
    );

    expect(viaLegacy, viaStandalone);
    expect(viaLegacy, TimeSlot.fromTime(9, 0));
    expect(viaLegacy.hashCode, viaStandalone.hashCode);
  });

  test('SlotKey built from either library resolves the same map entry', () {
    final key =
        SlotKey(date: DateTime(2026, 3, 30), timeSlot: TimeSlot.fromTime(9, 0));
    final states = <SlotKey, SlotState>{key: const SelectedSlotState()};

    final lookup = SlotKey(
      date: DateTime(2026, 3, 30, 15, 30),
      timeSlot: TimeSlot(
        startTime:
            fromStandalone(const standalone.TimeOfDay(hour: 9, minute: 0)),
        endTime: fromLegacy(const legacy.TimeOfDay(hour: 9, minute: 30)),
      ),
    );
    expect(states[lookup], isA<SelectedSlotState>());
  });

  test('SlotTime rejects out-of-range values', () {
    expect(() => SlotTime(hour: 24, minute: 0), throwsAssertionError);
    expect(() => SlotTime(hour: 0, minute: 60), throwsAssertionError);
  });

  test('formatted output and duration survive the midnight wrap', () {
    final overnight = TimeSlot(
      startTime: const SlotTime(hour: 22, minute: 0),
      endTime: const SlotTime(hour: 6, minute: 0),
    );
    expect(overnight.duration, const Duration(hours: 8));
    expect(overnight.formattedTimeRange, '10:00 PM–6:00 AM');
  });
}
