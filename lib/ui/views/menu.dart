import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:personal_portfolio/extensions/extensions.dart';
import 'package:personal_portfolio/ui/common/constants.dart';
import 'package:personal_portfolio/ui/widgets/menu_item.dart';
import 'package:personal_portfolio/ui/widgets/vangogh_image.dart';

class MenuPage extends StatefulWidget {
  MenuPage({
    super.key,
    required this.onMenuItemTapped,
    required this.animation,
  }) : _slideDownAnimation = Tween<Offset>(
          begin: const Offset(0.0, -1),
          end: Offset.zero,
        ).animate(
          CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutQuad,
          ),
        );
  final Function(int) onMenuItemTapped;
  final Animation<double> animation;
  final Animation<Offset> _slideDownAnimation;

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> with TickerProviderStateMixin {
  late AnimationController _boxController;
  late AnimationController _colorBoxController;

  List<bool> _menuItemHover = List.filled(ksMenu.length, false);
  final List<double> _menuItemListPositionY = List.filled(ksMenu.length, 0.0);

  late EdgeInsets _padding;
  late double _menuItemHeight;
  // Providers only: no Image widgets are built just to precache assets.
  final List<ImageProvider> _vanGoghImages = kaMenu
      .map<ImageProvider>((String path) => AssetImage(path))
      .toList(growable: false);
  bool _imagesPrecached = false;
  Size? _lastSize;
  int currentHoverIndex = -2;

  void _addSizeConfig() {
    _padding = context.symmetricPercentPadding(
      hPercent: context.adaptive<double>(s2, s10),
      vPercent: context.adaptive<double>(s20, s12),
    );
    double top = _padding.top;
    double bottom = _padding.bottom;
    double menuHeight = max(context.screenHeight - (top + bottom), 0);
    _menuItemHeight = menuHeight / ksMenu.length;
    for (int i = 0; i < ksMenu.length; i++) {
      _menuItemListPositionY[i] = top + (_menuItemHeight * i);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Layout metrics only depend on the viewport, so recompute them on resize
    // instead of on every hover-driven rebuild of the menu.
    final Size size = MediaQuery.of(context).size;
    if (_lastSize != size) {
      _lastSize = size;
      _addSizeConfig();
    }
    if (_imagesPrecached) return;
    _imagesPrecached = true;
    for (final ImageProvider image in _vanGoghImages) {
      precacheImage(image, context);
    }
  }

  @override
  void initState() {
    super.initState();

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
    _boxController.dispose();
    _colorBoxController.dispose();
    super.dispose();
  }

  void onHover(PointerHoverEvent event) {
    double y = event.position.dy;
    int index = _menuItemListPositionY.lastIndexWhere((itemY) => y >= itemY);
    if (index == -1) return;
    // Skip redundant rebuilds while the pointer stays on the same item.
    if (index == currentHoverIndex && _menuItemHover[index]) return;
    currentHoverIndex = index;
    startSlideContainerAnimation();
    _menuItemHover = List.filled(ksMenu.length, false);
    _menuItemHover[index] = true;
    setState(() {});
  }

  void onExit(PointerExitEvent event) {
    _menuItemHover = List.filled(ksMenu.length, false);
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
    return SlideTransition(
      position: widget._slideDownAnimation,
      child: MouseRegion(
        onHover: onHover,
        onExit: onExit,
        child: <Widget>[
          Visibility(
            visible:
                currentHoverIndex > -1 && currentHoverIndex < ksMenu.length,
            child: VanGoghImage(
              hoveredIndex: currentHoverIndex,
              animation: _boxController.view,
              coloredBoxAnimation: _colorBoxController.view,
              images: _vanGoghImages,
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
      ),
    );
  }

  List<Widget> createMenuItems(BuildContext context) {
    return ksMenu.map((menuItem) {
      int index = ksMenu.indexOf(menuItem);
      return MenuItem(
        label: menuItem.label,
        index: index,
        height: _menuItemHeight,
        isHovered: _menuItemHover[index],
        onTap: () => widget.onMenuItemTapped(index),
      ).addExpanded();
    }).toList();
  }
}
