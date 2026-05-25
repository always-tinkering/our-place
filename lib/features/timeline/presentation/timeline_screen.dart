import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

import '../../../features/timeline/data/timeline_providers.dart';
import '../../../shared/theme/app_theme.dart';
import 'add_entry_bottom_sheet.dart';
import 'widgets/entry_card.dart';

class TimelineScreen extends ConsumerWidget {
  const TimelineScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entriesAsync = ref.watch(timelineEntriesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('OUR PLACE'),
        actions: [
          TextButton(
            onPressed: () => context.push('/crisis'),
            child: Text(
              'CRISIS',
              style: AppTextStyles.mono(
                fontSize: 10,
                color: AppColors.rose,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.08,
              ),
            ),
          ),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(),
        ),
      ),
      body: entriesAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(
            color: AppColors.amber,
            strokeWidth: 1.5,
          ),
        ),
        error: (e, _) => Center(
          child: Text(
            'Something went wrong.',
            style: AppTextStyles.mono(color: AppColors.textMuted),
          ),
        ),
        data: (entries) => entries.isEmpty
            ? _EmptyState()
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                itemCount: entries.length,
                separatorBuilder: (_, __) => const Gap(10),
                itemBuilder: (context, i) => EntryCard(entry: entries[i]),
              ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showAddEntrySheet(context),
        child: const Icon(Icons.add, size: 20),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Your timeline is empty.',
              style: AppTextStyles.serif(
                  fontSize: 18, color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const Gap(12),
            Text(
              'Add your first entry — something you built,\nsurvived, figured out, or received.',
              style: AppTextStyles.serif(
                  fontSize: 14, color: AppColors.textMuted, height: 1.6),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
