import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/app/app.dart';
import 'package:personal_portfolio/extensions/context_ex.dart';
import 'package:personal_portfolio/ui/common/constants.dart';
import 'package:personal_portfolio/ui/views/home/home_viewmodel.dart';
import 'package:personal_portfolio/ui/views/projects/widgets/project_detail_dialog.dart';
import 'package:personal_portfolio/ui/widgets/content_container.dart';
import 'package:personal_portfolio/ui/widgets/portfolio_navigation.dart';
import 'package:personal_portfolio/ui/widgets/portfolio_panel.dart';
import 'package:personal_portfolio/ui/widgets/project_image.dart';
import 'package:personal_portfolio/ui/widgets/reveal_on_scroll.dart';
import 'package:personal_portfolio/model/project_item_data.dart';

/// Curated bridge to the full project archive; same data source.
class FeaturedWorkSection extends StatelessWidget {
  const FeaturedWorkSection({super.key, required this.viewModel});

  final HomeViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final List<ProjectItemData> projects = viewModel.featuredProjects;

    if (projects.isEmpty) {
      return viewModel.isLoadingFeatured
          ? const _FeaturedSkeleton()
          : const SizedBox.shrink();
    }

    final TextTheme textTheme = Theme.of(context).textTheme;

    return ContentContainer(
      padding: const EdgeInsets.only(top: s16, bottom: s64),
      child: RevealOnScroll(
        rise: s32,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: s24,
              runSpacing: s8,
              children: <Widget>[
                const SectionLabel(text: ksSelectedWork),
                Text(
                  '${projects.length.toString().padLeft(2, '0')} '
                  '${projects.length == 1 ? 'PROJECT' : 'PROJECTS'}',
                  style: textTheme.bodySmall!.copyWith(
                    color: kInkSubtle,
                    letterSpacing: 1.6,
                  ),
                ),
              ],
            ),
            const SizedBox(height: s16),
            Text(
              ksHomeWorkTitle,
              style: textTheme.displaySmall!.copyWith(color: kInk),
            ),
            const SizedBox(height: s12),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: Text(
                ksHomeWorkIntro,
                style: textTheme.bodyMedium!.copyWith(color: kInkMuted),
              ),
            ),
            const SizedBox(height: s32),
            LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final double width = constraints.maxWidth;
                final bool wideLead = width >= 800;
                final bool twoUp = width >= 600;
                final bool compact = width < 600;

                Widget card(ProjectItemData project, int index) {
                  return _FeaturedProject(
                    project: project,
                    index: index,
                    wide: false,
                    compact: compact,
                    onTap: () => ProjectDetailDialog.show(context, project),
                  );
                }

                final List<Widget> rest = <Widget>[
                  for (int i = 1; i < projects.length; i++)
                    card(projects[i], i + 1),
                ];

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    _FeaturedProject(
                      project: projects.first,
                      index: 1,
                      wide: wideLead,
                      compact: compact,
                      onTap: () => ProjectDetailDialog.show(
                        context,
                        projects.first,
                      ),
                    ),
                    if (rest.isNotEmpty) ...<Widget>[
                      const SizedBox(height: s20),
                      if (twoUp)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            for (int i = 0; i < rest.length; i++) ...<Widget>[
                              if (i > 0) const SizedBox(width: s20),
                              Expanded(child: rest[i]),
                            ],
                          ],
                        )
                      else
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            for (int i = 0; i < rest.length; i++) ...<Widget>[
                              if (i > 0) const SizedBox(height: s20),
                              rest[i],
                            ],
                          ],
                        ),
                    ],
                  ],
                );
              },
            ),
            const SizedBox(height: s28),
            _ViewAllAction(
              onTap: () => PortfolioNavigation.to(context, Routes.projectsView),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeaturedProject extends StatefulWidget {
  const _FeaturedProject({
    required this.project,
    required this.index,
    required this.wide,
    required this.compact,
    required this.onTap,
  });

  final ProjectItemData project;
  final int index;
  final bool wide;
  final bool compact;
  final VoidCallback onTap;

  @override
  State<_FeaturedProject> createState() => _FeaturedProjectState();
}

class _FeaturedProjectState extends State<_FeaturedProject> {
  bool _hovered = false;
  bool _focused = false;

  void _setHovered(bool value) {
    if (_hovered == value) return;
    setState(() => _hovered = value);
  }

  void _setFocused(bool value) {
    if (_focused == value) return;
    setState(() => _focused = value);
  }

  @override
  Widget build(BuildContext context) {
    final bool active = _hovered || _focused;
    final Duration duration =
        context.reduceMotion ? Duration.zero : durationHover;

    final ProjectItemData project = widget.project;
    final List<String> details = <String>[
      if (project.subtitle.isNotEmpty) project.subtitle,
      if (project.category.isNotEmpty) project.category,
      if (project.platform.isNotEmpty) project.platform,
      if (project.technologyTags.isNotEmpty) project.technologyTags.join(', '),
    ];
    final String label = <String>[
      '$ksCaseStudy: ${project.title}',
      ...details,
    ].join('. ');

    return Semantics(
      button: true,
      excludeSemantics: true,
      label: label,
      onTap: widget.onTap,
      child: AnimatedContainer(
        duration: duration,
        curve: kStandardCurve,
        decoration: BoxDecoration(
          color: active ? kSurfaceHover : kSurface,
          borderRadius: BorderRadius.circular(s12),
          border: Border.all(
            color: active ? kGold.withValues(alpha: 0.7) : kBorder,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Material(
          color: kTransparent,
          child: InkWell(
            onTap: widget.onTap,
            onHover: _setHovered,
            onFocusChange: _setFocused,
            splashColor: kGold.withValues(alpha: 0.08),
            highlightColor: kTransparent,
            focusColor: kGold.withValues(alpha: 0.06),
            child: widget.wide
                ? _WideBody(
                    project: widget.project,
                    index: widget.index,
                    hovered: active,
                  )
                : _CardBody(
                    project: widget.project,
                    index: widget.index,
                    compact: widget.compact,
                    hovered: active,
                  ),
          ),
        ),
      ),
    );
  }
}

class _WideBody extends StatelessWidget {
  const _WideBody({
    required this.project,
    required this.index,
    required this.hovered,
  });

  final ProjectItemData project;
  final int index;
  final bool hovered;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Expanded(
          flex: 6,
          child: AspectRatio(
            aspectRatio: 3 / 2,
            child: _ProjectVisual(
              project: project,
              hovered: hovered,
              cacheWidth: 900,
            ),
          ),
        ),
        Expanded(
          flex: 5,
          child: Padding(
            padding: const EdgeInsets.all(s32),
            child: _CardCopy(project: project, index: index),
          ),
        ),
      ],
    );
  }
}

class _CardBody extends StatelessWidget {
  const _CardBody({
    required this.project,
    required this.index,
    required this.compact,
    required this.hovered,
  });

  final ProjectItemData project;
  final int index;
  final bool compact;
  final bool hovered;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        AspectRatio(
          aspectRatio: 16 / 10,
          child: _ProjectVisual(
            project: project,
            hovered: hovered,
            cacheWidth: compact ? 640 : 560,
          ),
        ),
        Padding(
          padding: EdgeInsets.all(compact ? s20 : s24),
          child: _CardCopy(project: project, index: index),
        ),
      ],
    );
  }
}

class _CardCopy extends StatelessWidget {
  const _CardCopy({required this.project, required this.index});

  final ProjectItemData project;
  final int index;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        _ProjectMeta(project: project, index: index),
        const SizedBox(height: s10),
        Text(
          project.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: textTheme.headlineSmall!.copyWith(color: kInk),
        ),
        if (project.subtitle.isNotEmpty) ...<Widget>[
          const SizedBox(height: s6),
          Text(
            project.subtitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodyMedium!.copyWith(color: kInkMuted),
          ),
        ],
        const SizedBox(height: s16),
        _FeaturedFooter(project: project),
      ],
    );
  }
}

class _ProjectVisual extends StatelessWidget {
  const _ProjectVisual({
    required this.project,
    required this.hovered,
    required this.cacheWidth,
  });

  final ProjectItemData project;
  final bool hovered;
  final int cacheWidth;

  @override
  Widget build(BuildContext context) {
    final String source =
        project.coverUrl.isNotEmpty ? project.coverUrl : project.image;
    final String fallback =
        project.coverUrl.isNotEmpty && project.image != project.coverUrl
            ? project.image
            : '';

    return ClipRect(
      child: ColoredBox(
        color: Color.alphaBlend(
          project.primaryColor.withValues(alpha: 0.16),
          kSurfaceElevated,
        ),
        child: AnimatedScale(
          scale: hovered ? 1.025 : 1,
          duration: context.reduceMotion ? Duration.zero : durationReveal,
          curve: kStandardCurve,
          child: ExcludeSemantics(
            child: ProjectImage(
              source: source,
              fallback: fallback,
              cacheWidth: cacheWidth,
              fit: BoxFit.cover,
              placeholder: const ProjectImagePlaceholder(),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProjectMeta extends StatelessWidget {
  const _ProjectMeta({required this.project, required this.index});

  final ProjectItemData project;
  final int index;

  @override
  Widget build(BuildContext context) {
    final TextStyle style = Theme.of(context).textTheme.bodySmall!.copyWith(
          color: kInkSubtle,
          letterSpacing: 1.2,
        );

    return Row(
      children: <Widget>[
        Text(
          index.toString().padLeft(2, '0'),
          style: style.copyWith(
            color: kGold,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(width: s10),
        Expanded(
          child: Text(
            <String>[project.category, project.platform]
                .where((String value) => value.isNotEmpty)
                .join(' / ')
                .toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style,
          ),
        ),
      ],
    );
  }
}

class _FeaturedFooter extends StatelessWidget {
  const _FeaturedFooter({required this.project});

  final ProjectItemData project;

  @override
  Widget build(BuildContext context) {
    final List<String> tags = project.technologyTags.take(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (tags.isNotEmpty) ...<Widget>[
          Wrap(
            spacing: s8,
            runSpacing: s6,
            children: <Widget>[
              for (final String tag in tags)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: s8,
                    vertical: s3,
                  ),
                  decoration: BoxDecoration(
                    color: kSage.withValues(alpha: 0.09),
                    border: Border.all(
                      color: kSage.withValues(alpha: 0.32),
                    ),
                    borderRadius: BorderRadius.circular(s4),
                  ),
                  child: Text(
                    tag,
                    style: Theme.of(context).textTheme.bodySmall!.copyWith(
                          color: kSage,
                          fontSize: 11,
                          letterSpacing: 0.4,
                        ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: s16),
        ],
        Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Flexible(
              child: Text(
                ksCaseStudy,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall!.copyWith(
                      color: kInk,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.6,
                    ),
              ),
            ),
            const SizedBox(width: s8),
            Icon(
              Icons.arrow_outward_rounded,
              size: s14,
              color: kGold,
            ),
          ],
        ),
      ],
    );
  }
}

class _ViewAllAction extends StatefulWidget {
  const _ViewAllAction({required this.onTap});

  final VoidCallback onTap;

  @override
  State<_ViewAllAction> createState() => _ViewAllActionState();
}

class _ViewAllActionState extends State<_ViewAllAction> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: InkWell(
        onTap: widget.onTap,
        onHover: (bool value) => setState(() => _hovered = value),
        borderRadius: BorderRadius.circular(s4),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: s44),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: s10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Flexible(
                  child: Text(
                    'View all projects',
                    style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                          color: _hovered ? kGold : kInk,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
                const SizedBox(width: s8),
                AnimatedSlide(
                  offset: _hovered ? const Offset(0.2, 0) : Offset.zero,
                  duration:
                      context.reduceMotion ? Duration.zero : durationHover,
                  curve: kStandardCurve,
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    size: s16,
                    color: _hovered ? kGold : kInk,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FeaturedSkeleton extends StatelessWidget {
  const _FeaturedSkeleton();

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return ContentContainer(
      padding: const EdgeInsets.only(top: s16, bottom: s64),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionLabel(text: ksSelectedWork),
          const SizedBox(height: s16),
          Text(ksHomeWorkTitle, style: textTheme.displaySmall),
          const SizedBox(height: s12),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Text(
              ksHomeWorkIntro,
              style: textTheme.bodyMedium!.copyWith(color: kInkMuted),
            ),
          ),
          const SizedBox(height: s32),
          Semantics(
            liveRegion: true,
            excludeSemantics: true,
            label: ksLoadingProjects,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: s24,
                vertical: s32,
              ),
              decoration: BoxDecoration(
                color: kSurface,
                borderRadius: BorderRadius.circular(s12),
                border: Border.all(color: kBorder),
              ),
              child: Text(
                ksLoadingProjects,
                style: textTheme.bodySmall!.copyWith(
                  color: kInkMuted,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
