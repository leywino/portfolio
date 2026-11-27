import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/ui/common/constants.dart';

/// Caches the decoded image provider for a source and target width.
///
/// The previous dialog code built a fresh `ResizeImage` for every image on
/// every parent rebuild, which defeated Flutter's image cache.
class ProjectImage extends StatefulWidget {
  const ProjectImage({
    super.key,
    required this.source,
    required this.placeholder,
    this.fallback = '',
    this.cacheWidth,
    this.fit = BoxFit.cover,
  });

  final String source;
  final String fallback;
  final int? cacheWidth;
  final BoxFit fit;
  final Widget placeholder;

  @override
  State<ProjectImage> createState() => _ProjectImageState();
}

class _ProjectImageState extends State<ProjectImage> {
  ImageProvider<Object>? _primary;
  ImageProvider<Object>? _fallback;
  int? _cacheWidth;
  String _source = '';
  String _fallbackSource = '';

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(covariant ProjectImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.source != widget.source ||
        oldWidget.fallback != widget.fallback ||
        oldWidget.cacheWidth != widget.cacheWidth) {
      _sync();
    }
  }

  void _sync() {
    _source = widget.source;
    _fallbackSource = widget.fallback;
    _cacheWidth = widget.cacheWidth;
    _primary = _providerFor(_source, _cacheWidth);
    _fallback = _providerFor(_fallbackSource, _cacheWidth);
  }

  static ImageProvider<Object>? _providerFor(String source, int? cacheWidth) {
    if (source.isEmpty) return null;
    final ImageProvider<Object> provider = source.startsWith('http')
        ? NetworkImage(source)
        : AssetImage(source) as ImageProvider<Object>;

    return cacheWidth == null
        ? provider
        : ResizeImage(provider, width: cacheWidth);
  }

  @override
  Widget build(BuildContext context) {
    final ImageProvider<Object>? primary = _primary;
    if (primary == null) return widget.placeholder;

    // The decoded raster is cached in its own layer: hover scales, dialog
    // switches and clipping can then repaint the parent without re-rasterizing
    // the image.
    return RepaintBoundary(
      child: Image(
        image: primary,
        fit: widget.fit,
        filterQuality: FilterQuality.medium,
        gaplessPlayback: true,
        errorBuilder:
            (BuildContext context, Object error, StackTrace? stackTrace) {
          final ImageProvider<Object>? fallback = _fallback;
          if (fallback == null || _fallbackSource == _source) {
            return widget.placeholder;
          }
          return Image(
            image: fallback,
            fit: widget.fit,
            filterQuality: FilterQuality.medium,
            gaplessPlayback: true,
            errorBuilder:
                (BuildContext context, Object error, StackTrace? stackTrace) =>
                    widget.placeholder,
          );
        },
      ),
    );
  }
}

/// Shared image fallback for project media.
class ProjectImagePlaceholder extends StatelessWidget {
  const ProjectImagePlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            Icons.image_not_supported_outlined,
            color: kInk.withValues(alpha: 0.45),
            size: s28,
          ),
          const SizedBox(height: s8),
          Text(
            ksPreviewUnavailable,
            style: Theme.of(context).textTheme.bodySmall!.copyWith(
                  color: kInkMuted,
                  letterSpacing: 0.8,
                ),
          ),
        ],
      ),
    );
  }
}
