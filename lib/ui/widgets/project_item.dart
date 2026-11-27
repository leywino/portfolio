import 'dart:developer';

import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/extensions/context_ex.dart';

import '../common/constants.dart';

class ProjectItemData {
  ProjectItemData({
    required this.title,
    required this.image,
    required this.coverUrl,
    required this.subtitle,
    required this.portfolioDescription,
    required this.platform,
    required this.primaryColor,
    required this.category,
    this.designer,
    this.projectAssets = const [],
    this.imageSize,
    this.technologyUsed,
    this.isPublic = false,
    this.isOnPlayStore = false,
    this.isLive = false,
    this.gitHubUrl = "",
    this.hasBeenReleased = true,
    this.playStoreUrl = "",
    this.webUrl = "",
    this.navTitleColor = kGrey,
    this.navSelectedTitleColor = kBlack,
    this.appLogoColor = kBlack,
  });

  factory ProjectItemData.fromJson(Map<String, dynamic> json) {
    String readRequiredString(String key) {
      final dynamic value = json[key];
      if (value is String) return value;
      log(
        'ProjectItemData.fromJson: missing required string "$key", '
        'defaulting to an empty string',
        name: 'ProjectItemData',
      );
      return "";
    }

    String readString(String key, {String fallback = ""}) {
      final dynamic value = json[key];
      return value is String ? value : fallback;
    }

    String? readNullableString(String key) {
      final dynamic value = json[key];
      return value is String ? value : null;
    }

    bool readBool(String key, {bool fallback = false}) {
      final dynamic value = json[key];
      return value is bool ? value : fallback;
    }

    final dynamic projectAssets = json['projectAssets'];
    final dynamic imageSize = json['imageSize'];

    return ProjectItemData(
      title: readRequiredString('title'),
      image: readRequiredString('image'),
      coverUrl: readRequiredString('coverUrl'),
      subtitle: readRequiredString('subtitle'),
      portfolioDescription: readRequiredString('portfolioDescription'),
      platform: readRequiredString('platform'),
      category: readRequiredString('category'),
      primaryColor: _colorFromJson(json['primaryColor']) ?? kBlack,
      navTitleColor: _colorFromJson(json['navTitleColor']) ?? kGrey,
      navSelectedTitleColor:
          _colorFromJson(json['navSelectedTitleColor']) ?? kBlack,
      appLogoColor: _colorFromJson(json['appLogoColor']) ?? kBlack,
      designer: readNullableString('designer'),
      technologyUsed: readNullableString('technologyUsed'),
      projectAssets: projectAssets is List
          ? projectAssets.whereType<String>().toList()
          : const [],
      imageSize: imageSize is num ? imageSize.toDouble() : null,
      isPublic: readBool('isPublic'),
      hasBeenReleased: readBool('hasBeenReleased', fallback: true),
      gitHubUrl: readString('gitHubUrl'),
      isOnPlayStore: readBool('isOnPlayStore'),
      playStoreUrl: readString('playStoreUrl'),
      isLive: readBool('isLive'),
      webUrl: readString('webUrl'),
    );
  }

  final Color primaryColor;
  final Color navTitleColor;
  final Color navSelectedTitleColor;
  final Color appLogoColor;
  final String image;
  final String coverUrl;
  final String category;
  final List<String> projectAssets;
  final String portfolioDescription;
  final double? imageSize;
  final String title;
  final String subtitle;
  final String platform;
  final String? designer;
  final bool isPublic;
  final bool hasBeenReleased;
  final String gitHubUrl;
  final bool isOnPlayStore;
  final String playStoreUrl;
  final bool isLive;
  final String webUrl;
  final String? technologyUsed;

  /// Parsed once per instance instead of on every card rebuild.
  late final List<String> technologyTags = _parseTechnologyTags(technologyUsed);

  Map<String, dynamic> toJson() => <String, dynamic>{
        'title': title,
        'image': image,
        'coverUrl': coverUrl,
        'subtitle': subtitle,
        'portfolioDescription': portfolioDescription,
        'platform': platform,
        'category': category,
        'primaryColor': _colorToHex(primaryColor),
        'navTitleColor': _colorToHex(navTitleColor),
        'navSelectedTitleColor': _colorToHex(navSelectedTitleColor),
        'appLogoColor': _colorToHex(appLogoColor),
        'designer': designer,
        'projectAssets': projectAssets,
        'imageSize': imageSize,
        'technologyUsed': technologyUsed,
        'isPublic': isPublic,
        'hasBeenReleased': hasBeenReleased,
        'gitHubUrl': gitHubUrl,
        'isOnPlayStore': isOnPlayStore,
        'playStoreUrl': playStoreUrl,
        'isLive': isLive,
        'webUrl': webUrl,
      };
}

List<String> _parseTechnologyTags(String? value) {
  if (value == null) return const <String>[];
  final Iterable<String> tags = value
      .split(',')
      .map((String tag) => tag.trim())
      .where((String tag) => tag.isNotEmpty);
  return List<String>.unmodifiable(tags);
}

String _colorToHex(Color color) =>
    '#${color.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase()}';

Color? _colorFromJson(dynamic value) {
  if (value is! String) return null;
  final String hex = value
      .trim()
      .replaceFirst('#', '')
      .replaceFirst('0x', '')
      .replaceFirst('0X', '');
  if (hex.length == 6) {
    final int? parsed = int.tryParse('FF$hex', radix: 16);
    return parsed == null ? null : Color(parsed);
  }
  if (hex.length == 8) {
    final int? parsed = int.tryParse(hex, radix: 16);
    return parsed == null ? null : Color(parsed);
  }
  log(
    'ProjectItemData.fromJson: invalid color "$value"',
    name: 'ProjectItemData',
  );
  return null;
}

/// Large project card used on desktop and tablet.
class ProjectItemLg extends StatelessWidget {
  const ProjectItemLg({
    super.key,
    required this.projectNumber,
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    this.description = '',
    required this.containerColor,
    this.category,
    this.technologies = const <String>[],
    this.onTap,
    this.onLiveDemo,
    this.onSource,
    this.wide = false,
  });

  final String projectNumber;
  final String title;
  final String subtitle;
  final String description;
  final String imageUrl;
  final Color containerColor;
  final String? category;
  final List<String> technologies;
  final VoidCallback? onTap;
  final VoidCallback? onLiveDemo;
  final VoidCallback? onSource;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    return ProjectCard(
      projectNumber: projectNumber,
      title: title,
      subtitle: subtitle,
      description: description,
      imageUrl: imageUrl,
      containerColor: containerColor,
      category: category,
      technologies: technologies,
      onTap: onTap,
      onLiveDemo: onLiveDemo,
      onSource: onSource,
      compact: false,
      wide: wide,
    );
  }
}

/// Compact project card used on mobile.
class ProjectItemSm extends StatelessWidget {
  const ProjectItemSm({
    super.key,
    required this.projectNumber,
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    this.description = '',
    required this.containerColor,
    this.category,
    this.technologies = const <String>[],
    this.onTap,
    this.onLiveDemo,
    this.onSource,
  });

  final String projectNumber;
  final String title;
  final String subtitle;
  final String description;
  final String imageUrl;
  final Color containerColor;
  final String? category;
  final List<String> technologies;
  final VoidCallback? onTap;
  final VoidCallback? onLiveDemo;
  final VoidCallback? onSource;

  @override
  Widget build(BuildContext context) {
    return ProjectCard(
      projectNumber: projectNumber,
      title: title,
      subtitle: subtitle,
      description: description,
      imageUrl: imageUrl,
      containerColor: containerColor,
      category: category,
      technologies: technologies,
      onTap: onTap,
      onLiveDemo: onLiveDemo,
      onSource: onSource,
      compact: true,
    );
  }
}

/// Shared, responsive project card.
///
/// The card has a fixed height per breakpoint so a wrap layout stays aligned,
/// while the cover keeps a stable aspect ratio and the content column anchors
/// its actions to the bottom. Hover motion is transform/opacity/colour only.
class ProjectCard extends StatefulWidget {
  const ProjectCard({
    super.key,
    required this.projectNumber,
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    this.description = '',
    required this.containerColor,
    required this.compact,
    this.category,
    this.technologies = const <String>[],
    this.onTap,
    this.onLiveDemo,
    this.onSource,
    this.wide = false,
  });

  final String projectNumber;
  final String title;
  final String subtitle;
  final String description;
  final String imageUrl;
  final Color containerColor;
  final bool compact;
  final bool wide;
  final String? category;
  final List<String> technologies;
  final VoidCallback? onTap;
  final VoidCallback? onLiveDemo;
  final VoidCallback? onSource;

  @override
  State<ProjectCard> createState() => _ProjectCardState();
}

class _ProjectCardState extends State<ProjectCard> {
  static const Duration _hoverDuration = Duration(milliseconds: 240);
  static const Curve _hoverCurve = Curves.easeOutCubic;

  bool _isHovered = false;
  bool _isFocused = false;

  @override
  Widget build(BuildContext context) {
    final bool reduceMotion = context.reduceMotion;
    final Duration duration = reduceMotion ? Duration.zero : _hoverDuration;
    // Grow the card content with accessibility text scaling so the card
    // cannot clip its title, subtitle, tags and actions.
    final double textScale =
        (MediaQuery.textScalerOf(context).scale(14) / 14).clamp(1.0, 1.4);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool highlighted = _isHovered || _isFocused;

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;
        final bool wide = widget.wide && width >= 720;
        // Cover aspect drives the card height: a fixed height left a large
        // empty gap in narrower two-column tablet cards.
        final double coverHeight = (width * (widget.compact ? 0.62 : 0.58))
            .clamp(160.0, 420.0)
            .toDouble();
        final double contentHeight =
            (widget.compact ? 218 : 224) + (textScale - 1) * 220;
        final double height =
            wide ? 380 + (textScale - 1) * 220 : coverHeight + contentHeight;
        final double coverWidth = wide ? width * 0.46 : width;
        final int coverCacheWidth =
            (coverWidth * MediaQuery.devicePixelRatioOf(context))
                .round()
                .clamp(240, 1400);
        final double titleSize = wide
            ? 31
            : widget.compact
                ? 22
                : 26;
        final TextStyle titleStyle = textTheme.titleSmall!.copyWith(
          color: kInk,
          fontSize: titleSize,
          height: 1.2,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        );
        final TextStyle subtitleStyle = textTheme.bodyMedium!.copyWith(
          color: kInkMuted,
          fontSize: wide ? 14.5 : (widget.compact ? 12.5 : 13.5),
          height: 1.5,
          letterSpacing: 0.1,
        );

        final Widget cover = _ProjectCover(
          source: widget.imageUrl,
          projectNumber: widget.projectNumber,
          category: widget.category,
          accent: widget.containerColor,
          hovered: _isHovered,
          reduceMotion: reduceMotion,
          cacheWidth: coverCacheWidth,
        );

        final Widget content = Padding(
          padding: EdgeInsets.fromLTRB(
            wide ? s32 : s20,
            wide ? s28 : s16,
            wide ? s32 : s20,
            wide ? s24 : s16,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (wide) ...<Widget>[
                Text(
                  widget.category == null || widget.category!.isEmpty
                      ? 'CASE STUDY'
                      : widget.category!.toUpperCase(),
                  style: textTheme.bodySmall!.copyWith(
                    color: kGold,
                    letterSpacing: 2,
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: s16),
              ],
              Text(
                widget.title.isEmpty ? ksUntitledProject : widget.title,
                style: titleStyle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (widget.subtitle.isNotEmpty) ...<Widget>[
                const SizedBox(height: s6),
                Text(
                  widget.subtitle,
                  hyphens: Hyphens.hidden,
                  style: subtitleStyle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              if (wide && widget.description.isNotEmpty) ...<Widget>[
                const SizedBox(height: s12),
                Text(
                  widget.description,
                  hyphens: Hyphens.hidden,
                  style: textTheme.bodyMedium!.copyWith(
                    color: kInkMuted,
                    fontSize: 13,
                    height: 1.55,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              if (widget.technologies.isNotEmpty) ...<Widget>[
                const SizedBox(height: s10),
                _TechTags(tags: widget.technologies),
              ],
              const Spacer(),
              Divider(height: 1, thickness: 1, color: kBorder),
              const SizedBox(height: s12),
              _CardActions(
                accent: kGold,
                hovered: _isHovered,
                reduceMotion: reduceMotion,
                onDetails: widget.onTap,
                onLiveDemo: widget.onLiveDemo,
                onSource: widget.onSource,
              ),
            ],
          ),
        );

        return Semantics(
          button: true,
          label: '${widget.title}. $ksCaseStudy',
          onTap: widget.onTap,
          child: AnimatedSlide(
            offset: _isHovered && !reduceMotion
                ? const Offset(0, -0.007)
                : Offset.zero,
            duration: duration,
            curve: _hoverCurve,
            child: AnimatedContainer(
              duration: duration,
              curve: _hoverCurve,
              height: height,
              width: double.infinity,
              decoration: BoxDecoration(
                color: kSurface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: highlighted ? kGold : kBorder,
                  width: 1.5,
                ),
                boxShadow: _isHovered && !reduceMotion
                    ? <BoxShadow>[
                        BoxShadow(
                          color: kBlack.withValues(alpha: 0.4),
                          blurRadius: 30,
                          offset: const Offset(0, 14),
                        ),
                        BoxShadow(
                          color: kGold.withValues(alpha: 0.08),
                          blurRadius: 40,
                          spreadRadius: 2,
                        ),
                      ]
                    : const <BoxShadow>[],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12.5),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: widget.onTap,
                    onHover: (bool hovering) {
                      if (_isHovered == hovering) return;
                      setState(() => _isHovered = hovering);
                    },
                    onFocusChange: (bool focused) {
                      if (_isFocused == focused) return;
                      setState(() => _isFocused = focused);
                    },
                    excludeFromSemantics: true,
                    mouseCursor: SystemMouseCursors.click,
                    splashColor: widget.containerColor.withValues(alpha: 0.08),
                    highlightColor: Colors.transparent,
                    hoverColor: Colors.transparent,
                    focusColor: kGold.withValues(alpha: 0.1),
                    child: wide
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              Expanded(flex: 11, child: cover),
                              Expanded(flex: 12, child: content),
                            ],
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              SizedBox(
                                height: coverHeight,
                                width: double.infinity,
                                child: cover,
                              ),
                              Expanded(child: content),
                            ],
                          ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ProjectCover extends StatefulWidget {
  const _ProjectCover({
    required this.source,
    required this.projectNumber,
    required this.category,
    required this.accent,
    required this.hovered,
    required this.reduceMotion,
    required this.cacheWidth,
  });

  final String source;
  final String projectNumber;
  final String? category;
  final Color accent;
  final bool hovered;
  final bool reduceMotion;
  final int cacheWidth;

  @override
  State<_ProjectCover> createState() => _ProjectCoverState();
}

class _ProjectCoverState extends State<_ProjectCover> {
  ImageProvider<Object>? _provider;

  @override
  void initState() {
    super.initState();
    _syncProvider();
  }

  @override
  void didUpdateWidget(covariant _ProjectCover oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.source != widget.source ||
        oldWidget.cacheWidth != widget.cacheWidth) {
      _syncProvider();
    }
  }

  /// Hover rebuilds used to allocate a fresh [AssetImage] + [ResizeImage] on
  /// every frame; the decoded provider is stable for a source/width pair.
  void _syncProvider() {
    if (widget.source.isEmpty) {
      _provider = null;
      return;
    }
    final ImageProvider<Object> provider = widget.source.startsWith('http')
        ? NetworkImage(widget.source) as ImageProvider<Object>
        : AssetImage(widget.source) as ImageProvider<Object>;
    _provider = ResizeImage(provider, width: widget.cacheWidth);
  }

  @override
  Widget build(BuildContext context) {
    final String source = widget.source;
    final Color accent = widget.accent;

    return RepaintBoundary(
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          ColoredBox(color: accent.withValues(alpha: 0.18)),
          if (source.isEmpty || _provider == null)
            _CoverFallback(accent: accent)
          else
            AnimatedScale(
              scale: widget.hovered && !widget.reduceMotion ? 1.035 : 1,
              duration: const Duration(milliseconds: 360),
              curve: Curves.easeOutCubic,
              child: Image(
                image: _provider!,
                fit: BoxFit.cover,
                filterQuality: FilterQuality.medium,
                gaplessPlayback: true,
                errorBuilder: (BuildContext context, Object error,
                        StackTrace? stackTrace) =>
                    _CoverFallback(accent: accent),
              ),
            ),
          // Bottom-to-top scrim keeps badges readable on any screenshot.
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[
                    Color(0x66000000),
                    Color(0x00000000),
                    Color(0x99000000),
                  ],
                  stops: <double>[0, 0.45, 1],
                ),
              ),
            ),
          ),
          Positioned(
            top: s12,
            left: s12,
            child: _CoverBadge(
              text: widget.projectNumber,
              accent: kGold,
            ),
          ),
          if (widget.category != null && widget.category!.isNotEmpty)
            Positioned(
              top: s12,
              right: s12,
              child: _CoverBadge(
                text: widget.category!.toUpperCase(),
                accent: kSage,
              ),
            ),
        ],
      ),
    );
  }
}

class _CoverBadge extends StatelessWidget {
  const _CoverBadge({required this.text, required this.accent});

  final String text;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: kDeepBlack.withValues(alpha: 0.78),
        border: Border.all(color: accent.withValues(alpha: 0.75)),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: s8, vertical: s4),
        child: Text(
          text,
          style: TextStyle(
            color: accent,
            fontSize: 10,
            letterSpacing: 1.4,
            fontWeight: FontWeight.w700,
            height: 1,
          ),
        ),
      ),
    );
  }
}

class _CoverFallback extends StatelessWidget {
  const _CoverFallback({required this.accent});

  final Color accent;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            accent.withValues(alpha: 0.32),
            kDeepBlack.withValues(alpha: 0.65),
          ],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.image_not_supported_outlined,
              color: kInk.withValues(alpha: 0.55),
              size: 26,
            ),
            const SizedBox(height: s8),
            Text(
              ksPreviewUnavailable,
              style: TextStyle(
                color: kInk.withValues(alpha: 0.65),
                fontSize: 11,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TechTags extends StatelessWidget {
  const _TechTags({
    required this.tags,
  });

  final List<String> tags;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: s6,
      runSpacing: s6,
      children: <Widget>[
        // Full labels wrap inside the pill row. Slicing the string to a fixed
        // character count produced "Clean Architec…" at ordinary text scales.
        for (final String tag in tags) _TechPill(tag: tag, accent: kSage),
      ],
    );
  }
}

class _TechPill extends StatelessWidget {
  const _TechPill({required this.tag, required this.accent});

  final String tag;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.12),
        border: Border.all(color: accent.withValues(alpha: 0.45)),
        borderRadius: BorderRadius.circular(3),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: s8, vertical: s3),
        child: Text(
          tag,
          style: TextStyle(
            color: kInk.withValues(alpha: 0.9),
            fontSize: 10,
            letterSpacing: 0.4,
            height: 1.2,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _CardActions extends StatelessWidget {
  const _CardActions({
    required this.accent,
    required this.hovered,
    required this.reduceMotion,
    required this.onDetails,
    required this.onLiveDemo,
    required this.onSource,
  });

  final Color accent;
  final bool hovered;
  final bool reduceMotion;
  final VoidCallback? onDetails;
  final VoidCallback? onLiveDemo;
  final VoidCallback? onSource;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        // The details action owns the remaining width, so icon actions can
        // never squeeze its label into an ellipsis at phone widths.
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: InkWell(
              onTap: onDetails,
              borderRadius: BorderRadius.circular(4),
              mouseCursor: SystemMouseCursors.click,
              excludeFromSemantics: true,
              focusColor: kGold.withValues(alpha: 0.14),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: s44),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Flexible(
                      child: Text(
                        ksCaseStudy,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: kInk,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                    const SizedBox(width: s6),
                    AnimatedSlide(
                      offset: hovered && !reduceMotion
                          ? const Offset(0.25, 0)
                          : Offset.zero,
                      duration: const Duration(milliseconds: 240),
                      curve: Curves.easeOutCubic,
                      child: Icon(
                        Icons.arrow_forward,
                        size: 15,
                        color: kGold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (onLiveDemo != null)
          _CardIconAction(
            icon: Icons.open_in_new_rounded,
            tooltip: ksLiveDemo,
            onTap: onLiveDemo,
            accent: accent,
          ),
        if (onSource != null)
          _CardIconAction(
            icon: Icons.code_rounded,
            tooltip: ksViewOnGithub,
            onTap: onSource,
            accent: accent,
          ),
      ],
    );
  }
}

class _CardIconAction extends StatelessWidget {
  const _CardIconAction({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    required this.accent,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: s4),
      child: Tooltip(
        message: tooltip,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(4),
          excludeFromSemantics: true,
          focusColor: kGold.withValues(alpha: 0.14),
          child: Semantics(
            button: true,
            label: tooltip,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minWidth: s44,
                minHeight: s44,
              ),
              child: Icon(icon, size: 17, color: accent),
            ),
          ),
        ),
      ),
    );
  }
}
