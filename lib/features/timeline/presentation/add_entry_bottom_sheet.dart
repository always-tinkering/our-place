import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';

import '../../../features/timeline/data/timeline_providers.dart';
import '../../../features/timeline/data/timeline_repository_impl.dart';
import '../../../features/timeline/domain/timeline_entry.dart';
import '../../../shared/theme/app_theme.dart';

Future<void> showAddEntrySheet(BuildContext context, {TimelineEntry? existing}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (_) => _AddEntrySheet(existing: existing),
  );
}

// ── Type inference keyword lists ──────────────────────────────────────────────

const _builtSignals = [
  'built', 'made', 'created', 'launched', 'finished', 'completed', 'shipped',
  'designed', 'wrote', 'coded', 'fabricated', 'installed', 'published', 'deployed',
];
const _survivedSignals = [
  'survived', 'got through', 'made it', 'held on', 'kept going', "didn't quit",
  'stayed', 'endured', 'hard', 'difficult', 'tough', 'brutal', 'despite',
];
const _figuredOutSignals = [
  'figured out', 'learned', 'realized', 'understood', 'discovered', 'solved',
  'worked out', 'clicked', 'finally', 'makes sense', 'now i know',
];
const _showedUpSignals = [
  'showed up', 'was there', 'stayed present', 'followed through', 'kept my word',
  'was present', "didn't cancel", 'honored',
];
const _receivedSignals = [
  'received', 'got', 'someone gave', 'they showed up', 'was given',
  'someone helped', 'unexpected', 'surprised',
];

EntryType? _inferType(String text) {
  if (text.trim().isEmpty) return null;
  final lower = text.toLowerCase();

  int score(List<String> signals) =>
      signals.where((s) => lower.contains(s)).length;

  final scores = {
    EntryType.built: score(_builtSignals),
    EntryType.survived: score(_survivedSignals),
    EntryType.figuredOut: score(_figuredOutSignals),
    EntryType.showedUp: score(_showedUpSignals),
    EntryType.received: score(_receivedSignals),
  };

  final max = scores.values.reduce((a, b) => a > b ? a : b);
  if (max == 0) return null;
  return scores.entries.firstWhere((e) => e.value == max).key;
}

// ── Sheet widget ──────────────────────────────────────────────────────────────

class _AddEntrySheet extends ConsumerStatefulWidget {
  final TimelineEntry? existing;

  const _AddEntrySheet({this.existing});

  @override
  ConsumerState<_AddEntrySheet> createState() => _AddEntrySheetState();
}

class _AddEntrySheetState extends ConsumerState<_AddEntrySheet> {
  late final TextEditingController _bodyController;
  late final TextEditingController _meaningController;
  late final TextEditingController _eraController;

  late EntryType _selectedType;
  late bool _isCrisisVisible;
  bool _saving = false;

  // Type inference state
  EntryType? _inferredType;
  bool _userOverrodeInference = false;
  Timer? _inferTimer;

  // Era autocomplete
  List<String> _eraSuggestions = [];

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _bodyController = TextEditingController(text: e?.body ?? '');
    _meaningController = TextEditingController(text: e?.meaning ?? '');
    _eraController = TextEditingController(text: e?.eraTag ?? '');
    _selectedType = e?.entryType ?? EntryType.built;
    _isCrisisVisible = e?.isCrisisVisible ?? true;

    _bodyController.addListener(_onBodyChanged);
    _loadEraSuggestions();
  }

  @override
  void dispose() {
    _inferTimer?.cancel();
    _bodyController.dispose();
    _meaningController.dispose();
    _eraController.dispose();
    super.dispose();
  }

  void _onBodyChanged() {
    if (_userOverrodeInference) return;
    _inferTimer?.cancel();
    _inferTimer = Timer(const Duration(milliseconds: 600), () {
      final inferred = _inferType(_bodyController.text);
      if (!mounted) return;
      setState(() {
        _inferredType = inferred;
        if (inferred != null) _selectedType = inferred;
      });
    });
  }

  void _selectType(EntryType type) {
    setState(() {
      _selectedType = type;
      _userOverrodeInference = type != _inferredType;
      if (_userOverrodeInference) _inferredType = null;
    });
  }

  Future<void> _loadEraSuggestions() async {
    try {
      final repo = await ref.read(timelineRepositoryProvider.future);
      final tags = await repo.getDistinctEraTags();
      if (mounted) setState(() => _eraSuggestions = tags);
    } catch (_) {}
  }

  Future<void> _save() async {
    final body = _bodyController.text.trim();
    if (body.isEmpty) return;

    setState(() => _saving = true);
    try {
      final repo = await ref.read(timelineRepositoryProvider.future);
      final now = DateTime.now();
      final entry = _isEditing
          ? widget.existing!.copyWith(
              body: body,
              meaning: _meaningController.text.trim().isEmpty
                  ? null
                  : _meaningController.text.trim(),
              entryType: _selectedType,
              eraTag: _eraController.text.trim().isEmpty
                  ? null
                  : _eraController.text.trim(),
              isCrisisVisible: _isCrisisVisible,
              updatedAt: now,
            )
          : TimelineEntry(
              id: generateEntryId(),
              createdAt: now,
              updatedAt: now,
              body: body,
              meaning: _meaningController.text.trim().isEmpty
                  ? null
                  : _meaningController.text.trim(),
              entryType: _selectedType,
              eraTag: _eraController.text.trim().isEmpty
                  ? null
                  : _eraController.text.trim(),
              isCrisisVisible: _isCrisisVisible,
            );
      await repo.save(entry);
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
          // Header
          Row(
            children: [
              Text(
                _isEditing ? 'EDIT ENTRY' : 'NEW ENTRY',
                style: AppTextStyles.mono(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                  letterSpacing: 0.10,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: const Icon(Icons.close, size: 18, color: AppColors.textMuted),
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
                final isInferred = _inferredType == type && !_userOverrodeInference;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => _selectType(type),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: selected
                            ? type.color.withValues(alpha: 0.15)
                            : AppColors.surfaceVariant,
                        border: Border.all(
                          color: selected ? type.color : AppColors.divider,
                        ),
                        borderRadius: BorderRadius.circular(3),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            type.displayLabel,
                            style: AppTextStyles.mono(
                              fontSize: 10,
                              color: selected ? type.color : AppColors.textMuted,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 0.08,
                            ),
                          ),
                          if (isInferred) ...[
                            const Gap(2),
                            Text(
                              'we guessed',
                              style: AppTextStyles.mono(
                                fontSize: 8,
                                color: type.color.withValues(alpha: 0.6),
                              ),
                            ),
                          ],
                        ],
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
            autofocus: !_isEditing,
            maxLines: null,
            minLines: 3,
            style: AppTextStyles.serif(fontSize: 17, height: 1.55),
            decoration: InputDecoration(
              hintText: _hintForType(_selectedType),
            ),
          ),
          const Gap(12),

          // Meaning field
          TextField(
            controller: _meaningController,
            style: AppTextStyles.serif(
                fontSize: 14, color: AppColors.textSecondary, height: 1.45),
            decoration: const InputDecoration(
              hintText: 'what does this mean? (optional)',
            ),
          ),
          const Gap(12),

          // Era tag + crisis toggle
          Row(
            children: [
              Expanded(
                child: Autocomplete<String>(
                  initialValue: TextEditingValue(text: _eraController.text),
                  optionsBuilder: (value) {
                    if (value.text.isEmpty) return const [];
                    return _eraSuggestions.where((tag) =>
                        tag.toLowerCase().contains(value.text.toLowerCase()));
                  },
                  onSelected: (tag) => _eraController.text = tag,
                  fieldViewBuilder: (ctx, ctrl, focusNode, onSubmitted) {
                    // Keep our controller in sync
                    ctrl.addListener(() => _eraController.text = ctrl.text);
                    return TextField(
                      controller: ctrl,
                      focusNode: focusNode,
                      style: AppTextStyles.mono(
                          fontSize: 11, color: AppColors.textSecondary),
                      decoration: const InputDecoration(
                        hintText: 'era tag (e.g. Detroit years)',
                        contentPadding:
                            EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      ),
                    );
                  },
                  optionsViewBuilder: (ctx, onSelected, options) => Align(
                    alignment: Alignment.topLeft,
                    child: Material(
                      color: AppColors.surfaceVariant,
                      elevation: 4,
                      borderRadius: BorderRadius.circular(3),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 120),
                        child: ListView(
                          shrinkWrap: true,
                          children: options
                              .map((tag) => ListTile(
                                    dense: true,
                                    title: Text(tag,
                                        style: AppTextStyles.mono(
                                            fontSize: 11,
                                            color: AppColors.textSecondary)),
                                    onTap: () => onSelected(tag),
                                  ))
                              .toList(),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const Gap(12),
              // Crisis toggle
              GestureDetector(
                onTap: () => setState(() => _isCrisisVisible = !_isCrisisVisible),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  decoration: BoxDecoration(
                    color: _isCrisisVisible
                        ? AppColors.rose.withValues(alpha: 0.15)
                        : AppColors.surfaceVariant,
                    border: Border.all(
                      color: _isCrisisVisible ? AppColors.rose : AppColors.divider,
                    ),
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.bookmark_outline,
                        size: 14,
                        color: _isCrisisVisible ? AppColors.rose : AppColors.textMuted,
                      ),
                      const Gap(4),
                      Text(
                        'CRISIS',
                        style: AppTextStyles.mono(
                          fontSize: 9,
                          color: _isCrisisVisible ? AppColors.rose : AppColors.textMuted,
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

          // Save button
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
                          strokeWidth: 2, color: AppColors.background),
                    )
                  : Text(_isEditing ? 'SAVE CHANGES' : 'SAVE ENTRY'),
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
