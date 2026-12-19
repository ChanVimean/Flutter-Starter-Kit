import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/theme.dart';
import '../../core/core.dart';

class AppNavItem {
  const AppNavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
}

class AppBottomNav extends StatefulWidget {
  const AppBottomNav({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  final List<AppNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  State<AppBottomNav> createState() => _AppBottomNavState();
}

class _AppBottomNavState extends State<AppBottomNav>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bounceController;

  @override
  void initState() {
    super.initState();

    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 90),
      reverseDuration: const Duration(milliseconds: 450),
    );

    _bounceController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _bounceController.reverse();
      }
    });
  }

  @override
  void dispose() {
    _bounceController.dispose();
    super.dispose();
  }

  void _bounce() {
    if (_bounceController.value < 1) {
      _bounceController.forward();
    }
  }

  static const double _barHeight = 68;
  static const double _barPadding = 5;

  int? _pointer;
  double? _dragPosition;
  int? _previewIndex;
  bool _hasMoved = false;
  double _startX = 0;

  bool get _isPressed => _pointer != null;

  int get _currentIndex => widget.currentIndex;

  int get _selectedIndex => _previewIndex ?? _currentIndex;

  int _getIndex(double position, double itemWidth) {
    return (position / itemWidth).floor().clamp(0, widget.items.length - 1);
  }

  void _onPointerDown(PointerDownEvent event, double itemWidth) {
    if (_isPressed) return;

    final position = event.localPosition.dx;
    final index = _getIndex(position, itemWidth);

    _bounce();

    setState(() {
      _pointer = event.pointer;
      _startX = position;
      _hasMoved = false;
      _previewIndex = index;
      _dragPosition = index * itemWidth;
    });
  }

  void _onPointerMove(PointerMoveEvent event, double itemWidth) {
    if (_pointer != event.pointer) return;

    final position = event.localPosition.dx;

    if (!_hasMoved && (position - _startX).abs() < 6) {
      return;
    }

    final index = _getIndex(position, itemWidth);

    if (index != _previewIndex) {
      HapticFeedback.selectionClick().ignore();
      _bounce();
    }

    setState(() {
      _hasMoved = true;
      _previewIndex = index;
      _dragPosition = (position - itemWidth / 2)
          .clamp(0.0, itemWidth * (widget.items.length - 1))
          .toDouble();
    });
  }

  void _onPointerUp(PointerUpEvent event) {
    if (_pointer != event.pointer) return;

    final index = _selectedIndex;
    final hasMoved = _hasMoved;
    final y = event.localPosition.dy;

    _resetGesture();

    // Cancel when released far outside the navigation bar.
    if (y < -48 || y > _barHeight + 48) return;

    if (!hasMoved) {
      HapticFeedback.selectionClick().ignore();
    }

    if (index != _currentIndex || !hasMoved) {
      widget.onTap(index);
    }
  }

  void _resetGesture() {
    setState(() {
      _pointer = null;
      _dragPosition = null;
      _previewIndex = null;
      _hasMoved = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(
        AppSpacing.large,
        0,
        AppSpacing.large,
        AppSpacing.large,
      ),
      child: _buildAnimatedNavigationBar(context),
    );
  }

  Widget _buildNavigationBar(BuildContext context) {
    final colors = context.colors;

    return Container(
      height: _barHeight + _barPadding * 2,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.full),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: context.isDark ? 0.25 : 0.10),
            blurRadius: 24,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Glass background
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.full),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.surface.withValues(alpha: 0.80),
                    borderRadius: BorderRadius.circular(AppRadius.full),
                    border: Border.all(
                      color: colors.onSurface.withValues(alpha: 0.08),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Interactive navigation
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.all(_barPadding),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final itemWidth = constraints.maxWidth / widget.items.length;

                  return Listener(
                    behavior: HitTestBehavior.opaque,
                    onPointerDown: (event) => _onPointerDown(event, itemWidth),
                    onPointerMove: (event) => _onPointerMove(event, itemWidth),
                    onPointerUp: _onPointerUp,
                    onPointerCancel: (event) {
                      if (_pointer == event.pointer) {
                        _resetGesture();
                      }
                    },
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        // Floating selection bubble
                        _buildBubble(context, itemWidth),

                        // Navigation items
                        Row(
                          children: List.generate(
                            widget.items.length,
                            (index) => _buildItem(context, index),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBubble(BuildContext context, double itemWidth) {
    final colors = context.colors;

    return AnimatedPositioned(
      duration: _hasMoved ? Duration.zero : const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
      top: 0,
      bottom: 0,
      width: itemWidth + 8,
      // Center the wider bubble on its tab and keep it inside the bar edges.
      left: ((_dragPosition ?? _currentIndex * itemWidth) - 4)
          .clamp(
            0.0,
            (itemWidth * widget.items.length - itemWidth - 8).clamp(
              0.0,
              double.infinity,
            ),
          )
          .toDouble(),
      child: AnimatedScale(
        scale: _isPressed ? 1.26 : 1.0,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutBack,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.full),
            color: _isPressed
                ? colors.surface.withValues(alpha: 0.95)
                : colors.onSurface.withValues(alpha: 0.07),
            border: Border.all(
              color: _isPressed
                  ? colors.onSurface.withValues(alpha: 0.08)
                  : Colors.transparent,
            ),
            boxShadow: [
              if (_isPressed)
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.16),
                  blurRadius: 18,
                  offset: const Offset(0, 5),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildItem(BuildContext context, int index) {
    final item = widget.items[index];
    final isSelected = _selectedIndex == index;
    final isActive = isSelected && _isPressed;

    final color = isSelected
        ? context.colors.primary
        : context.colors.onSurfaceVariant;

    return Expanded(
      child: Semantics(
        button: true,
        selected: _currentIndex == index,
        label: item.label,
        onTap: () => widget.onTap(index),
        excludeSemantics: true,
        child: SizedBox(
          height: _barHeight,
          child: AnimatedScale(
            scale: isActive
                ? 1.10
                : isSelected
                ? 1.02
                : 1.0,
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutBack,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 5,
              children: [
                Icon(
                  isSelected ? item.activeIcon : item.icon,
                  size: isSelected ? 24 : 23,
                  color: color,
                ),
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOut,
                  style: context.textTheme.labelSmall!.copyWith(
                    color: color,
                    fontSize: isSelected ? 10.5 : 10,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(item.label, maxLines: 1),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedNavigationBar(BuildContext context) {
    return AnimatedBuilder(
      animation: _bounceController,
      child: _buildNavigationBar(context),
      builder: (context, child) {
        final value = _bounceController.value;

        final bounce = _bounceController.status == AnimationStatus.reverse
            ? 1 - Curves.elasticOut.transform(1 - value)
            : Curves.easeOut.transform(value);

        return Transform.translate(
          offset: Offset(0, bounce * 2.5),
          transformHitTests: false,
          child: Transform.scale(
            scaleX: 1 - bounce * 0.025,
            scaleY: 1 - bounce * 0.055,
            transformHitTests: false,
            child: child,
          ),
        );
      },
    );
  }
}
