import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/extensions/extensions.dart';
import 'package:personal_portfolio/model/route_model.dart';
import 'package:personal_portfolio/ui/common/constants.dart';
import 'package:personal_portfolio/ui/widgets/menu_item.dart';
import 'package:personal_portfolio/ui/widgets/vangogh_image.dart';

class MenuPage extends StatefulWidget {
  const MenuPage({
    super.key,
    required this.onMenuItemTapped,
    required this.animation,
    this.activeRoute,
    this.focusNode,
    this.onDismiss,
  });
  final Function(int) onMenuItemTapped;
  final Animation<double> animation;
  final String? activeRoute;
  final FocusNode? focusNode;
  final VoidCallback? onDismiss;

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> with TickerProviderStateMixin {
  late AnimationController _boxController;
  late AnimationController _colorBoxController;
  bool _reduceMotion = false;
  // Created once in [initState]: building a CurvedAnimation inside the widget
  // constructor leaked a new curve object on every parent rebuild.
  late CurvedAnimation _slideCurve;
  late Animation<Offset> _slideDownAnimation;

  List<bool> _menuItemHover = List.filled(ksMenu.length, false);

  late EdgeInsets _padding;
  late double _menuItemHeight;
  // Providers only: no Image widgets are built just to precache assets.
  List<ImageProvider> _vanGoghImages = const <ImageProvider>[];
  bool _imagesPrecached = false;
  Size? _lastSize;
  int currentHoverIndex = -2;

  void _addSizeConfig() {
    final double screenHeight = context.screenHeight;
    // Short landscape windows get tighter padding so each menu row keeps a
    // comfortable touch target instead of shrinking to a sliver.
    _padding = screenHeight < 480
        ? const EdgeInsets.symmetric(horizontal: s16, vertical: s8)
        : context.symmetricPercentPadding(
            hPercent: context.adaptive<double>(s2, s10),
            vPercent: context.adaptive<double>(s20, s12),
          );
    double top = _padding.top;
    double bottom = _padding.bottom;
    double menuHeight = max(screenHeight - (top + bottom), 0);
    _menuItemHeight = menuHeight / ksMenu.length;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bool reduceMotion = context.reduceMotion;
    if (reduceMotion != _reduceMotion) {
      _reduceMotion = reduceMotion;
      _boxController.duration = reduceMotion ? Duration.zero : duration100;
      _colorBoxController.duration = reduceMotion ? Duration.zero : duration500;
      if (reduceMotion) {
        if (_boxController.value > 0 && _boxController.value < 1) {
          _boxController.value = 1;
        }
        if (_colorBoxController.value > 0 && _colorBoxController.value < 1) {
          _colorBoxController.value = 1;
        }
      } else if (currentHoverIndex < 0) {
        _boxController.value = 0;
        _colorBoxController.value = 0;
      }
    }
    // Layout metrics only depend on the viewport, so recompute them on resize
    // instead of on every hover-driven rebuild of the menu.
    final Size size = MediaQuery.sizeOf(context);
    if (_lastSize != size) {
      _lastSize = size;
      _addSizeConfig();
      // Match the decoded raster to the space the artwork actually occupies
      // (up to 60% width) instead of decoding full-resolution wallpapers.
      final int cacheWidth =
          (context.percentWidth(s60) * MediaQuery.devicePixelRatioOf(context))
              .round()
              .clamp(240, 1600);
      _vanGoghImages = kaMenu
          .map<ImageProvider>((String path) => ResizeImage(
                AssetImage(path),
                width: cacheWidth,
                allowUpscaling: false,
              ))
          .toList(growable: false);
      _imagesPrecached = false;
    }
    if (_imagesPrecached) return;
    _imagesPrecached = true;
    for (final ImageProvider image in _vanGoghImages) {
      // Missing art must never surface as an unhandled async error; the menu
      // simply renders without that panel.
      precacheImage(image, context, onError: (_, __) {});
    }
  }

  @override
  void initState() {
    super.initState();
    _slideCurve = CurvedAnimation(
      parent: widget.animation,
      curve: Curves.easeOutQuad,
    );
    _slideDownAnimation = Tween<Offset>(
      begin: const Offset(0.0, -1),
      end: Offset.zero,
    ).animate(_slideCurve);

    _boxController = AnimationController(
      duration: duration100,
      vsync: this,
    )..addStatusListener(boxControllerListener);
    _colorBoxController = AnimationController(
      duration: duration500,
      vsync: this,
    );
    widget.animation.addStatusListener(_handleMenuAnimationStatus);
  }

  @override
  void didUpdateWidget(covariant MenuPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animation == widget.animation) return;
    oldWidget.animation.removeStatusListener(_handleMenuAnimationStatus);
    widget.animation.addStatusListener(_handleMenuAnimationStatus);
    _slideCurve.dispose();
    _slideCurve = CurvedAnimation(
      parent: widget.animation,
      curve: Curves.easeOutQuad,
    );
    _slideDownAnimation = Tween<Offset>(
      begin: const Offset(0.0, -1),
      end: Offset.zero,
    ).animate(_slideCurve);
  }

  /// Clears hover state when the menu closes so a previously hovered item is
  /// not still highlighted the next time the menu opens.
  void _handleMenuAnimationStatus(AnimationStatus status) {
    if (status != AnimationStatus.dismissed || !mounted) return;
    if (!_menuItemHover.contains(true) && currentHoverIndex == -2) return;
    setState(() {
      _menuItemHover = List.filled(ksMenu.length, false);
      currentHoverIndex = -2;
    });
    dismissSlideContainerAnimation();
  }

  void boxControllerListener(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      _colorBoxController.forward();
    } else if (status == AnimationStatus.dismissed) {
      _colorBoxController.reverse();
    }
  }

  @override
  void dispose() {
    widget.animation.removeStatusListener(_handleMenuAnimationStatus);
    _slideCurve.dispose();
    _boxController.dispose();
    _colorBoxController.dispose();
    super.dispose();
  }

  /// Each row reports its own hover state, so the highlight follows the real
  /// render box instead of a pointer Y position guessed from the viewport.
  void _setItemHover(int index, bool hovered) {
    if (hovered) {
      if (currentHoverIndex == index && _menuItemHover[index]) return;
      currentHoverIndex = index;
      startSlideContainerAnimation();
      _menuItemHover = List.filled(ksMenu.length, false);
      _menuItemHover[index] = true;
      setState(() {});
      return;
    }
    if (currentHoverIndex != index) return;
    _menuItemHover = List.filled(ksMenu.length, false);
    currentHoverIndex = -2;
    dismissSlideContainerAnimation();
    setState(() {});
  }

  void startSlideContainerAnimation() {
    _boxController.forward();
  }

  void dismissSlideContainerAnimation() {
    _boxController.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final menu = SlideTransition(
      position: _slideDownAnimation,
      child: <Widget>[
        Visibility(
          visible: currentHoverIndex > -1 && currentHoverIndex < ksMenu.length,
          child: RepaintBoundary(
            child: VanGoghImage(
              hoveredIndex: currentHoverIndex,
              animation: _boxController,
              coloredBoxAnimation: _colorBoxController,
              images: _vanGoghImages,
            ),
          ),
        ).addAlign(
          alignment: Alignment.centerRight,
        ),
        <Widget>[
          ...createMenuItems(context),
        ].addColumn(),
      ]
          .addStack(
            alignment: Alignment.center,
          )
          .addCenter(),
    ).addContainer(
      height: context.screenHeight,
      padding: _padding,
      color: kPrimary,
    );

    return Focus(
      focusNode: widget.focusNode,
      canRequestFocus: widget.focusNode != null,
      onKeyEvent: (FocusNode node, KeyEvent event) {
        if (event is KeyDownEvent &&
            event.logicalKey == LogicalKeyboardKey.escape) {
          widget.onDismiss?.call();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: menu,
    );
  }

  List<Widget> createMenuItems(BuildContext context) {
    return List<Widget>.generate(ksMenu.length, (int index) {
      final RouteModel menuItem = ksMenu[index];
      return MenuItem(
        label: menuItem.label,
        index: index,
        height: _menuItemHeight,
        isHovered: _menuItemHover[index],
        isActive: menuItem.route == widget.activeRoute,
        onHoverChanged: (bool hovered) => _setItemHover(index, hovered),
        onTap: () => widget.onMenuItemTapped(index),
      ).addExpanded();
    }, growable: false);
  }
}
