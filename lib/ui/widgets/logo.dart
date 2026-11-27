import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/extensions/extensions.dart';
import 'package:personal_portfolio/ui/common/constants.dart';

class Logo extends StatelessWidget {
  const Logo({
    super.key,
    required this.onTap,
  });

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final double size = context.adaptive<double>(s30, s40);
    final double touchSize = size < s44 ? s44 : size;

    return Semantics(
      button: true,
      label: 'Go to home',
      onTap: onTap,
      child: Tooltip(
        message: 'Home',
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: SizedBox(
              width: touchSize,
              height: touchSize,
              child: Center(
                child: Image.asset(
                  kaLogo,
                  fit: BoxFit.contain,
                  width: size,
                  height: size,
                  cacheWidth:
                      (size * MediaQuery.devicePixelRatioOf(context)).round(),
                  filterQuality: FilterQuality.medium,
                  errorBuilder: (
                    BuildContext context,
                    Object error,
                    StackTrace? stackTrace,
                  ) =>
                      Icon(
                    Icons.terminal_rounded,
                    size: size * 0.8,
                    color: kWhite,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
