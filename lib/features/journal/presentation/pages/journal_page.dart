import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/responsive/design_scale.dart';
import '../../../../core/responsive/screen_insets.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/design_image.dart';
import '../../../../core/widgets/fade_slide_in.dart';
import '../../../../core/widgets/line_icons.dart';
import '../../../../core/widgets/openable_journal.dart';
import '../../../../core/widgets/ornaments.dart';
import '../../../../core/widgets/pressable.dart';
import '../cubit/journal_cubit.dart';
import '../widgets/entry_sheets.dart';
import 'journal_entry_detail_page.dart';
import '../widgets/journal_entry_card.dart';
import '../widgets/month_selector.dart';

class JournalPage extends StatelessWidget {
  const JournalPage({super.key});

  Future<void> _addEntry(BuildContext context) async {
    final cubit = context.read<JournalCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final result = await showAddEntrySheet(context);
    if (result == null) return;
    final ok = await cubit.addEntry(
      title: result.title,
      body: result.body,
      at: DateTime.now(),
    );
    if (!ok) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Couldn’t save the entry')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final shift = context.statusBarShift;
    return Stack(
      children: [
        Positioned(
          left: 0,
          top: shift,
          child: const DesignImage(
            AppAssets.journalBgGlow,
            width: 402,
            height: 560,
          ),
        ),
        CustomScrollView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          slivers: [
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: context.designTop(76)),
                  FadeSlideIn(
                    child: Padding(
                      padding: EdgeInsets.only(left: 24.r),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Your Journal', style: AppText.journalTitle),
                          SizedBox(height: 3.34.r),
                          Text(
                            'A Space To Be You',
                            style: AppText.journalSubtitle,
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 11.06.r),
                  FadeSlideIn(
                    index: 1,
                    child: Padding(
                      padding: EdgeInsets.only(left: 6.r),
                      child: OpenableJournal(onWrite: () => _addEntry(context)),
                    ),
                  ),
                  SizedBox(height: 5.r),
                  FadeSlideIn(
                    index: 2,
                    child: BlocBuilder<JournalCubit, JournalState>(
                      buildWhen: (a, b) => a.selectedMonth != b.selectedMonth,
                      builder: (context, state) => MonthSelector(
                        months: state.months,
                        selectedIndex: state.selectedIndex,
                        onSelected: context.read<JournalCubit>().selectMonthAt,
                      ),
                    ),
                  ),
                  SizedBox(height: 15.r),
                  const Center(child: DividerOrnament()),
                  SizedBox(height: 23.8.r),
                  FadeSlideIn(
                    index: 3,
                    child: Padding(
                      padding: EdgeInsets.only(left: 25.5.r, right: 26.4.r),
                      child: Row(
                        children: [
                          Expanded(
                            child: Semantics(
                              header: true,
                              child: Text(
                                'Recent Entries',
                                style: AppText.recentEntries,
                              ),
                            ),
                          ),
                          Pressable(
                            onTap: () => _addEntry(context),
                            semanticLabel: 'Add entry',
                            child: Row(
                              children: [
                                const PlusIcon(
                                  size: 13.5,
                                  color: AppColors.tealLink,
                                ),
                                SizedBox(width: 6.9.r),
                                Text('Add Entry', style: AppText.addEntry),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 14.4.r),
                  const _EntriesList(),
                  SizedBox(height: 26.r + context.navBarHeight),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _EntriesList extends StatelessWidget {
  const _EntriesList();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<JournalCubit, JournalState>(
      builder: (context, state) {
        final Widget content = switch (state.status) {
          JournalStatus.loading when state.entries.isEmpty => SizedBox(
            key: const ValueKey('loading'),
            height: 110.r,
            child: const Center(
              child: CircularProgressIndicator(
                color: AppColors.teal,
                strokeWidth: 2,
              ),
            ),
          ),
          JournalStatus.failure => _Message(
            key: const ValueKey('failure'),
            text: 'Couldn’t load your entries.',
            action: 'Retry',
            onAction: context.read<JournalCubit>().load,
          ),
          _ => _MonthEntries(key: ValueKey(state.selectedMonth), state: state),
        };
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 320),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          layoutBuilder: (current, previous) => Stack(
            alignment: Alignment.topCenter,
            children: [...previous, ?current],
          ),
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween(
                begin: const Offset(0, 0.04),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          ),
          child: content,
        );
      },
    );
  }
}

class _MonthEntries extends StatelessWidget {
  const _MonthEntries({super.key, required this.state});

  final JournalState state;

  @override
  Widget build(BuildContext context) {
    final entries = state.visibleEntries;
    if (entries.isEmpty) {
      return const _Message(
        text: 'No entries this month yet.\nTap “Add Entry” to write one.',
      );
    }
    return Column(
      children: [
        for (var i = 0; i < entries.length; i++) ...[
          if (i > 0) SizedBox(height: 15.r),
          FadeSlideIn(
            key: ValueKey(entries[i].id),
            index: entries[i].id == state.lastAddedId ? 0 : i,
            child: Padding(
              padding: EdgeInsets.only(left: 24.r, right: 26.r),
              child: JournalEntryCard(
                entry: entries[i],
                onTap: () => Navigator.of(
                  context,
                ).push(JournalEntryDetailPage.route(entries[i])),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({super.key, required this.text, this.action, this.onAction});

  final String text;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 110.r,
      width: double.infinity,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(text, textAlign: TextAlign.center, style: AppText.cardSubtitle),
          if (action != null)
            TextButton(
              onPressed: onAction,
              child: Text(action!, style: AppText.addEntry),
            ),
        ],
      ),
    );
  }
}
