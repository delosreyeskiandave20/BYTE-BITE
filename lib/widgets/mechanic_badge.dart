import 'package:flutter/material.dart';

import '../l10n/app_text.dart';
import '../theme/app_theme.dart';

/// "Mechanic available": the shop can also repair the motorcycle or fit
/// the part. Shown on shops whose owner switched it on.
class MechanicBadge extends StatelessWidget {
  const MechanicBadge({this.onDark = false, this.detailed = false, super.key});

  /// On a dark photo header.
  final bool onDark;

  /// Adds a line saying what it means.
  final bool detailed;

  @override
  Widget build(BuildContext context) {
    final color = onDark ? Colors.white : AppColors.success;
    return Container(
      key: const ValueKey('mechanic-badge'),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: onDark
            ? Colors.white.withValues(alpha: 0.18)
            : AppColors.successSoft,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.build_rounded, size: 14, color: color),
          const SizedBox(width: 6),
          Flexible(
            child: AppText(
              detailed
                  ? 'Mechanic available · repairs and fitting done here'
                  : 'Mechanic available',
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
