import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class RoamoraBottomNav extends StatelessWidget {
  const RoamoraBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
        decoration: BoxDecoration(
          color: AppColors.navigationBackground,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: .06),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(child: _item(0, Icons.home_outlined, Icons.home_rounded, 'Home')),
            Expanded(child: _item(1, Icons.explore_outlined, Icons.explore_rounded, 'Explore')),
            Expanded(
              child: InkWell(
                onTap: () => onTap(2),
                borderRadius: BorderRadius.circular(22),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: .22),
                            blurRadius: currentIndex == 2 ? 18 : 12,
                            offset: const Offset(0, 7),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.auto_awesome_rounded,
                        color: Colors.white,
                        size: 23,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'AI',
                      style: TextStyle(
                        color: currentIndex == 2
                            ? AppColors.navigationSelected
                            : AppColors.navigationUnselected,
                        fontSize: 10.5,
                        fontWeight: currentIndex == 2
                            ? FontWeight.w800
                            : FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(child: _item(3, Icons.luggage_outlined, Icons.luggage_rounded, 'Trips')),
            Expanded(child: _item(4, Icons.person_outline_rounded, Icons.person_rounded, 'Profile')),
          ],
        ),
      ),
    );
  }

  Widget _item(
    int index,
    IconData icon,
    IconData selectedIcon,
    String label,
  ) {
    final selected = currentIndex == index;
    final color = selected
        ? AppColors.navigationSelected
        : AppColors.navigationUnselected;

    return InkWell(
      onTap: () => onTap(index),
      borderRadius: BorderRadius.circular(18),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppColors.softOrange : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              selected ? selectedIcon : icon,
              color: color,
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 10.5,
                fontWeight:
                    selected ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
