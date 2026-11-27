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
      barrierColor: kDeepBlack.withValues(alpha: 0.82),
      barrierLabel: ksClose,
      useSafeArea: true,
      builder: (_) => ProjectDetailDialog(project: project),
    );
  }

  @override
  Widget build(BuildContext context) {
    final DeviceScreenType deviceType =
        getDeviceType(MediaQuery.sizeOf(context));
    final bool isMobile = deviceType == DeviceScreenType.mobile;
    final double maxWidth = getValueForScreenType<double>(
      context: context,
      mobile: double.infinity,
      tablet: 640,
      desktop: 860,
    );

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: EdgeInsets.symmetric(
        horizontal: isMobile ? s16 : s64,
        vertical: isMobile ? s16 : s40,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: maxWidth,
          maxHeight: MediaQuery.sizeOf(context).height * 0.9,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: kDarkSlate,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: project.primaryColor.withValues(alpha: 0.8),
              width: 1.5,
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: kBlack.withValues(alpha: 0.45),
                blurRadius: 32,
                offset: const Offset(0, 16),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12.5),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                _buildTopBar(context, isMobile: isMobile),
                Flexible(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      isMobile ? s20 : s32,
                      s20,
                      isMobile ? s20 : s32,
                      isMobile ? s24 : s32,
                    ),
                    child: _buildBody(context, isMobile: isMobile),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context, {required bool isMobile}) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Container(
      padding: EdgeInsets.fromLTRB(
        isMobile ? s20 : s32,
        s12,
        isMobile ? s8 : s16,
        s12,
      ),
      decoration: BoxDecoration(
        color: kDeepBlack.withValues(alpha: 0.35),
        border: Border(
          bottom: BorderSide(color: kBorder),
        ),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              project.category.isEmpty
                  ? ksProjects.toUpperCase()
                  : project.category.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.bodySmall!.copyWith(
                color: kCoralPink,
                letterSpacing: 3,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close_rounded),
            color: kWhite,
            tooltip: ksClose,
          ),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context, {required bool isMobile}) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final List<String> tags = <String>[
      if (project.platform.isNotEmpty) project.platform,
      ...project.technologyTags,
    ];
    final List<String> screens = project.projectAssets
        .where((String asset) => asset.isNotEmpty)
        .toList(growable: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          project.title.isEmpty ? ksUntitledProject : project.title,
          style: textTheme.titleSmall!.copyWith(
            color: kWhite,
            fontSize: isMobile ? 24 : 30,
            height: 1.15,
          ),
        ),
        if (project.subtitle.isNotEmpty) ...<Widget>[
          const SizedBox(height: s8),
          Text(
            project.subtitle,
            hyphens: Hyphens.hidden,
            style: textTheme.bodyMedium!.copyWith(
              color: kLightGray,
              height: 1.5,
            ),
          ),
        ],
        if (project.platform.isNotEmpty ||
            project.designer != null) ...<Widget>[
          const SizedBox(height: s16),
          Wrap(
            spacing: s24,
            runSpacing: s12,
            children: <Widget>[
              if (project.platform.isNotEmpty)
                _MetaItem(label: ksPlatformLabel, value: project.platform),
              if (project.designer != null && project.designer!.isNotEmpty)
                _MetaItem(label: ksDesignerLabel, value: project.designer!),
            ],
          ),
        ],
        const SizedBox(height: s20),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            height: isMobile ? 190 : 300,
            width: double.infinity,
            child: _buildCover(context),
          ),
        ),
        const SizedBox(height: s24),
        const _SectionHeading(text: ksOverview),
        const SizedBox(height: s10),
        Text(
          project.portfolioDescription.isEmpty
              ? ksNoDescription
              : project.portfolioDescription,
          hyphens: Hyphens.hidden,
          style: textTheme.bodyMedium!.copyWith(
            color: kWhite.withValues(alpha: 0.9),
            height: 1.75,
          ),
        ),
        if (tags.isNotEmpty) ...<Widget>[
          const SizedBox(height: s24),
          const _SectionHeading(text: ksTechStack),
          const SizedBox(height: s10),
          Wrap(
            spacing: s8,
            runSpacing: s8,
            children: <Widget>[
              for (final String tag in tags) _StackPill(label: tag),
            ],
          ),
        ],
        if (screens.isNotEmpty) ...<Widget>[
          const SizedBox(height: s24),
          const _SectionHeading(text: ksScreens),
          const SizedBox(height: s10),
          SizedBox(
            height: 112,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const ClampingScrollPhysics(),
              itemCount: screens.length,
              separatorBuilder: (_, __) => const SizedBox(width: s10),
              itemBuilder: (BuildContext context, int index) {
                return ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: SizedBox(
                    width: 180,
                    child: ColoredBox(
                      color: project.primaryColor.withValues(alpha: 0.22),
                      child: _buildImage(
                        context,
                        screens[index],
                        cacheWidth:
                            (180 * MediaQuery.devicePixelRatioOf(context))
                                .round(),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
        _buildActions(context),
        const SizedBox(height: s20),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              ksClose,
              style: textTheme.bodySmall!.copyWith(
                color: kLightGray,
                letterSpacing: 1,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCover(BuildContext context) {
    final String source =
        project.coverUrl.isNotEmpty ? project.coverUrl : project.image;
    final int cacheWidth = ((MediaQuery.sizeOf(context).width > 860
                ? 860
                : MediaQuery.sizeOf(context).width) *
            MediaQuery.devicePixelRatioOf(context))
        .round();

    return ColoredBox(
      color: project.primaryColor.withValues(alpha: 0.22),
      child: _buildImage(
        context,
        source,
        fallback: project.image,
        cacheWidth: cacheWidth,
      ),
    );
  }

  Widget _buildImage(
    BuildContext context,
    String source, {
    String? fallback,
    required int cacheWidth,
  }) {
    if (source.isEmpty) return _buildPlaceholder(context);

    final ImageProvider<Object> provider = source.startsWith('http')
        ? NetworkImage(source) as ImageProvider<Object>
        : AssetImage(source) as ImageProvider<Object>;

    return Image(
      image: ResizeImage(provider, width: cacheWidth),
      fit: BoxFit.cover,
      gaplessPlayback: true,
      errorBuilder: (BuildContext context, Object error, StackTrace? stack) {
        if (fallback != null && fallback.isNotEmpty && fallback != source) {
          return _buildImage(
            context,
            fallback,
            cacheWidth: cacheWidth,
          );
        }
        return _buildPlaceholder(context);
      },
    );
  }

  Widget _buildPlaceholder(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            Icons.image_not_supported_outlined,
            color: kWhite.withValues(alpha: 0.5),
            size: 28,
          ),
          const SizedBox(height: s8),
          Text(
            ksPreviewUnavailable,
            style: Theme.of(context).textTheme.bodySmall!.copyWith(
                  color: kWhite.withValues(alpha: 0.6),
                  letterSpacing: 1,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildActions(BuildContext context) {
    final bool showGithub = project.isPublic && project.gitHubUrl.isNotEmpty;
    final bool showLiveDemo = project.isLive && project.webUrl.isNotEmpty;
    final bool showPlayStore =
        project.isOnPlayStore && project.playStoreUrl.isNotEmpty;

    if (!showGithub && !showLiveDemo && !showPlayStore) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(top: s24),
      child: Wrap(
        spacing: s12,
        runSpacing: s12,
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
    );
  }
}

class _MetaItem extends StatelessWidget {
  const _MetaItem({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          label.toUpperCase(),
          style: textTheme.bodySmall!.copyWith(
            color: kWhite50,
            fontSize: 9,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: s4),
        Text(
          value,
          style: textTheme.bodySmall!.copyWith(
            color: kWhite,
            letterSpacing: 0.3,
          ),
        ),
      ],
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Text(
          text.toUpperCase(),
          style: Theme.of(context).textTheme.bodySmall!.copyWith(
                color: kCoralPink,
                letterSpacing: 3,
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(width: s12),
        Expanded(
          child: Divider(
            height: 1,
            color: kBorder,
          ),
        ),
      ],
    );
  }
}

class _StackPill extends StatelessWidget {
  const _StackPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: kSecondary.withValues(alpha: 0.1),
        border: Border.all(color: kSecondary.withValues(alpha: 0.5)),
        borderRadius: BorderRadius.circular(3),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: s10, vertical: s4),
        child: Text(
          label,
          style: Theme.of(context).textTheme.bodySmall!.copyWith(
                color: kSecondary,
                letterSpacing: 0.6,
                fontSize: 11,
              ),
        ),
      ),
    );
  }
}
