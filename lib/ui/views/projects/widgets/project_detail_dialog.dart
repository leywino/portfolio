import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/extensions/extensions.dart';
import 'package:personal_portfolio/ui/common/constants.dart';
import 'package:personal_portfolio/ui/common/responsive.dart';
import 'package:personal_portfolio/ui/widgets/custom_button.dart';
import 'package:personal_portfolio/ui/widgets/project_image.dart';
import 'package:personal_portfolio/model/project_item_data.dart';

/// Responsive modal that shows the full details of a tapped project.
class ProjectDetailDialog extends StatefulWidget {
  const ProjectDetailDialog({super.key, required this.project});

  final ProjectItemData project;

  /// Opens [project] in a dismissible modal dialog.
  static Future<void> show(BuildContext context, ProjectItemData project) {
    final bool reduceMotion = context.reduceMotion;

    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierColor: kDeepBlack.withValues(alpha: 0.82),
      barrierLabel: ksClose,
      // The barrier fades with the sheet instead of snapping on.
      transitionDuration: reduceMotion ? Duration.zero : durationTransition,
      pageBuilder: (_, __, ___) => SafeArea(
        child: ProjectDetailDialog(project: project),
      ),
      transitionBuilder: (
        BuildContext context,
        Animation<double> animation,
        Animation<double> _,
        Widget child,
      ) {
        // Drive a curve without allocating a listener-owning animation.
        final Animation<double> eased = animation.drive(
          CurveTween(curve: Curves.easeOutCubic),
        );
        return FadeTransition(
          opacity: eased,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.965, end: 1).animate(eased),
            child: child,
          ),
        );
      },
    );
  }

  @override
  State<ProjectDetailDialog> createState() => _ProjectDetailDialogState();
}

class _ProjectDetailDialogState extends State<ProjectDetailDialog> {
  int _selectedScreen = 0;

  List<String> get _screens => widget.project.projectAssets
      .where((String asset) => asset.isNotEmpty)
      .toList(growable: false);

  @override
  void didUpdateWidget(covariant ProjectDetailDialog oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.project != widget.project) _selectedScreen = 0;
  }

  void _selectScreen(int index, int count) {
    if (index < 0 || index >= count || index == _selectedScreen) return;
    setState(() => _selectedScreen = index);
  }

  void _stepScreen(int delta, int count) {
    if (count < 2) return;
    final int next = (_selectedScreen + delta) % count;
    setState(() => _selectedScreen = next);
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
    final List<String> screens = _screens;
    final int selected = screens.isEmpty
        ? 0
        : _selectedScreen.clamp(0, screens.length - 1).toInt();

    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
            _stepScreen(-1, screens.length),
        const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
            _stepScreen(1, screens.length),
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            Navigator.of(context).maybePop(),
      },
      child: Focus(
        autofocus: true,
        child: Dialog(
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
                        child: Align(
                          alignment: Alignment.topLeft,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 760),
                            child: _buildBody(
                              context,
                              isMobile: isMobile,
                              screens: screens,
                              selected: selected,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context, {required bool isMobile}) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ProjectItemData project = widget.project;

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
            focusColor: kGold.withValues(alpha: 0.18),
            tooltip: ksClose,
          ),
        ],
      ),
    );
  }

  Widget _buildBody(
    BuildContext context, {
    required bool isMobile,
    required List<String> screens,
    required int selected,
  }) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ProjectItemData project = widget.project;
    final List<String> tags = <String>{
      if (project.platform.isNotEmpty) project.platform,
      ...project.technologyTags,
    }.toList(growable: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(
            project.title.isEmpty ? ksUntitledProject : project.title,
            style: textTheme.titleSmall!.copyWith(
              color: kInk,
              fontSize: isMobile ? 25 : 32,
              height: 1.15,
              letterSpacing: -0.5,
            ),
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
        if (screens.isEmpty)
          _buildCover(context)
        else
          _buildGallery(
            context,
            screens: screens,
            selected: selected,
            isMobile: isMobile,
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
        _buildActions(context),
        const SizedBox(height: s20),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () => Navigator.of(context).pop(),
            style: TextButton.styleFrom(
              minimumSize: const Size(s44, s44),
              foregroundColor: kInkMuted,
            ),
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

  Widget _buildGallery(
    BuildContext context, {
    required List<String> screens,
    required int selected,
    required bool isMobile,
  }) {
    final int count = screens.length;
    final bool reduceMotion = context.reduceMotion;
    final int cacheWidth =
        ((isMobile ? MediaQuery.sizeOf(context).width : 880) *
                MediaQuery.devicePixelRatioOf(context))
            .round()
            .clamp(320, 1200);

    final Widget preview = SizedBox(
      height: isMobile ? 190 : 300,
      width: double.infinity,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: widget.project.primaryColor.withValues(alpha: 0.18),
            border: Border.all(color: kBorder),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              AnimatedSwitcher(
                duration: reduceMotion ? Duration.zero : duration200,
                switchInCurve: Curves.easeOut,
                switchOutCurve: Curves.easeIn,
                child: SizedBox.expand(
                  child: ProjectImage(
                    key: ValueKey<String>(screens[selected]),
                    source: screens[selected],
                    fallback: widget.project.image,
                    cacheWidth: cacheWidth,
                    placeholder: const ProjectImagePlaceholder(),
                  ),
                ),
              ),
              if (count > 1) ...<Widget>[
                Align(
                  alignment: Alignment.centerLeft,
                  child: _GalleryArrow(
                    icon: Icons.chevron_left_rounded,
                    tooltip: ksPreviousScreenshot,
                    onTap: () => _stepScreen(-1, count),
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: _GalleryArrow(
                    icon: Icons.chevron_right_rounded,
                    tooltip: ksNextScreenshot,
                    onTap: () => _stepScreen(1, count),
                  ),
                ),
              ],
              if (count > 1)
                Positioned(
                  right: s10,
                  bottom: s10,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: kDeepBlack.withValues(alpha: 0.74),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: s8, vertical: s4),
                      child: Text(
                        '${(selected + 1).toString().padLeft(2, '0')}'
                        ' / ${count.toString().padLeft(2, '0')}',
                        style: Theme.of(context).textTheme.bodySmall!.copyWith(
                              color: kGold,
                              letterSpacing: 1.2,
                              fontWeight: FontWeight.w700,
                              height: 1,
                            ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );

    if (count < 2) return preview;

    final int thumbCacheWidth =
        (104 * MediaQuery.devicePixelRatioOf(context)).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        preview,
        const SizedBox(height: s12),
        SizedBox(
          height: 68,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const ClampingScrollPhysics(),
            itemCount: count,
            separatorBuilder: (_, __) => const SizedBox(width: s10),
            itemBuilder: (BuildContext context, int index) {
              final bool isSelected = index == selected;
              return Semantics(
                button: true,
                selected: isSelected,
                label: 'Screenshot ${index + 1} of $count',
                child: InkWell(
                  key: ValueKey<String>('project-screen-thumb-$index'),
                  onTap: () => _selectScreen(index, count),
                  borderRadius: BorderRadius.circular(6),
                  mouseCursor: SystemMouseCursors.click,
                  focusColor: kGold.withValues(alpha: 0.16),
                  child: AnimatedContainer(
                    duration: reduceMotion ? Duration.zero : duration150,
                    width: 104,
                    padding: const EdgeInsets.all(s2),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: isSelected ? kGold : kBorder,
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: ColoredBox(
                        color:
                            widget.project.primaryColor.withValues(alpha: 0.18),
                        child: ProjectImage(
                          source: screens[index],
                          fallback: widget.project.image,
                          cacheWidth: thumbCacheWidth,
                          placeholder: const ProjectImagePlaceholder(),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCover(BuildContext context) {
    final String source = widget.project.coverUrl.isNotEmpty
        ? widget.project.coverUrl
        : widget.project.image;
    final double width = MediaQuery.sizeOf(context).width;
    final int cacheWidth =
        ((width > 880 ? 880 : width) * MediaQuery.devicePixelRatioOf(context))
            .round()
            .clamp(320, 1400);

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(color: kBorder),
          borderRadius: BorderRadius.circular(10),
        ),
        child: SizedBox(
          height: MediaQuery.sizeOf(context).width < 600 ? 200 : 320,
          width: double.infinity,
          child: ColoredBox(
            color: widget.project.primaryColor.withValues(alpha: 0.18),
            child: ProjectImage(
              source: source,
              fallback: widget.project.image,
              cacheWidth: cacheWidth,
              placeholder: const ProjectImagePlaceholder(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActions(BuildContext context) {
    final ProjectItemData project = widget.project;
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

class _GalleryArrow extends StatelessWidget {
  const _GalleryArrow({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: s8),
      child: Tooltip(
        message: tooltip,
        child: Material(
          color: kDeepBlack.withValues(alpha: 0.62),
          shape: const CircleBorder(
            side: BorderSide(color: Color(0x44F5EFE6)),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            mouseCursor: SystemMouseCursors.click,
            focusColor: kGold.withValues(alpha: 0.2),
            child: SizedBox(
              width: s44,
              height: s44,
              child: Icon(icon, color: kInk, size: s24),
            ),
          ),
        ),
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
