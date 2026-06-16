import 'package:flutter/material.dart';

import '../../../shared/theme/app_theme.dart';

class GratitudeScreen extends StatelessWidget {
  const GratitudeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('GRATITUDE'),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Text(
            'Gratitude — coming soon.',
            style: AppTextStyles.serif(
                fontSize: 16, color: AppColors.textMuted, height: 1.7),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
