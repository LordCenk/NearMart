import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

/// "⚡ 10 MINS" delivery speed pill.
class DeliveryBadge extends StatelessWidget {
  final String text;

  const DeliveryBadge({super.key, this.text = '10 MINS'});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.borderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.electric_bolt_rounded,
            size: 13,
            color: AppColors.lightningYellow,
          ),
          const SizedBox(width: 3),
          Text(
            text,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimaryLight,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}
