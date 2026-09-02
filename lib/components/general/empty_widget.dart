import 'package:flutter/material.dart';

import '../../src/app_colors.dart';

class EmptyWidget extends StatelessWidget {
  const EmptyWidget({
    super.key,
    this.subTitle,
    this.actionTitle,
    this.onAction,
    required this.icon,
    required this.title,
  });
  final IconData icon;
  final String title;
  final String? subTitle, actionTitle;
  final VoidCallback? onAction;
  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 3,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 40, color: Colors.grey[300]),
        const SizedBox(height: 13),
        Text(
          title,
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        if (subTitle != null)
          Text(
            subTitle!,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[500],
              fontWeight: FontWeight.bold,
            ),
          ),
        if (actionTitle != null)
          InkWell(
            onTap: onAction,
            child: Text(
              actionTitle!,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.primary,
                decoration: TextDecoration.underline,
                decorationThickness: 2,
                decorationColor: AppColors.primary,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
      ],
    );
  }
}
