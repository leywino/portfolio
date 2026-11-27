import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/extensions/extensions.dart';
import 'package:personal_portfolio/ui/common/constants.dart';
import 'package:personal_portfolio/ui/widgets/custom_button.dart';
import 'package:personal_portfolio/ui/widgets/project_image.dart';
import 'package:personal_portfolio/ui/widgets/project_item.dart';
import 'package:personal_portfolio/ui/common/responsive.dart';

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
      tablet: 680,
      desktop: 880,
    );

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: EdgeInsets.symmetric(
        horizontal: isMobile ? s12 : s64,
        vertical: isMobile ? s12 : s40,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: maxWidth,
          maxHeight: MediaQuery.sizeOf(context).height * 0.92,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: kSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: kBorder),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: kBlack.withValues(alpha: 0.55),
                blurRadius: 40,
                offset: const Offset(0, 20),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                _buildTopBar(context, isMobile: isMobile),
                Flexible(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      isMobile ? s20 : s32,
                      isMobile ? s20 : s28,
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
        color: kSurfaceElevated,
        border: Border(
          bottom: BorderSide(color: kBorder),
        ),
      ),
      child: Row(
        children: <Widget>[
          Container(width: s16, height: s2, color: kGold),
          const SizedBox(width: s8),
          Expanded(
            child: Text(
              project.category.isEmpty
                  ? ksProjects.toUpperCase()
                  : '${ksCaseStudy.toUpperCase()}  /  '
                      '${project.category.toUpperCase()}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.bodySmall!.copyWith(
                color: kGold,
                letterSpacing: 1.8,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close_rounded, size: s20),
            color: kInkMuted,
            hoverColor: kGold.withValues(alpha: 0.12),
            tooltip: ksClose,
          ),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context, {required bool isMobile}) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final List<String> tags = <String>{
      if (project.platform.isNotEmpty) project.platform,
      ...project.technologyTags,
    }.toList(growable: false);
    final List<String> screens = project.projectAssets
        .where((String asset) => asset.isNotEmpty)
        .toList(growable: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          project.title.isEmpty ? ksUntitledProject : project.title,
          style: textTheme.titleSmall!.copyWith(
            color: kInk,
            fontSize: isMobile ? 25 : 32,
            height: 1.15,
            letterSpacing: -0.5,
          ),
        ),
        if (project.subtitle.isNotEmpty) ...<Widget>[
          const SizedBox(height: s8),
          Text(
            project.subtitle,
            hyphens: Hyphens.hidden,
            style: textTheme.bodyMedium!.copyWith(
              color: kInkMuted,
              height: 1.55,
            ),
          ),
        ],
        if (project.platform.isNotEmpty ||
            project.designer != null) ...<Widget>[
          const SizedBox(height: s20),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: s14,
              vertical: s12,
            ),
            decoration: BoxDecoration(
              color: kSurfaceElevated,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: kBorder),
            ),
            child: Wrap(
              spacing: s28,
              runSpacing: s12,
              children: <Widget>[
                if (project.platform.isNotEmpty)
                  _MetaItem(label: ksPlatformLabel, value: project.platform),
                if (project.designer != null && project.designer!.isNotEmpty)
                  _MetaItem(label: ksDesignerLabel, value: project.designer!),
              ],
            ),
          ),
        ],
        const SizedBox(height: s20),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border.all(color: kBorder),
              borderRadius: BorderRadius.circular(10),
            ),
            child: SizedBox(
              height: isMobile ? 200 : 320,
              width: double.infinity,
              child: _buildCover(context),
            ),
          ),
        ),
        const SizedBox(height: s28),
        const _SectionHeading(text: ksOverview),
        const SizedBox(height: s10),
        Text(
          project.portfolioDescription.isEmpty
              ? ksNoDescription
              : project.portfolioDescription,
          hyphens: Hyphens.hidden,
          style: textTheme.bodyMedium!.copyWith(
            color: kInkMuted,
            height: 1.75,
            fontSize: isMobile ? 13 : 14,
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
            height: 132,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const ClampingScrollPhysics(),
              itemCount: screens.length,
              separatorBuilder: (_, __) => const SizedBox(width: s10),
              itemBuilder: (BuildContext context, int index) {
                final int cacheWidth =
                    (200 * MediaQuery.devicePixelRatioOf(context)).round();
                return Container(
                  width: 200,
                  decoration: BoxDecoration(
                    color: kSurfaceElevated,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: kBorder),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: ProjectImage(
                    source: screens[index],
                    fallback: project.image,
                    cacheWidth: cacheWidth,
                    placeholder: const ProjectImagePlaceholder(),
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
                color: kInkMuted,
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
    final int cacheWidth = ((MediaQuery.sizeOf(context).width > 880
                ? 880
                : MediaQuery.sizeOf(context).width) *
            MediaQuery.devicePixelRatioOf(context))
        .round();

    return ColoredBox(
      color: project.primaryColor.withValues(alpha: 0.18),
      child: ProjectImage(
        source: source,
        fallback: project.image,
        cacheWidth: cacheWidth,
        placeholder: const ProjectImagePlaceholder(),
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
              defaultBorderColor: kSage,
              defaultBoxShadowColor: kSage,
              defaultTextColor: kSage,
              hoverBackgroundColor: kSage,
              hoverTextColor: kGround,
            ),
          if (showPlayStore)
            CustomButton(
              onTap: () => project.playStoreUrl.launchWebsite(),
              text: ksPlayStore,
              defaultBorderColor: kCoral,
              defaultBoxShadowColor: kCoral,
              defaultTextColor: kCoral,
              hoverBackgroundColor: kCoral,
              hoverTextColor: kGround,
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
            color: kInkSubtle,
            fontSize: 9,
            letterSpacing: 1.6,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: s4),
        Text(
          value,
          style: textTheme.bodySmall!.copyWith(
            color: kInk,
            letterSpacing: 0.3,
            fontWeight: FontWeight.w600,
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
                color: kGold,
                letterSpacing: 2.4,
                fontWeight: FontWeight.w700,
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
        color: kSage.withValues(alpha: 0.08),
        border: Border.all(color: kSage.withValues(alpha: 0.4)),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: s10, vertical: s5),
        child: Text(
          label,
          style: Theme.of(context).textTheme.bodySmall!.copyWith(
                color: kSage,
                letterSpacing: 0.5,
                fontSize: 11,
                height: 1.2,
              ),
        ),
      ),
    );
  }
}
