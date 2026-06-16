import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

import '../../../features/timeline/data/timeline_providers.dart';
import '../../../shared/theme/app_theme.dart';
import 'add_entry_bottom_sheet.dart';
import 'search_overlay.dart';
import 'widgets/entry_card.dart';

class TimelineScreen extends ConsumerStatefulWidget {
  const TimelineScreen({super.key});

  @override
  ConsumerState<TimelineScreen> createState() => _TimelineScreenState();
}

class _TimelineScreenState extends ConsumerState<TimelineScreen> {
  String? _eraFilter;
  List<String> _eraTags = [];

  @override
  void initState() {
    super.initState();
    _loadEraTags();
  }

  Future<void> _loadEraTags() async {
    try {
      final repo = await ref.read(timelineRepositoryProvider.future);
      final tags = await repo.getDistinctEraTags();
      if (mounted) setState(() => _eraTags = tags);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final entriesAsync = ref.watch(timelineEntriesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('OUR PLACE'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, size: 20),
            onPressed: () => showSearchOverlay(context),
            tooltip: 'Search',
          ),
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
      body: Column(
        children: [
          // Era filter row — only shows when there are tags
          if (_eraTags.isNotEmpty)
            _EraFilterRow(
              tags: _eraTags,
              selected: _eraFilter,
              onSelect: (tag) => setState(
                  () => _eraFilter = _eraFilter == tag ? null : tag),
            ),
          // Entry list
          Expanded(
            child: entriesAsync.when(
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
              data: (entries) {
                final filtered = _eraFilter == null
                    ? entries
                    : entries
                        .where((e) => e.eraTag == _eraFilter)
                        .toList();
                if (filtered.isEmpty) {
                  return _EmptyState(filtered: _eraFilter != null);
                }
                final showCard = ref
                    .watch(crisisCardVisibleProvider)
                    .valueOrNull ?? false;
                return RefreshIndicator(
                  color: AppColors.amber,
                  onRefresh: _loadEraTags,
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                    itemCount: filtered.length + (showCard ? 1 : 0),
                    itemBuilder: (context, i) {
                      if (showCard && i == filtered.length) {
                        return _CrisisCard(
                          onOpen: () => context.push('/crisis'),
                          onDismiss: () async {
                            await dismissCrisisCard();
                            ref.invalidate(crisisCardVisibleProvider);
                          },
                        );
                      }
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: EntryCard(
                          entry: filtered[i],
                          onTap: () =>
                              context.push('/entry/${filtered[i].id}'),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await showAddEntrySheet(context);
          _loadEraTags();
        },
        child: const Icon(Icons.add, size: 20),
      ),
    );
  }
}

class _EraFilterRow extends StatelessWidget {
  final List<String> tags;
  final String? selected;
  final ValueChanged<String> onSelect;

  const _EraFilterRow({
    required this.tags,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.divider)),
      ),
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        children: tags.map((tag) {
          final active = tag == selected;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => onSelect(tag),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: active
                      ? AppColors.amber.withValues(alpha: 0.15)
                      : AppColors.surfaceVariant,
                  border: Border.all(
                    color: active ? AppColors.amber : AppColors.divider,
                  ),
                  borderRadius: BorderRadius.circular(2),
                ),
                child: Text(
                  tag,
                  style: AppTextStyles.mono(
                    fontSize: 10,
                    color: active ? AppColors.amber : AppColors.textMuted,
                    fontWeight: active ? FontWeight.w500 : FontWeight.w400,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _CrisisCard extends StatelessWidget {
  final VoidCallback onOpen;
  final VoidCallback onDismiss;

  const _CrisisCard({required this.onOpen, required this.onDismiss});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.rose.withValues(alpha: 0.35)),
          borderRadius: BorderRadius.circular(3),
        ),
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Row(
          children: [
            Expanded(
              child: Text(
                'Your receipts are here when you need them.',
                style: AppTextStyles.serif(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
              ),
            ),
            const Gap(12),
            GestureDetector(
              onTap: onOpen,
              child: Text(
                'VIEW',
                style: AppTextStyles.mono(
                  fontSize: 10,
                  color: AppColors.rose,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.08,
                ),
              ),
            ),
            const Gap(12),
            GestureDetector(
              onTap: onDismiss,
              child: const Icon(Icons.close, size: 14, color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final bool filtered;
  const _EmptyState({this.filtered = false});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              filtered ? 'No entries in this era.' : 'Your timeline is empty.',
              style: AppTextStyles.serif(
                  fontSize: 18, color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const Gap(12),
            Text(
              filtered
                  ? 'Try a different era filter or add a new entry.'
                  : 'Add your first entry — something you built,\nsurvived, figured out, or received.',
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
