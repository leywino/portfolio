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
    double size = context.adaptive<double>(
      s30,
      s40,
    );
    return GestureDetector(
      onTap: onTap,
      child: Image.asset(
        kaLogo,
        fit: BoxFit.contain,
        width: size,
        height: size,
      ),
    );
  }
}
