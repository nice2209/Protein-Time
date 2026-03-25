import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class LoadingSpinner extends StatelessWidget {
  final double size;
  const LoadingSpinner({super.key, this.size = 40});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: size,
        height: size,
        child: const CircularProgressIndicator(
          color: AppColors.primary,
          strokeWidth: 3,
        ),
      ),
    );
  }
}
