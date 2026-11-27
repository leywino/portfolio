import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/ui/common/constants.dart';

/// Inline panel for loading, empty and error states.
///
/// Shared by the projects and experience pages so status copy keeps the same
/// surface, border, icon and retry treatment everywhere.
class StatusPanel extends StatelessWidget {
  const StatusPanel({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.showProgress = false,
  });

  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool showProgress;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(s24),
        decoration: BoxDecoration(
          color: kSurface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: kBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(icon, color: kGold, size: 20),
                const SizedBox(width: s10),
                Expanded(
                  child: Text(
                    title,
                    style: textTheme.bodyLarge!.copyWith(
                      color: kInk,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            if (message != null) ...<Widget>[
              const SizedBox(height: s10),
              Text(
                message!,
                style: textTheme.bodyMedium!.copyWith(
                  color: kInkMuted,
                  height: 1.6,
                ),
              ),
            ],
            if (showProgress) ...<Widget>[
              const SizedBox(height: s16),
              SizedBox(
                width: 120,
                child: LinearProgressIndicator(
                  minHeight: 2,
                  color: kGold,
                  backgroundColor: kBlack26,
                  semanticsLabel: title,
                ),
              ),
            ],
            if (actionLabel != null && onAction != null) ...<Widget>[
              const SizedBox(height: s16),
              InkWell(
                onTap: onAction,
                borderRadius: BorderRadius.circular(4),
                mouseCursor: SystemMouseCursors.click,
                focusColor: kGold.withValues(alpha: 0.14),
                child: Container(
                  constraints: const BoxConstraints(minHeight: s44),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(
                    horizontal: s16,
                    vertical: s10,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: kGold),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    actionLabel!,
                    style: textTheme.bodySmall!.copyWith(
                      color: kGold,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
