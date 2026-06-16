import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';

import '../../../features/timeline/data/timeline_providers.dart';
import '../../../shared/theme/app_theme.dart';

// Crisis screen always forces dark, never inherits system theme.
const _crisisBackground = Color(0xFF0F0D0C);
const _crisisAmber = Color(0xFFC8864E);
const _crisisDivider = Color(0xFF2A2420);

class CrisisScreen extends ConsumerWidget {
  const CrisisScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entriesAsync = ref.watch(crisisEntriesProvider);

    return Theme(
      data: _crisisDarkTheme(),
      child: _CrisisFadeIn(
        child: Scaffold(
          backgroundColor: _crisisBackground,
          appBar: AppBar(
            backgroundColor: _crisisBackground,
            elevation: 0,
            scrolledUnderElevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios,
                  size: 16, color: _crisisAmber),
              onPressed: () => Navigator.of(context).pop(),
            ),
            title: Text(
              'EVIDENCE',
              style: AppTextStyles.mono(
                fontSize: 13,
                color: _crisisAmber,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.10,
              ),
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Container(
                  height: 1,
                  color: _crisisAmber.withValues(alpha: 0.2)),
            ),
          ),
          body: entriesAsync.when(
            loading: () => const Center(
              child: CircularProgressIndicator(
                  color: _crisisAmber, strokeWidth: 1.5),
            ),
            error: (e, _) => const SizedBox.shrink(),
            data: (entries) => entries.isEmpty
                ? const _NothingYet()
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(24, 28, 24, 60),
                    itemCount: entries.length + 1,
                    itemBuilder: (context, i) {
                      if (i == entries.length) {
                        return const _Footer();
                      }
                      return _CrisisEntryRow(entry: entries[i]);
                    },
                  ),
          ),
        ),
      ),
    );
  }

  ThemeData _crisisDarkTheme() {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: _crisisBackground,
      colorScheme: const ColorScheme.dark(
        surface: _crisisBackground,
        primary: _crisisAmber,
      ),
    );
  }
}

class _CrisisFadeIn extends StatefulWidget {
  final Widget child;
  const _CrisisFadeIn({required this.child});

  @override
  State<_CrisisFadeIn> createState() => _CrisisFadeInState();
}

class _CrisisFadeInState extends State<_CrisisFadeIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _opacity = CurvedAnimation(parent: _ctrl, curve: Curves.easeIn);
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
        opacity: _opacity,
        child: widget.child,
      );
}

class _CrisisEntryRow extends StatelessWidget {
  final dynamic entry;
  const _CrisisEntryRow({required this.entry});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            entry.entryType.displayLabel.toUpperCase(),
            style: AppTextStyles.mono(
              fontSize: 9,
              color: _crisisAmber.withValues(alpha: 0.5),
              letterSpacing: 0.12,
            ),
          ),
          const Gap(6),
          Text(
            entry.body as String,
            style: AppTextStyles.serif(
              fontSize: 18,
              color: _crisisAmber,
              height: 1.6,
            ),
          ),
          const Gap(16),
          Container(height: 1, color: _crisisDivider),
        ],
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 32),
      child: Text(
        'You have been here before.\nYou will be again.',
        style: AppTextStyles.serif(
          fontSize: 15,
          color: _crisisAmber.withValues(alpha: 0.4),
          height: 1.7,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}

class _NothingYet extends StatelessWidget {
  const _NothingYet();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Text(
          'No receipts yet.\n\nWhen you add a timeline entry,\ntap the bookmark to save it here.',
          style: AppTextStyles.serif(
            fontSize: 16,
            color: _crisisAmber.withValues(alpha: 0.4),
            height: 1.7,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
