import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';

import '../../../../features/timeline/domain/timeline_entry.dart';
import '../../../../shared/theme/app_theme.dart';
import 'entry_type_display.dart';

final _dateFormat = DateFormat('MMM d, yyyy');

class EntryCard extends StatelessWidget {
  final TimelineEntry entry;
  final VoidCallback? onTap;

  const EntryCard({super.key, required this.entry, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.divider),
          borderRadius: BorderRadius.circular(3),
        ),
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  entry.entryType.displayLabel,
                  style: AppTextStyles.mono(
                    fontSize: 10,
                    color: entry.entryType.color,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.10,
                  ),
                ),
                const Spacer(),
                if (entry.isCrisisVisible)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Icon(
                      Icons.bookmark,
                      size: 12,
                      color: AppColors.rose.withValues(alpha: 0.7),
                    ),
                  ),
                Text(
                  _dateFormat.format(entry.createdAt),
                  style: AppTextStyles.mono(
                      fontSize: 10, color: AppColors.textMuted),
                ),
              ],
            ),
            const Gap(10),
            Text(
              entry.body,
              style: AppTextStyles.serif(fontSize: 17, height: 1.55),
            ),
            if (entry.contextNote != null && entry.contextNote!.isNotEmpty) ...[
              const Gap(8),
              Text(
                entry.contextNote!,
                style: AppTextStyles.serif(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                    height: 1.45),
              ),
            ],
            if (entry.eraTag != null && entry.eraTag!.isNotEmpty) ...[
              const Gap(10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.divider),
                  borderRadius: BorderRadius.circular(2),
                ),
                child: Text(
                  entry.eraTag!,
                  style: AppTextStyles.mono(
                      fontSize: 10, color: AppColors.textMuted),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
