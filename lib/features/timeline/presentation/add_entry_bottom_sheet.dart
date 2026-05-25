import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';

import '../../../features/timeline/data/timeline_providers.dart';
import '../../../features/timeline/data/timeline_repository_impl.dart';
import '../../../features/timeline/domain/timeline_entry.dart';
import '../../../shared/theme/app_theme.dart';
import 'widgets/entry_type_display.dart';

Future<void> showAddEntrySheet(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (_) => const _AddEntrySheet(),
  );
}

class _AddEntrySheet extends ConsumerStatefulWidget {
  const _AddEntrySheet();

  @override
  ConsumerState<_AddEntrySheet> createState() => _AddEntrySheetState();
}

class _AddEntrySheetState extends ConsumerState<_AddEntrySheet> {
  final _bodyController = TextEditingController();
  final _contextController = TextEditingController();
  final _eraController = TextEditingController();

  EntryType _selectedType = EntryType.built;
  bool _isCrisisVisible = false;
  bool _saving = false;

  @override
  void dispose() {
    _bodyController.dispose();
    _contextController.dispose();
    _eraController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final body = _bodyController.text.trim();
    if (body.isEmpty) return;

    setState(() => _saving = true);
    try {
      final repo = await ref.read(timelineRepositoryProvider.future);
      await repo.save(TimelineEntry(
        id: generateEntryId(),
        createdAt: DateTime.now(),
        body: body,
        contextNote: _contextController.text.trim().isEmpty
            ? null
            : _contextController.text.trim(),
        entryType: _selectedType,
        eraTag: _eraController.text.trim().isEmpty
            ? null
            : _eraController.text.trim(),
        isCrisisVisible: _isCrisisVisible,
      ));
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'NEW ENTRY',
                style: AppTextStyles.mono(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                  letterSpacing: 0.10,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: const Icon(Icons.close,
                    size: 18, color: AppColors.textMuted),
              ),
            ],
          ),
          const Gap(16),
          // Type selector
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: EntryType.values.map((type) {
                final selected = _selectedType == type;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedType = type),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: selected
                            ? type.color.withValues(alpha: 0.15)
                            : AppColors.surfaceVariant,
                        border: Border.all(
                          color: selected ? type.color : AppColors.divider,
                        ),
                        borderRadius: BorderRadius.circular(3),
                      ),
                      child: Text(
                        type.displayLabel,
                        style: AppTextStyles.mono(
                          fontSize: 10,
                          color: selected ? type.color : AppColors.textMuted,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0.08,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const Gap(16),
          // Body field
          TextField(
            controller: _bodyController,
            autofocus: true,
            maxLines: null,
            minLines: 3,
            style: AppTextStyles.serif(fontSize: 17, height: 1.55),
            decoration: InputDecoration(
              hintText: _hintForType(_selectedType),
            ),
          ),
          const Gap(12),
          // Context note
          TextField(
            controller: _contextController,
            style: AppTextStyles.serif(
                fontSize: 14, color: AppColors.textSecondary, height: 1.45),
            decoration: const InputDecoration(
              hintText: 'context or detail (optional)',
            ),
          ),
          const Gap(12),
          // Era tag + crisis toggle in one row
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _eraController,
                  style: AppTextStyles.mono(
                      fontSize: 11, color: AppColors.textSecondary),
                  decoration: const InputDecoration(
                    hintText: 'era tag (e.g. Detroit years)',
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  ),
                ),
              ),
              const Gap(12),
              GestureDetector(
                onTap: () =>
                    setState(() => _isCrisisVisible = !_isCrisisVisible),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  decoration: BoxDecoration(
                    color: _isCrisisVisible
                        ? AppColors.rose.withValues(alpha: 0.15)
                        : AppColors.surfaceVariant,
                    border: Border.all(
                      color: _isCrisisVisible
                          ? AppColors.rose
                          : AppColors.divider,
                    ),
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.bookmark_outline,
                        size: 14,
                        color: _isCrisisVisible
                            ? AppColors.rose
                            : AppColors.textMuted,
                      ),
                      const Gap(4),
                      Text(
                        'CRISIS',
                        style: AppTextStyles.mono(
                          fontSize: 9,
                          color: _isCrisisVisible
                              ? AppColors.rose
                              : AppColors.textMuted,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0.08,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const Gap(20),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _saving ? null : _save,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.amber,
                foregroundColor: AppColors.background,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(3)),
                textStyle: AppTextStyles.mono(
                  fontSize: 12,
                  color: AppColors.background,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.08,
                ),
              ),
              child: _saving
                  ? const SizedBox(
                      height: 16,
                      width: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.background,
                      ),
                    )
                  : const Text('SAVE ENTRY'),
            ),
          ),
        ],
      ),
    );
  }

  String _hintForType(EntryType type) => switch (type) {
        EntryType.built => 'I built…',
        EntryType.survived => 'I survived…',
        EntryType.figuredOut => 'I figured out…',
        EntryType.showedUp => 'I showed up for…',
        EntryType.received => 'I received…',
      };
}
