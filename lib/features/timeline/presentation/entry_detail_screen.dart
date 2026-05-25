import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';

import '../../../shared/theme/app_theme.dart';
import '../data/timeline_providers.dart';
import '../domain/timeline_entry.dart';
import 'add_entry_bottom_sheet.dart';

final _dateFormat = DateFormat('MMM d, yyyy · h:mm a');

class EntryDetailScreen extends ConsumerWidget {
  final String entryId;

  const EntryDetailScreen({super.key, required this.entryId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repoAsync = ref.watch(timelineRepositoryProvider);

    return repoAsync.when(
      loading: () => const Scaffold(
        body: Center(
          child: CircularProgressIndicator(
              color: AppColors.amber, strokeWidth: 1.5),
        ),
      ),
      error: (e, _) => Scaffold(
        appBar: AppBar(),
        body: Center(
          child: Text('Could not load entry.',
              style: AppTextStyles.mono(color: AppColors.textMuted)),
        ),
      ),
      data: (repo) => _EntryDetail(repo: repo, entryId: entryId),
    );
  }
}

class _EntryDetail extends StatefulWidget {
  final dynamic repo;
  final String entryId;

  const _EntryDetail({required this.repo, required this.entryId});

  @override
  State<_EntryDetail> createState() => _EntryDetailState();
}

class _EntryDetailState extends State<_EntryDetail> {
  TimelineEntry? _entry;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final entry = await widget.repo.getById(widget.entryId);
    if (mounted) setState(() { _entry = entry; _loading = false; });
  }

  Future<void> _onEdit() async {
    await showAddEntrySheet(context, existing: _entry);
    _load();
  }

  Future<void> _onDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text('Delete entry?',
            style: AppTextStyles.serif(fontSize: 18)),
        content: Text('This cannot be undone.',
            style: AppTextStyles.serif(
                fontSize: 14, color: AppColors.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text('Cancel',
                style: AppTextStyles.mono(color: AppColors.textMuted)),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text('Delete',
                style: AppTextStyles.mono(color: AppColors.crisisRed)),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await widget.repo.delete(widget.entryId);
      if (mounted) Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(
              color: AppColors.amber, strokeWidth: 1.5),
        ),
      );
    }

    final entry = _entry;
    if (entry == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: Text('Entry not found.',
              style: AppTextStyles.mono(color: AppColors.textMuted)),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, size: 16),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined, size: 18),
            onPressed: _onEdit,
            tooltip: 'Edit',
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, size: 18),
            color: AppColors.textMuted,
            onPressed: _onDelete,
            tooltip: 'Delete',
          ),
          const Gap(4),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 60),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Type + date row
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: entry.entryType.color.withValues(alpha: 0.12),
                    border: Border.all(
                        color: entry.entryType.color.withValues(alpha: 0.4)),
                    borderRadius: BorderRadius.circular(2),
                  ),
                  child: Text(
                    entry.entryType.displayLabel.toUpperCase(),
                    style: AppTextStyles.mono(
                      fontSize: 10,
                      color: entry.entryType.color,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.10,
                    ),
                  ),
                ),
                if (entry.isCrisisVisible) ...[
                  const Gap(8),
                  Icon(Icons.bookmark, size: 13,
                      color: AppColors.rose.withValues(alpha: 0.7)),
                ],
                const Spacer(),
                Text(
                  _dateFormat.format(entry.createdAt),
                  style: AppTextStyles.mono(
                      fontSize: 10, color: AppColors.textMuted),
                ),
              ],
            ),
            const Gap(20),

            // Body
            Text(
              entry.body,
              style: AppTextStyles.serif(fontSize: 20, height: 1.6),
            ),

            // Meaning
            if (entry.meaning != null && entry.meaning!.isNotEmpty) ...[
              const Gap(20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(3),
                  border: Border.all(color: AppColors.divider),
                ),
                child: Text(
                  entry.meaning!,
                  style: AppTextStyles.serif(
                      fontSize: 15,
                      color: AppColors.textSecondary,
                      height: 1.5),
                ),
              ),
            ],

            // Era tag
            if (entry.eraTag != null && entry.eraTag!.isNotEmpty) ...[
              const Gap(20),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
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

            // Updated indicator
            if (entry.updatedAt != entry.createdAt) ...[
              const Gap(24),
              Text(
                'edited ${_dateFormat.format(entry.updatedAt)}',
                style: AppTextStyles.mono(
                    fontSize: 9, color: AppColors.textMuted),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
