import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

import '../../../features/timeline/data/timeline_providers.dart';
import '../../../shared/theme/app_theme.dart';
import 'widgets/entry_card.dart';

class CrisisScreen extends ConsumerWidget {
  const CrisisScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entriesAsync = ref.watch(crisisEntriesProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, size: 16),
          onPressed: () => context.pop(),
        ),
        title: const Text('EVIDENCE'),
        titleTextStyle: AppTextStyles.mono(
          fontSize: 13,
          color: AppColors.rose,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.10,
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.rose.withValues(alpha: 0.3)),
        ),
      ),
      body: entriesAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(
            color: AppColors.rose,
            strokeWidth: 1.5,
          ),
        ),
        error: (e, _) => const SizedBox.shrink(),
        data: (entries) => entries.isEmpty
            ? _NothingYet()
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 60),
                itemCount: entries.length,
                separatorBuilder: (_, __) => const Gap(10),
                itemBuilder: (context, i) => EntryCard(entry: entries[i]),
              ),
      ),
    );
  }
}

class _NothingYet extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Text(
          'No crisis entries yet.\n\nWhen you add an entry,\ntap the bookmark to save it here.',
          style: AppTextStyles.serif(
            fontSize: 16,
            color: AppColors.textMuted,
            height: 1.7,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
