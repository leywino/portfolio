import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/extensions/extensions.dart';
import 'package:personal_portfolio/ui/common/constants.dart';

class MenuButton extends StatelessWidget {
  const MenuButton({
    super.key,
    required this.onPressed,
    this.hasMenuTapped = false,
    this.focusNode,
  });
  final VoidCallback onPressed;
  final bool hasMenuTapped;
  final FocusNode? focusNode;
  @override
  Widget build(BuildContext context) {
    double size = context.adaptive<double>(
      s44,
      s65,
    );
    double difference = context.adaptive<double>(
      s6,
      s20,
    );
    return Semantics(
      button: true,
      label: hasMenuTapped ? 'Close menu' : 'Open menu',
      child: Tooltip(
        message: hasMenuTapped ? 'Close menu' : 'Open menu',
        child: Transform(
          alignment: Alignment.center,
          transform: Matrix4.rotationY(pi),
          child: InkWell(
            onTap: onPressed,
            focusNode: focusNode,
            borderRadius: BorderRadius.circular(s50),
            focusColor: kGold.withValues(alpha: 0.22),
            child: Icon(
              hasMenuTapped ? Icons.close_outlined : Icons.menu_outlined,
              size: size - difference,
              color: kWhite,
            ).addCenter().addContainer(
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                  ),
                  width: size,
                  height: size,
                ),
          ),
        ),
      ),
    );
  }
}
