import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/theme/app_theme.dart';
import '../data/timeline_providers.dart';
import '../domain/timeline_entry.dart';
import 'widgets/entry_card.dart';

Future<void> showSearchOverlay(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => const _SearchOverlay(),
  );
}

class _SearchOverlay extends ConsumerStatefulWidget {
  const _SearchOverlay();

  @override
  ConsumerState<_SearchOverlay> createState() => _SearchOverlayState();
}

class _SearchOverlayState extends ConsumerState<_SearchOverlay> {
  final _queryController = TextEditingController();
  Timer? _debounce;
  List<TimelineEntry> _results = [];
  bool _searching = false;

  @override
  void initState() {
    super.initState();
    _queryController.addListener(_onQueryChanged);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _queryController.dispose();
    super.dispose();
  }

  void _onQueryChanged() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), _runSearch);
  }

  Future<void> _runSearch() async {
    final q = _queryController.text.trim();
    setState(() => _searching = true);
    try {
      final repo = await ref.read(timelineRepositoryProvider.future);
      final results = await repo.search(q);
      if (mounted) setState(() { _results = results; _searching = false; });
    } catch (_) {
      if (mounted) setState(() => _searching = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height * 0.9;
    return SizedBox(
      height: height,
      child: Column(
        children: [
          // Search bar
          Container(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.divider)),
            ),
            child: Row(
              children: [
                const Icon(Icons.search, size: 18, color: AppColors.textMuted),
                const Gap(10),
                Expanded(
                  child: TextField(
                    controller: _queryController,
                    autofocus: true,
                    style: AppTextStyles.serif(fontSize: 16),
                    decoration: const InputDecoration(
                      hintText: 'search entries…',
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      filled: false,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
                if (_queryController.text.isNotEmpty)
                  GestureDetector(
                    onTap: () {
                      _queryController.clear();
                      setState(() => _results = []);
                    },
                    child: const Icon(Icons.close, size: 18, color: AppColors.textMuted),
                  ),
              ],
            ),
          ),

          // Results
          Expanded(
            child: _searching
                ? const Center(
                    child: CircularProgressIndicator(
                        color: AppColors.amber, strokeWidth: 1.5),
                  )
                : _queryController.text.isEmpty
                    ? Center(
                        child: Text(
                          'type to search your entries',
                          style: AppTextStyles.mono(color: AppColors.textMuted),
                        ),
                      )
                    : _results.isEmpty
                        ? Center(
                            child: Text(
                              'no results',
                              style:
                                  AppTextStyles.mono(color: AppColors.textMuted),
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
                            itemCount: _results.length,
                            separatorBuilder: (_, __) => const Gap(10),
                            itemBuilder: (ctx, i) => EntryCard(
                              entry: _results[i],
                              onTap: () {
                                Navigator.of(context).pop();
                                context.push('/entry/${_results[i].id}');
                              },
                            ),
                          ),
          ),
        ],
      ),
    );
  }
}
