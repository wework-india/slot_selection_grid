import 'package:flutter/widgets.dart';

/// Visual styling applied to default [SlotCell] widgets.
///
/// **Only takes effect when the corresponding `build*SlotCell` builder on
/// [SlotSelectionGrid] is `null` for a given state.** If you supply
/// `buildSelectedSlotCell`, `buildUnselectedSlotCell`, or
/// `buildUnavailableSlotCell`, those builders fully replace the default
/// [SlotCell] for their respective state and the related [SlotCellStyle]
/// fields are ignored.
///
/// Pass an instance via [SlotSelectionGridThemeData.cellStyle], or supply it directly
/// to [SlotCell.style] to override individual cells.
///
/// ```dart
/// // Only effective when NO custom builder is passed for that state:
/// SlotSelectionGrid(
///   theme: const SlotSelectionGridThemeData(
///     cellStyle: SlotCellStyle(
///       selectedBackgroundColor: Color(0xFF1976D2),
///       selectedBorderColor:     Color(0xFF1976D2),
///       selectedIconColor:       Colors.white,
///     ),
///   ),
/// )
/// ```
@immutable
class SlotCellStyle {
  /// Creates a [SlotCellStyle]. All parameters have sensible Material defaults.
  const SlotCellStyle({
    this.selectedBackgroundColor = const Color(0xFF4CAF50),
    this.selectedBorderColor = const Color(0xFF4CAF50),
    this.unavailableBackgroundColor = const Color(0xFFE0E0E0),
    this.unavailableBorderColor = const Color(0xFFBDBDBD),
    this.unselectedBackgroundColor = const Color(0xFFFFFFFF),
    this.unselectedBorderColor = const Color(0xFFE0E0E0),
    this.selectedIconColor = const Color(0xFFFFFFFF),
    this.unselectedIconColor = const Color(0xFF9E9E9E),
    this.stripeColor = const Color(0xFFBDBDBD),
    this.iconSize = 20,
  });

  /// Background fill for [SelectedSlotState] cells. Default: `Color(0xFF4CAF50)`.
  final Color selectedBackgroundColor;

  /// Border color for [SelectedSlotState] cells. Default: `Color(0xFF4CAF50)`.
  final Color selectedBorderColor;

  /// Background fill for [UnavailableSlotState] cells. Default: `Color(0xFFE0E0E0)`.
  final Color unavailableBackgroundColor;

  /// Border color for [UnavailableSlotState] cells. Default: `Color(0xFFBDBDBD)`.
  final Color unavailableBorderColor;

  /// Background fill for [UnselectedSlotState] cells. Default: `Colors.white`.
  final Color unselectedBackgroundColor;

  /// Border color for [UnselectedSlotState] cells. Default: `Color(0xFFE0E0E0)`.
  final Color unselectedBorderColor;

  /// Icon color for the checkmark on [SelectedSlotState] cells. Default: `Colors.white`.
  final Color selectedIconColor;

  /// Icon color for the add (+) icon on [UnselectedSlotState] cells. Default: `Color(0xFF9E9E9E)`.
  final Color unselectedIconColor;

  /// Color of the diagonal stripe pattern on [UnavailableSlotState] cells. Default: `Color(0xFFBDBDBD)`.
  final Color stripeColor;

  /// Size of the cell icon in logical pixels. Default: `20`.
  final double iconSize;

  /// A [SlotCellStyle] with all default values.
  static const SlotCellStyle defaults = SlotCellStyle();
}

/// Theme data for [SlotSelectionGrid]; controls the appearance of default [SlotCell]
/// widgets when no custom cell builders are supplied.
///
/// Resolved by [SlotSelectionGridTheme.of] so all cells in the subtree share the same
/// style without requiring each cell to receive it explicitly.
@immutable
class SlotSelectionGridThemeData {
  /// Creates a [SlotSelectionGridThemeData] with the given [cellStyle].
  const SlotSelectionGridThemeData({this.cellStyle = SlotCellStyle.defaults});

  /// Visual style applied to default [SlotCell] rendering.
  final SlotCellStyle cellStyle;

  /// Returns a copy with an optionally overridden [cellStyle].
  SlotSelectionGridThemeData copyWith({SlotCellStyle? cellStyle}) {
    return SlotSelectionGridThemeData(cellStyle: cellStyle ?? this.cellStyle);
  }
}

/// [InheritedWidget] that provides [SlotSelectionGridThemeData] to all [SlotCell]
/// descendants inside the [SlotSelectionGrid] subtree.
///
/// Obtain the nearest theme with [SlotSelectionGridTheme.of], which falls back to
/// [SlotSelectionGridThemeData] defaults when no ancestor [SlotSelectionGridTheme] is found.
class SlotSelectionGridTheme extends InheritedWidget {
  /// Creates a [SlotSelectionGridTheme] that provides [data] to its [child] subtree.
  const SlotSelectionGridTheme({
    super.key,
    required this.data,
    required super.child,
  });

  /// The theme data available to all [SlotCell] descendants.
  final SlotSelectionGridThemeData data;

  /// Returns the nearest [SlotSelectionGridThemeData] or the default if none is found.
  ///
  /// Establishes a dependency so the widget rebuilds when the theme changes.
  static SlotSelectionGridThemeData of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<SlotSelectionGridTheme>();
    return scope?.data ?? const SlotSelectionGridThemeData();
  }

  /// Returns the nearest [SlotSelectionGridThemeData] or `null` if no ancestor
  /// [SlotSelectionGridTheme] exists. Does not establish a dependency.
  static SlotSelectionGridThemeData? maybeOf(BuildContext context) {
    final scope =
        context.getInheritedWidgetOfExactType<SlotSelectionGridTheme>();
    return scope?.data;
  }

  @override
  bool updateShouldNotify(SlotSelectionGridTheme oldWidget) =>
      data != oldWidget.data;
}
