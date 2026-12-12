import 'package:flutter/material.dart';

import '../models/utility.dart';
import '../theme/app_theme.dart';

class DesktopUtilityNavigation extends StatelessWidget {
  const DesktopUtilityNavigation({
    super.key,
    required this.selected,
    required this.onSelect,
  });

  final Utility selected;
  final ValueChanged<Utility> onSelect;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 12, bottom: 11),
          child: Text(
            'YOUR TOOLBOX',
            style: TextStyle(
              color: AppColors.muted,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.1,
            ),
          ),
        ),
        for (final utility in Utility.values) ...[
          _UtilityNavigationTile(
            utility: utility,
            selected: selected == utility,
            onTap: () => onSelect(utility),
          ),
          if (utility == Utility.urlParams)
            const Padding(
              padding: EdgeInsets.fromLTRB(12, 12, 12, 8),
              child: Divider(height: 1, color: AppColors.line),
            ),
        ],
      ],
    );
  }
}

class MobileUtilityNavigation extends StatelessWidget {
  const MobileUtilityNavigation({
    super.key,
    required this.selected,
    required this.onSelect,
  });

  final Utility selected;
  final ValueChanged<Utility> onSelect;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final utility in Utility.values)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                avatar: Icon(
                  utility.icon,
                  size: 16,
                  color: selected == utility
                      ? AppColors.green
                      : AppColors.muted,
                ),
                label: Text(utility.title),
                selected: selected == utility,
                onSelected: (_) => onSelect(utility),
                showCheckmark: false,
                backgroundColor: Colors.white,
                selectedColor: AppColors.greenPale,
                side: BorderSide(
                  color: selected == utility ? AppColors.green : AppColors.line,
                ),
                labelStyle: TextStyle(
                  color: selected == utility ? AppColors.green : AppColors.ink,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _UtilityNavigationTile extends StatelessWidget {
  const _UtilityNavigationTile({
    required this.utility,
    required this.selected,
    required this.onTap,
  });

  final Utility utility;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Material(
        color: selected ? Colors.white : Colors.transparent,
        borderRadius: BorderRadius.circular(13),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(13),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(13),
              border: Border.all(
                color: selected ? AppColors.line : Colors.transparent,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 35,
                  height: 35,
                  decoration: BoxDecoration(
                    color: selected ? AppColors.greenPale : Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    utility.icon,
                    size: 18,
                    color: selected ? AppColors.green : AppColors.muted,
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        utility.title,
                        style: TextStyle(
                          color: AppColors.ink,
                          fontSize: 12,
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        utility.category,
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 9,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ],
                  ),
                ),
                if (selected)
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.green,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
