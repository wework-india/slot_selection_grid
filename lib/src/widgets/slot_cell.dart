import 'package:flutter/widgets.dart';

import '../models/slot_state.dart';
import '../theme/slot_selection_grid_theme.dart';

/// A single cell in the [SlotSelectionGrid] grid.
///
/// Renders a square widget whose appearance depends on [state]:
/// - [UnselectedSlotState] — white background with an add (+) icon.
/// - [SelectedSlotState] — colored background with a checkmark.
/// - [UnavailableSlotState] — diagonally striped background.
///
/// Colors and icon sizes are read from the ambient [SlotSelectionGridTheme] unless
/// overridden by [style]. [SlotSelectionGrid] uses [SlotCell] as its default cell
/// renderer; swap it out with the `build*SlotCell` builder callbacks when you
/// need a custom look.
class SlotCell extends StatelessWidget {
  /// Creates a [SlotCell] with the given [state].
  const SlotCell({
    super.key,
    required this.state,
    this.onTap,
    this.size = 50.0,
    this.style,
  });

  /// The current slot state that drives the visual appearance.
  final SlotState state;

  /// Called when the cell is tapped, in any [state]. `null` disables
  /// interaction (e.g. while the grid is in loading mode).
  final VoidCallback? onTap;

  /// Width and height of the cell in logical pixels. Default: `50.0`.
  final double size;

  /// Per-cell style override. When `null`, the style is resolved from the
  /// nearest [SlotSelectionGridTheme] ancestor.
  final SlotCellStyle? style;

  @override
  Widget build(BuildContext context) {
    final s = style ?? SlotSelectionGridTheme.of(context).cellStyle;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        margin: EdgeInsets.zero,
        decoration: BoxDecoration(
          color: _backgroundColor(s),
          border: Border.all(color: _borderColor(s), width: 1.0),
        ),
        child: _buildContent(s),
      ),
    );
  }

  Color _backgroundColor(SlotCellStyle s) {
    return switch (state) {
      SelectedSlotState() => s.selectedBackgroundColor,
      UnavailableSlotState() => s.unavailableBackgroundColor,
      UnselectedSlotState() => s.unselectedBackgroundColor,
    };
  }

  Color _borderColor(SlotCellStyle s) {
    return switch (state) {
      SelectedSlotState() => s.selectedBorderColor,
      UnavailableSlotState() => s.unavailableBorderColor,
      UnselectedSlotState() => s.unselectedBorderColor,
    };
  }

  Widget _buildContent(SlotCellStyle s) {
    return switch (state) {
      SelectedSlotState() => _Glyph(
          size: s.iconSize,
          painter: _CheckPainter(color: s.selectedIconColor),
        ),
      UnavailableSlotState() => CustomPaint(
          painter: _StripePainter(stripeColor: s.stripeColor),
          child: const SizedBox.expand(),
        ),
      UnselectedSlotState() => _Glyph(
          size: s.iconSize,
          painter: _PlusPainter(color: s.unselectedIconColor),
        ),
    };
  }
}

/// Draws the diagonal stripe pattern for [UnavailableSlotState] cells.
///
/// Stripes are drawn at 45 degrees with a fixed 4 px pitch and 1 px stroke.
/// The [stripeColor] is typically sourced from [SlotCellStyle.stripeColor].
class _StripePainter extends CustomPainter {
  /// Creates a [_StripePainter] with the given [stripeColor].
  _StripePainter({required this.stripeColor});

  /// Color of the diagonal stripe lines.
  final Color stripeColor;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = stripeColor
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    const spacing = 4.0;
    final path = Path();

    for (double i = -size.height; i < size.width + size.height; i += spacing) {
      path.moveTo(i, 0);
      path.lineTo(i + size.height, size.height);
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _StripePainter oldDelegate) =>
      oldDelegate.stripeColor != stripeColor;
}

/// Centers a [CustomPainter] in a square of [size] logical pixels.
///
/// [SlotCell] is laid out with tight constraints, so the painter needs an
/// explicit box or it would stretch across the whole cell.
class _Glyph extends StatelessWidget {
  const _Glyph({required this.size, required this.painter});

  final double size;
  final CustomPainter painter;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(painter: painter),
      ),
    );
  }
}

/// Stroke width as a fraction of the glyph box, chosen to read like a Material
/// icon at the default 20px [SlotCellStyle.iconSize].
const double _strokeRatio = 0.12;

Paint _glyphPaint(Color color, Size size) => Paint()
  ..color = color
  ..strokeWidth = size.shortestSide * _strokeRatio
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round
  ..style = PaintingStyle.stroke;

/// Draws the checkmark shown on [SelectedSlotState] cells.
///
/// Painted rather than taken from the MaterialIcons font so this package needs
/// no Material library and no `uses-material-design` in the host app.
class _CheckPainter extends CustomPainter {
  _CheckPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.20, h * 0.52)
        ..lineTo(w * 0.42, h * 0.74)
        ..lineTo(w * 0.80, h * 0.28),
      _glyphPaint(color, size),
    );
  }

  @override
  bool shouldRepaint(covariant _CheckPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Draws the add (+) glyph shown on [UnselectedSlotState] cells.
///
/// Painted rather than taken from the MaterialIcons font so this package needs
/// no Material library and no `uses-material-design` in the host app.
class _PlusPainter extends CustomPainter {
  _PlusPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final paint = _glyphPaint(color, size);
    canvas.drawLine(
        Offset(w * 0.20, h * 0.5), Offset(w * 0.80, h * 0.5), paint);
    canvas.drawLine(
        Offset(w * 0.5, h * 0.20), Offset(w * 0.5, h * 0.80), paint);
  }

  @override
  bool shouldRepaint(covariant _PlusPainter oldDelegate) =>
      oldDelegate.color != color;
}
