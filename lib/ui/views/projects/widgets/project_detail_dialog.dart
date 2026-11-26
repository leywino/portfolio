import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/extensions/extensions.dart';
import 'package:personal_portfolio/ui/common/constants.dart';
import 'package:personal_portfolio/ui/widgets/custom_button.dart';
import 'package:personal_portfolio/ui/widgets/project_item.dart';
import 'package:responsive_builder/responsive_builder.dart';

/// Responsive modal that shows the full details of a tapped project.
class ProjectDetailDialog extends StatelessWidget {
  const ProjectDetailDialog({super.key, required this.project});

  final ProjectItemData project;

  /// Opens [project] in a dismissible modal dialog.
  static Future<void> show(BuildContext context, ProjectItemData project) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierColor: kDeepBlack.withValues(alpha: 0.78),
      builder: (_) => ProjectDetailDialog(project: project),
    );
  }

  ImageProvider<Object> _imageProvider(String source, {int? cacheWidth}) {
    final ImageProvider<Object> provider = source.startsWith('http')
        ? NetworkImage(source) as ImageProvider<Object>
        : AssetImage(source) as ImageProvider<Object>;
    if (cacheWidth == null || cacheWidth <= 0) return provider;
    // Decode at roughly the size it is painted at to cut memory/upload cost.
    return ResizeImage(provider, width: cacheWidth);
  }

  @override
  Widget build(BuildContext context) {
    final DeviceScreenType deviceType =
        getDeviceType(MediaQuery.of(context).size);
    final bool isMobile = deviceType == DeviceScreenType.mobile;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: EdgeInsets.symmetric(
        horizontal: isMobile ? s16 : s64,
        vertical: isMobile ? s16 : s40,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: getValueForScreenType<double>(
            context: context,
            mobile: double.infinity,
            tablet: 640.0,
            desktop: 820.0,
          ),
          maxHeight: MediaQuery.of(context).size.height * 0.9,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: kDarkSlate,
            border: Border.all(color: kPrimary, width: 2),
            boxShadow: [
              BoxShadow(
                color: kCoralPink.withValues(alpha: 0.25),
                offset: const Offset(-6, 6),
                blurRadius: 0,
                spreadRadius: 0,
              ),
            ],
          ),
          child: SingleChildScrollView(
            padding: EdgeInsets.all(isMobile ? s20 : s32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        project.category.toUpperCase(),
                        style: textTheme.bodySmall?.copyWith(
                          color: kCoralPink,
                          fontFamily: 'JetBrainsMono',
                          letterSpacing: 3,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close),
                      color: kWhite,
                      tooltip: 'Close',
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
                Text(
                  project.title,
                  style:
                      (isMobile ? textTheme.labelLarge : textTheme.titleSmall)
                          ?.copyWith(
                    color: kWhite,
                    fontFamily: 'JetBrainsMono',
                  ),
                ),
                verticalSpaceSmall,
                Text(
                  project.subtitle,
                  style: textTheme.bodyMedium?.copyWith(
                    color: kLightGray,
                    fontFamily: 'JetBrainsMono',
                    height: 1.5,
                  ),
                ),
                verticalSpaceMedium,
                Wrap(
                  spacing: s8,
                  runSpacing: s8,
                  children: <Widget>[
                    _buildTag(context, project.platform),
                    if (project.designer != null &&
                        project.designer!.isNotEmpty)
                      _buildTag(context, 'Design: ${project.designer}'),
                    if (project.technologyUsed != null &&
                        project.technologyUsed!.isNotEmpty)
                      _buildTag(context, project.technologyUsed!),
                  ],
                ),
                verticalSpaceMedium,
                _buildCover(context, isMobile: isMobile),
                if (project.projectAssets.isNotEmpty) ...<Widget>[
                  verticalSpaceMedium,
                  Text(
                    'PREVIEW',
                    style: textTheme.bodySmall?.copyWith(
                      color: kCoralPink,
                      fontFamily: 'JetBrainsMono',
                      letterSpacing: 3,
                    ),
                  ),
                  verticalSpaceSmall,
                  _buildGallery(),
                ],
                verticalSpaceLarge,
                Text(
                  project.portfolioDescription,
                  style: textTheme.bodyMedium?.copyWith(
                    color: kWhite,
                    fontFamily: 'JetBrainsMono',
                    height: 1.8,
                  ),
                ),
                _buildActions(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTag(BuildContext context, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: s10, vertical: s4),
      decoration: BoxDecoration(
        color: kSecondary.withValues(alpha: 0.12),
        border: Border.all(color: kSecondary),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: kSecondary,
              fontFamily: 'JetBrainsMono',
              letterSpacing: 1.2,
            ),
      ),
    );
  }

  Widget _buildCover(BuildContext context, {required bool isMobile}) {
    final String source =
        project.coverUrl.isNotEmpty ? project.coverUrl : project.image;
    final double screenWidth = MediaQuery.of(context).size.width;
    final int cacheWidth =
        ((screenWidth > 820 ? 820 : screenWidth) *
                MediaQuery.devicePixelRatioOf(context))
            .round();

    return Container(
      height: isMobile ? 180 : 280,
      width: double.infinity,
      color: project.primaryColor,
      child: Image(
        image: _imageProvider(source, cacheWidth: cacheWidth),
        fit: BoxFit.cover,
        errorBuilder:
            (BuildContext context, Object error, StackTrace? stackTrace) =>
                _buildCoverFallback(context, source, cacheWidth),
      ),
    );
  }

  Widget _buildCoverFallback(
    BuildContext context,
    String failedSource,
    int cacheWidth,
  ) {
    if (failedSource != project.image && project.image.isNotEmpty) {
      return Image(
        image: _imageProvider(project.image, cacheWidth: cacheWidth),
        fit: BoxFit.cover,
        errorBuilder:
            (BuildContext context, Object error, StackTrace? stackTrace) =>
                _buildPlaceholder(context),
      );
    }
    return _buildPlaceholder(context);
  }

  Widget _buildPlaceholder(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(s16),
        child: Text(
          project.title,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: kWhite,
                fontFamily: 'JetBrainsMono',
              ),
        ),
      ),
    );
  }

  Widget _buildGallery() {
    return SizedBox(
      height: 96,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const ClampingScrollPhysics(),
        itemCount: project.projectAssets.length,
        separatorBuilder: (_, __) => horizontalSpaceSmall,
        itemBuilder: (BuildContext context, int index) {
          final int cacheWidth =
              (140 * MediaQuery.devicePixelRatioOf(context)).round();
          return Container(
            width: 140,
            color: project.primaryColor,
            child: Image(
              image: _imageProvider(
                project.projectAssets[index],
                cacheWidth: cacheWidth,
              ),
              fit: BoxFit.cover,
              errorBuilder: (BuildContext context, Object error,
                      StackTrace? stackTrace) =>
                  const SizedBox.shrink(),
            ),
          );
        },
      ),
    );
  }

  Widget _buildActions() {
    final bool showGithub = project.isPublic && project.gitHubUrl.isNotEmpty;
    final bool showLiveDemo = project.isLive && project.webUrl.isNotEmpty;
    final bool showPlayStore =
        project.isOnPlayStore && project.playStoreUrl.isNotEmpty;

    if (!showGithub && !showLiveDemo && !showPlayStore) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        verticalSpaceLarge,
        Wrap(
          spacing: s16,
          runSpacing: s16,
          children: <Widget>[
            if (showLiveDemo)
              CustomButton(
                onTap: () => project.webUrl.launchWebsite(),
                text: ksLiveDemo,
              ),
            if (showGithub)
              CustomButton(
                onTap: () => project.gitHubUrl.launchWebsite(),
                text: ksViewOnGithub,
              ),
            if (showPlayStore)
              CustomButton(
                onTap: () => project.playStoreUrl.launchWebsite(),
                text: ksPlayStore,
              ),
          ],
        ),
      ],
    );
  }
}
