# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## 1.0.0 - 2026-12-09

> ### ⚠️ BREAKING — read before upgrading
>
> `TimeOfDay` is gone from the public API. `TimeSlot.startTime` and
> `TimeSlot.endTime` are now `SlotTime`, and the three
> `format*(BuildContext)` helpers have been removed. `SlotData` and
> `StripePainter` are gone too — both were unused outside this package.
>
> **Most apps change one or two lines.** `TimeSlot.fromTime(9, 0)` is
> unchanged, and `.hour` / `.minute` keep their names. See
> [Migrating to 1.0.0](README.md#migrating-to-100).

### Why

Flutter is moving Material out of the SDK into
[`package:material_ui`](https://pub.dev/packages/material_ui), and
`package:flutter/material.dart` is deprecated as of Flutter 3.50
([migration guide](https://docs.flutter.dev/release/breaking-changes/material-ui-and-cupertino-ui)).
The two libraries declare **separate, mutually unassignable** `TimeOfDay`
classes, so any package exposing `TimeOfDay` forces its consumers onto one side
of that split.

Rather than pick a side, this release removes Material from the public API
entirely. `slot_selection_grid` now imports only `package:flutter/widgets.dart`
and works unchanged in apps built on either library — today and after
`package:flutter/material.dart` is eventually removed.

### Changed

- **BREAKING** `TimeSlot.startTime` and `TimeSlot.endTime` are now `SlotTime`
  instead of `TimeOfDay`. `SlotTime` is a `const`-constructible `hour` /
  `minute` pair with value equality; field names are unchanged.
- **BREAKING** Removed `TimeSlot.formatStartTime(context)`,
  `formatEndTime(context)` and `formatTimeRange(context)`. Locale-aware
  formatting now belongs to the caller, which already supplies the time-label
  widget via `slotTitleBuilder`. Replace with `formattedStartTime` /
  `formattedEndTime` / `formattedTimeRange` for non-localized output, or bridge
  to your own `TimeOfDay` — see the README.
- **BREAKING** Minimum Flutter is now `>=3.27.0`. The previously declared
  `>=3.24.0` was already incorrect: the header gradients use `Color.withValues`,
  which landed in 3.27.
- The sticky date-header is now a `ColoredBox` rather than a `Card`. It no
  longer casts the default Material card shadow. `headerColor` is unaffected.
- The default cell glyphs (the checkmark on selected cells, the add (+) on
  unselected ones) are drawn with `CustomPainter` instead of `Icons.check` /
  `Icons.add`. They are no longer loaded from the MaterialIcons font, so they
  render identically whether or not the host app sets `uses-material-design`,
  and they scale cleanly with `SlotCellStyle.iconSize`. Their shapes are very
  close to, but not pixel-identical to, the Material glyphs they replace.
  Supply `buildSelectedSlotCell` / `buildUnselectedSlotCell` to use your own.
- `TimeSlot`'s default constructor is now `const`.

### Added

- `SlotTime`, exported from the package barrel.
- `TimeSlot.formattedEndTime` and `TimeSlot.formattedTimeRange`, matching the
  existing `formattedStartTime`.
- `SlotTime.minutesSinceMidnight` and `SlotTime.formatted`.
- `test/material_interop_test.dart`, which compiles against **both**
  `package:flutter/material.dart` and `package:material_ui/material_ui.dart` and
  fails if a Material type ever leaks back into the public API.

### Removed

- **BREAKING** `SlotData`. It was exported but referenced nowhere — not by this
  package, its tests, its example or its README — and its `==` compared
  `startTime` twice while ignoring `endTime` and `state`, so slots with the same
  start but different ends compared equal. Use `SlotKey` (the map key) and
  `SlotState` (the map value), which is what `slotStates` has always been.
- **BREAKING** `StripePainter` is now private. It was public only by accident of
  living in an exported file; it is undocumented in the README and unused
  outside the default cell. Draw your own in a `buildUnavailableSlotCell` if you
  were relying on it.
- The `material_ui` runtime dependency added during 0.2.x development. It is now
  a dev-dependency used only by the interop test, so nothing beyond the Flutter
  SDK reaches consumers. This restores the package's zero-runtime-dependency
  guarantee.

## 0.2.1 - 2026-10-26

### Fixed

- README images now use absolute URLs so they render on pub.dev.
  No functional changes to the package.

## 0.2.0 - 2026-10-26

First public release.

### Added

- `SlotSelectionGrid` — a scrollable grid for selecting time slots across
  multiple dates, with synchronized horizontal and vertical scrolling between
  the date header, time column, and slot canvas.
- `TimeSlot`, `SlotKey`, `SlotData`, and a sealed `SlotState` hierarchy
  (`UnselectedSlotState`, `SelectedSlotState`, `UnavailableSlotState`) for
  modelling slot availability. `UnavailableSlotState` carries a `reason`
  string for surfacing why a slot can't be booked.
- `SlotCell` as a standalone, independently usable cell widget.
- `SlotSelectionGridThemeData` and `SlotCellStyle` for theming default cell
  colors and icons without supplying custom builders.
- Per-state custom cell builders: `buildSelectedSlotCell`,
  `buildUnselectedSlotCell`, `buildUnavailableSlotCell`, and
  `buildOriginSlotCell`.
- Header and label customization via `dateHeaderBuilder`, `slotTitleBuilder`,
  `titleBuilder`, and `dateFormatter`.
- Loading skeleton state, configurable through `loading`,
  `loadingSkeletonDayCount`, `loadingPlaceholderTimeSlots`, and
  `loadingUnavailableReason`.
- Scroll minimap overlay, configurable through `MinimapConfiguration`
  (position, size, colors, fade timing, or disabled entirely).
- `timeColumnWidth` to widen the time-label column independently of grid
  `cellSize`, so time ranges aren't cramped.
- Localized time formatting via `TimeSlot.formatStartTime(context)`,
  `formatEndTime(context)`, and `formatTimeRange(context)`, which respect the
  ambient locale and 12/24-hour setting.
- Support for Android, iOS, web, macOS, Windows, and Linux.

### Notes

- Slot state is not managed internally. The widget is fully controlled: supply
  `slotStates` and update it in response to `onSlotTapped` and
  `onUnavailableSlotTapped`.
- `SlotCell` invokes `onTap` for every state, including
  `UnavailableSlotState`. Pass `onTap: null` to disable taps on a cell.
- `SlotKey` equality compares the calendar date only, ignoring any time
  component on the `DateTime`.
- `TimeSlot.duration` handles an end time earlier than its start time by
  wrapping past midnight.