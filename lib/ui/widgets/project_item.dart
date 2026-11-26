import 'dart:developer';

import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/extensions/extensions.dart';
import 'package:personal_portfolio/ui/widgets/animated_bubble_button.dart';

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

class ProjectData extends StatelessWidget {
  const ProjectData({
    super.key,
    required this.projectNumber,
    required this.title,
    required this.subtitle,
    required this.duration,
    this.curve = Curves.ease,
    this.projectNumberStyle,
    this.subtitleStyle,
    this.titleStyle,
    this.indicatorColor = kGrey,
    this.indicatorHeight = s1,
    this.indicatorWidth = s150,
    this.indicatorMargin,
    this.leadingMargin,
  });

  final String projectNumber;
  final String title;
  final String subtitle;
  final Color indicatorColor;
  final TextStyle? projectNumberStyle;
  final TextStyle? titleStyle;
  final TextStyle? subtitleStyle;
  final double indicatorWidth;
  final double indicatorHeight;
  final EdgeInsetsGeometry? indicatorMargin;
  final EdgeInsetsGeometry? leadingMargin;
  final Duration duration;
  final Curve curve;
  @override
  Widget build(BuildContext context) {
    return Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
    Container(
      margin: leadingMargin,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AnimatedContainer(
            width: indicatorWidth,
            height: indicatorHeight,
            margin: indicatorMargin,
            color: indicatorColor,
            duration: duration,
            curve: curve,
          ),
          horizontalSpaceTiny,
          Text(
            projectNumber,
            style: projectNumberStyle,
          ),
        ],
      ),
    ),
            horizontalSpaceLarge,
        // Flexible so long titles/subtitles wrap instead of overflowing on
        // narrow mobile cards.
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: titleStyle),
              verticalSpaceMedium,
              Text(subtitle, style: subtitleStyle),
            ],
          ),
        ),
          ],
        );
  }
}

// For rendering on bigger devices eg. tablets, desktops etc.
const double startWidthOfButton = 54;
const double heightOfButton = startWidthOfButton;
const double targetWidthOfButton = 200;
const double startWidthOfButtonMd = 44;
const double heightOfButtonMd = startWidthOfButtonMd;
const double targetWidthOfButtonMd = 160;

// For rendering on mobile devices
const double startWidthOfButtonSm = 40;
const double targetWidthSm = 160;
const double heightOfButtonSm = startWidthOfButtonSm;

class ProjectItemLg extends StatefulWidget {
  const ProjectItemLg({
    super.key,
    required this.projectNumber,
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    required this.containerColor,
    this.projectItemheight,
    this.subheight,
    this.coloredContainerHeight,
    this.coloredContainerWidth,
    this.buttonTitle = ksView,
    this.backgroundOnHoverColor = Colors.white,
    this.backgroundColor = Colors.white12,
    this.projectNumberStyle,
    this.subtitleStyle,
    this.titleStyle,
    this.duration = const Duration(milliseconds: 300),
    this.padding,
    this.onTap,
  });

  /// signifies the position of the project in the list
  final String projectNumber;

  /// text for the title of project (usually states the project name)
  final String title;

  /// text for the subtitle of project (usually describes the project or states the platform)
  final String subtitle;

  /// url or location for project image or cover
  final String imageUrl;

  /// text that shows on the button (defaults to view project)
  final String buttonTitle;

  /// style for the project number (signifies the position of the project in the list)
  final TextStyle? projectNumberStyle;

  /// style for the title
  final TextStyle? titleStyle;

  /// style for the subtitle
  final TextStyle? subtitleStyle;

  /// color of the container under the project item image. mostly contains the primary color used in the project
  final Color containerColor;

  /// initial background color of the project item
  final Color backgroundColor;

  /// background color of the project item when it is hovered on
  final Color backgroundOnHoverColor;
  final Duration duration;

  /// full height of the project item
  final double? projectItemheight;

  /// height of the portion that contains the title, subtitle and button
  final double? subheight;

  /// width of the colored container under the project image cover
  final double? coloredContainerWidth;

  /// height of the colored container under the project image cover
  final double? coloredContainerHeight;

  /// padding for the title & subtitle section of the project item
  final EdgeInsetsGeometry? padding;

  /// callback for when view project is tapped
  final GestureTapCallback? onTap;

  @override
  State<ProjectItemLg> createState() => _ProjectItemLgState();
}

class _ProjectItemLgState extends State<ProjectItemLg>
    with SingleTickerProviderStateMixin {
  bool _isHovering = false;
  late AnimationController _controller;
  late Animation<double> _imageSlideAnimation;
  bool _animationInitialized = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_animationInitialized) return;
    _animationInitialized = true;

    final double projectItemWidth = screenWidth(context);
    final double imageWidth = context.adaptive(
      projectItemWidth / 2.5,
      projectItemWidth / 4,
      projectItemWidth / 3,
    );
    // The animation is consumed by an [AnimatedBuilder] around the image only,
    // so ticks no longer rebuild the whole card.
    _imageSlideAnimation = Tween<double>(
      begin: context.adaptive(
        -imageWidth * 2.2,
        -imageWidth * 1.8,
        -imageWidth * 2.2,
      ),
      end: 0.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.fastOutSlowIn));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _mouseEnter(bool hovering) {
    if (hovering) {
      setState(() {
        _isHovering = hovering;
        _controller.forward();
      });
    } else {
      setState(() {
        _isHovering = hovering;
        _controller.reverse();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // width of the project item - it takes the entire width of the device
    double projectItemWidth = screenWidth(context);
    // height of the overall project item - it defaults to 40% of the height of the device
    double projectItemHeight = widget.projectItemheight ??
        assignHeight(
          context,
          0.4,
        );
    // it defaults to 75% of the height of the full [projectItemHeight]
    double subheight = widget.subheight ?? (3 / 4 * projectItemHeight);
    // defaults to 80% of the height of the [subheight]
    double containerHeight = widget.coloredContainerHeight ?? (subheight * 0.8);
    // defaults to 25% of the width of the screen on large screens
    double containerWidth = widget.coloredContainerWidth ??
        context.adaptive(
          assignWidth(context, 0.25),
          assignWidth(context, 0.25),
          assignWidth(context, 0.33),
        );
    // computes the position of the button, positions the button in the middle
    // of the container using subheight as it's height
    double positionOfButton = (subheight / 2) - startWidthOfButton;
    // computes the position of the colored container, positions the container in the middle
    // of the button
    double positionOfColoredContainer = positionOfButton + (heightOfButton / 2);
    // width of project cover - takes 1/3 of the width of the screen
    double imageWidth = context.adaptive(
      projectItemWidth / 2.5,
      projectItemWidth / 4,
      projectItemWidth / 3,
    );
    double buttonWidth = context.adaptive(
      startWidthOfButtonMd,
      startWidthOfButton,
      startWidthOfButtonMd,
    );
    double buttonTargetWidth = context.adaptive(
      targetWidthOfButtonMd,
      targetWidthOfButton,
      targetWidthOfButtonMd,
    );
    TextTheme textTheme = Theme.of(context).textTheme;
    // textStyle for button for viewing project
    TextStyle? buttonStyle = textTheme.bodyLarge?.copyWith(
      color: kBlack,
      fontSize: context.adaptive(
        s14,
        s16,
        s14,
      ),
      fontWeight: FontWeight.w500,
    );
    // textStyle for the current number or position of project in the list
    TextStyle? defaultNumberStyle = widget.projectNumberStyle ??
        textTheme.titleMedium?.copyWith(
          fontSize: _isHovering ? s20 : s16,
          color: kGrey,
          fontWeight: _isHovering ? FontWeight.w400 : FontWeight.w300,
        );
    // textStyle for the title or name of the project
    TextStyle? defaultTitleStyle = widget.titleStyle ??
        textTheme.titleMedium?.copyWith(
          color: kBlack,
          fontSize: context.adaptive(
            s24,
            s36,
            s30,
          ),
        );
    // textStyle for the subtitle (describing project platform) of the project
    TextStyle? defaultSubtitleStyle = widget.subtitleStyle ??
        textTheme.bodyLarge?.copyWith(
          // kWhite instead of kGrey: readable on the translucent card surface.
          color: kWhite,
          fontSize: 13,
          fontWeight: FontWeight.w400,
          letterSpacing: 2.5,
          // fontWeight: FontWeight.w500,
        );
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (e) => _mouseEnter(true),
      onExit: (e) => _mouseEnter(false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: SizedBox(
          height: projectItemHeight,
          width: projectItemWidth,
          child: Stack(
            children: [
              Container(
                width: projectItemWidth,
                height: subheight,
                padding: widget.padding ?? EdgeInsets.only(top: subheight / 4),
                color: _isHovering
                    ? widget.backgroundOnHoverColor
                    : widget.backgroundColor,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Flexible(
                      child: AnimatedOpacity(
                        opacity: _isHovering ? 1.0 : 0.5,
                        duration: widget.duration,
                        child: ProjectData(
                          duration: const Duration(milliseconds: 400),
                          projectNumber: widget.projectNumber,
                          indicatorWidth: _isHovering
                              ? assignWidth(context, 0.18)
                              : assignWidth(context, 0.12),
                          leadingMargin: EdgeInsets.only(
                            top: (defaultTitleStyle!.fontSize! -
                                    defaultNumberStyle!.fontSize!) /
                                2.5, // computes margin dynamically based on the title and defaultNumber Size
                            right: s8,
                          ),
                          indicatorMargin: EdgeInsets.only(
                            top: defaultNumberStyle.fontSize! / 2.5,
                            right: s8,
                          ),
                          title: widget.title,
                          subtitle: widget.subtitle,
                          subtitleStyle: defaultSubtitleStyle,
                          titleStyle: defaultTitleStyle,
                          projectNumberStyle: defaultNumberStyle,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                top: positionOfColoredContainer,
                right: assignWidth(context, 0.1),
                child: AnimatedContainer(
                  width: _isHovering ? containerWidth : 0,
                  color: widget.containerColor,
                  duration: const Duration(milliseconds: 450),
                  height: containerHeight,
                  curve: Curves.fastOutSlowIn,
                ),
              ),
              Positioned(
                right: 0,
                child: AnimatedBuilder(
                  animation: _imageSlideAnimation,
                  child: Image.asset(
                    widget.imageUrl,
                    width: imageWidth,
                    height: containerHeight,
                    fit: BoxFit.cover,
                    cacheWidth: (imageWidth *
                            MediaQuery.devicePixelRatioOf(context))
                        .round(),
                  ),
                  builder: (BuildContext context, Widget? child) {
                    return Transform(
                      origin: Offset(_imageSlideAnimation.value, 0),
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, 0.0095)
                        ..rotateY(0.075),
                      child: child,
                    );
                  },
                ),
              ),
              Positioned(
                top: positionOfButton, //places button
                right: assignWidth(context, 0.1),
                child: AnimatedBubbleButton(
                  startWidth: buttonWidth,
                  hovering: _isHovering,
                  controller: _controller,
                  duration: widget.duration,
                  controlsOwnAnimation: false,
                  height: buttonWidth,
                  targetWidth: buttonTargetWidth,
                  startBorderRadius:
                      const BorderRadius.all(Radius.circular(100.0)),
                  title: ksViewProjects.toUpperCase(),
                  color: kGrey,
                  titleStyle: buttonStyle,
                  imageColor: kBlack,
                  onTap: widget.onTap,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ProjectItemSm extends StatefulWidget {
  const ProjectItemSm({
    super.key,
    required this.projectNumber,
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    required this.containerColor,
    this.buttonTitle = ksView,
    this.projectNumberStyle,
    this.subtitleStyle,
    this.titleStyle,
    this.coloredContainerHeight,
    this.coloredContainerWidth,
    this.imageWidth,
    this.imageHeight,
    this.duration = const Duration(milliseconds: 350),
    this.onTap,
  });

  final String projectNumber;
  final String title;
  final String subtitle;
  final String imageUrl;
  final String buttonTitle;
  final TextStyle? projectNumberStyle;
  final TextStyle? titleStyle;
  final TextStyle? subtitleStyle;
  final Color containerColor;
  final Duration duration;
  final double? imageWidth;
  final double? imageHeight;
  final double? coloredContainerWidth;
  final double? coloredContainerHeight;

  /// callback for when view project is tapped
  final GestureTapCallback? onTap;

  @override
  State<ProjectItemSm> createState() => _ProjectItemSmState();
}

class _ProjectItemSmState extends State<ProjectItemSm>
    with SingleTickerProviderStateMixin {
  bool _isHovering = false;
  late AnimationController _controller;

  @override
  void initState() {
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );
    super.initState();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _mouseEnter(bool hovering) {
    if (hovering) {
      setState(() {
        _isHovering = hovering;
        _controller.forward();
      });
    } else {
      setState(() {
        _isHovering = hovering;
        _controller.reverse();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // takes full width of screen
    double projectItemWidth = widthOfScreen(context);
    // takes 40% of the height of the device
    double heightOfProjectImageCover =
        widget.imageHeight ?? assignHeight(context, 0.3);
    // takes 90% of the width of the device
    double widthOfProjectImageCover =
        widget.imageWidth ?? assignWidth(context, 0.9);
    // takes 30% of the height of the device
    double heightOfColoredContainer =
        widget.coloredContainerHeight ?? assignHeight(context, 0.3);
    // takes 80% of the width of the device
    double widthOfColoredContainer =
        widget.coloredContainerWidth ?? assignWidth(context, 0.8);
    // this positions the colored container at the middle of the cover image.
    double positionOfColoredContainer = heightOfProjectImageCover / 2;
    TextTheme textTheme = Theme.of(context).textTheme;
    // textStyle for button for viewing project
    TextStyle? buttonStyle = textTheme.bodyLarge?.copyWith(
      color: kBlack,
      fontSize: s14,
      fontWeight: FontWeight.w500,
    );
    // textStyle for the current number or position of project in the list
    TextStyle? defaultNumberStyle = widget.projectNumberStyle ??
        textTheme.titleMedium?.copyWith(
          fontSize: _isHovering ? s18 : s16,
          color: kGrey,
          fontWeight: _isHovering ? FontWeight.w400 : FontWeight.w300,
        );
    // textStyle for the title or name of the project
    TextStyle? defaultTitleStyle = widget.titleStyle ??
        textTheme.titleMedium?.copyWith(
          color: kBlack,
          fontSize: 26,
        );
    // textStyle for the subtitle (describing project platform) of the project
    TextStyle? defaultSubtitleStyle = widget.subtitleStyle ??
        textTheme.bodyLarge?.copyWith(
          // kWhite instead of kGrey: readable on the translucent card surface.
          color: kWhite,
          fontSize: 12,
          fontWeight: FontWeight.w400,
          letterSpacing: 2.5,
        );

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (e) => _mouseEnter(true),
      onExit: (e) => _mouseEnter(false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: SizedBox(
          width: projectItemWidth,
          child: Column(
            children: [
              SizedBox(
                height: heightOfProjectImageCover +
                    (heightOfColoredContainer - positionOfColoredContainer),
                child: Stack(
                  children: [
                    Positioned(
                      top: positionOfColoredContainer,
                      child: Container(
                        width: widthOfColoredContainer,
                        color: widget.containerColor,
                        height: heightOfColoredContainer,
                      ),
                    ),
                    Positioned(
                      right: 0,
                      child: Transform(
                        transform: Matrix4.identity()
                          ..setEntry(3, 2, 0.0095)
                          ..rotateY(0.085),
                        child: Image.asset(
                          widget.imageUrl,
                          width: widthOfProjectImageCover,
                          height: heightOfProjectImageCover,
                          fit: BoxFit.cover,
                          cacheWidth: (widthOfProjectImageCover *
                                  MediaQuery.devicePixelRatioOf(context))
                              .round(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              verticalSpaceMedium,
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Flexible(
                    child: ProjectData(
                      duration: widget.duration,
                      projectNumber: widget.projectNumber,
                      indicatorWidth: assignWidth(context, 0.12),
                      leadingMargin: EdgeInsets.only(
                        top: (defaultTitleStyle!.fontSize! -
                                defaultNumberStyle!.fontSize!) /
                            2.5,
                        right: s8,
                      ),
                      indicatorMargin: EdgeInsets.only(
                        top: defaultNumberStyle.fontSize! / 2.5,
                        right: s8,
                      ),
                      title: widget.title,
                      subtitle: widget.subtitle,
                      subtitleStyle: defaultSubtitleStyle,
                      titleStyle: defaultTitleStyle,
                      projectNumberStyle: defaultNumberStyle,
                    ),
                  ),
                ],
              ),
              verticalSpaceMedium,
              Container(
                margin: const EdgeInsets.only(right: 30),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: AnimatedBubbleButton(
                    startWidth: startWidthOfButtonSm,
                    hovering: _isHovering,
                    controller: _controller,
                    duration: widget.duration,
                    height: startWidthOfButtonSm,
                    targetWidth: targetWidthSm,
                    controlsOwnAnimation: false,
                    startBorderRadius:
                        const BorderRadius.all(Radius.circular(100.0)),
                    title: ksViewProjects.toUpperCase(),
                    color: kGrey100,
                    titleStyle: buttonStyle,
                    imageColor: kBlack,
                    onTap: widget.onTap,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
