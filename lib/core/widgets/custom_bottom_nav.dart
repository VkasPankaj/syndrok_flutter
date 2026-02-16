import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:syndrok/core/theme/context_x.dart';

class CustomBottomNav extends StatefulWidget {
  final int currentIndex;
    final ValueChanged<int> onTap;


  const CustomBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  State<CustomBottomNav> createState() => _CustomBottomNavState();
}

class _CustomBottomNavState extends State<CustomBottomNav>
    with SingleTickerProviderStateMixin {
  late AnimationController _bubbleController;
  late Animation<double> _bubbleAnimation;
  int _previousIndex = 0;

  // Navigation items configuration
  static const _navItems = [
    _NavItemConfig(icon: Icons.home, label: 'HOME', route: '/home'),
    _NavItemConfig(icon: Icons.analytics, label: 'ANALYSIS', route: '/mood/insights'),
    _NavItemConfig(icon: Icons.settings, label: 'SETTINGS', route: '/settings'),
  ];

  @override
  void initState() {
    super.initState();
    _previousIndex = widget.currentIndex;
    _bubbleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _bubbleAnimation = CurvedAnimation(
      parent: _bubbleController,
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  void didUpdateWidget(CustomBottomNav oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentIndex != widget.currentIndex) {
      _previousIndex = oldWidget.currentIndex;
      _bubbleController.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _bubbleController.dispose();
    super.dispose();
  }

 void _onTap(int index) {
  if (index != widget.currentIndex) {
    widget.onTap(index);
  }
}

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.all(context.spaceLg),
      height: 72, // Fixed height
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final itemWidth = constraints.maxWidth / _navItems.length;
          
          return Stack(
            children: [
              // Animated bubble background
              AnimatedBuilder(
                animation: _bubbleAnimation,
                builder: (context, child) {
                  final startX = _previousIndex * itemWidth;
                  final endX = widget.currentIndex * itemWidth;
                  final currentX = startX + (endX - startX) * _bubbleAnimation.value;
                  
                  return Positioned(
                    left: currentX,
                    top: 0,
                    bottom: 0,
                    width: itemWidth,
                    child: Center(
                      child: Container(
                        width: itemWidth - 16,
                        height: 56,
                        decoration: BoxDecoration(
                          color: const Color(0xFF5F8D73),
                          borderRadius: BorderRadius.circular(28),
                        ),
                      ),
                    ),
                  );
                },
              ),
              
              // Navigation items
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(
                  _navItems.length,
                  (index) => _NavItem(
                    config: _navItems[index],
                    index: index,
                    isSelected: widget.currentIndex == index,
                    onTap: () => _onTap(index),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _NavItemConfig {
  final IconData icon;
  final String label;
  final String route;

  const _NavItemConfig({
    required this.icon,
    required this.label,
    required this.route,
  });
}

class _NavItem extends StatelessWidget {
  final _NavItemConfig config;
  final int index;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavItem({
    required this.config,
    required this.index,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icon with scale animation
              AnimatedScale(
                scale: isSelected ? 1.1 : 1.0,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutBack,
                child: Icon(
                  config.icon,
                  color: isSelected
                      ? Colors.white
                      : context.text.withOpacity(0.6),
                  size: 22,
                ),
              ),
              
              // Label with fade and slide animation
              AnimatedSize(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOutCubic,
                child: isSelected
                    ? Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: Text(
                          config.label,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 11,
                            letterSpacing: 0.8,
                          ),
                          overflow: TextOverflow.clip,
                          maxLines: 1,
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}