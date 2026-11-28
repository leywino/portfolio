import 'package:personal_portfolio/ui/widgets/mouse_transforms/scale_on_hover.dart';
import 'package:personal_portfolio/ui/widgets/mouse_transforms/translate_on_hover.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

extension HoverExtensions on Widget {
  Widget get showCursorOnHover {
    return _returnUnalteredOnMobile(
      MouseRegion(cursor: SystemMouseCursors.click, child: this),
    );
  }

  /// Moves the widget by x/y pixels on hover (negative = up/left).
  Widget moveOnHover({double? x, double? y}) {
    return _returnUnalteredOnMobile(TranslateOnHover(x: x, y: y, child: this));
  }

  /// Scales the widget by [scale] on hover
  Widget scaleOnHover({double scale = 1.1}) {
    return _returnUnalteredOnMobile(ScaleOnHover(scale: scale, child: this));
  }

  /// Returns [alteredWidget] only on platforms with a mouse.
  Widget _returnUnalteredOnMobile(Widget alteredWidget) {
    if (kIsWeb) {
      return alteredWidget;
    }
    return this;
  }
}
