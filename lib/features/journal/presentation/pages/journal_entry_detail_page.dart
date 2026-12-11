import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/responsive/design_scale.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/design_image.dart';
import '../../../../core/widgets/fade_slide_in.dart';
import '../../../../core/widgets/line_icons.dart';
import '../../../../core/widgets/ornaments.dart';
import '../../../../core/widgets/pressable.dart';
import '../../domain/entities/journal_entry.dart';
import '../widgets/journal_entry_card.dart';

class JournalEntryDetailPage extends StatelessWidget {
  const JournalEntryDetailPage({super.key, required this.entry});

  final JournalEntry entry;

  static Route<void> route(JournalEntry entry) => PageRouteBuilder<void>(
    transitionDuration: const Duration(milliseconds: 480),
    reverseTransitionDuration: const Duration(milliseconds: 380),
    pageBuilder: (_, _, _) => JournalEntryDetailPage(entry: entry),
    transitionsBuilder: (_, animation, _, child) => FadeTransition(
      opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
      child: child,
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.yellow11,
      body: Stack(
        children: [
          const Positioned(
            left: 0,
            top: 0,
            child: DesignImage(
              AppAssets.journalBgGlow,
              width: 402,
              height: 560,
            ),
          ),
          SafeArea(
            bottom: false,
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                24.r,
                12.r,
                26.r,
                32.r + MediaQuery.paddingOf(context).bottom,
              ),
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Pressable(
                    onTap: () => Navigator.of(context).pop(),
                    semanticLabel: 'Back to',
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 10.r),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Transform.flip(
                            flipX: true,
                            child: const ChevronIcon(
                              width: 7,
                              height: 13,
                              color: AppColors.tealLink,
                            ),
                          ),
                          SizedBox(width: 8.r),
                          Text('Journal', style: AppText.addEntry),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 12.r),
                JournalEntryCard(entry: entry),
                SizedBox(height: 24.r),
                FadeSlideIn(
                  index: 4,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Center(child: DividerOrnament()),
                      SizedBox(height: 20.r),
                      Text(
                        DateFormat(
                          'EEEE, d MMMM · hh:mm a',
                        ).format(entry.createdAt),
                        style: AppText.entryTime.copyWith(fontSize: 12.r),
                      ),
                      SizedBox(height: 8.r),
                      Text(entry.title, style: AppText.recentEntries),
                      SizedBox(height: 12.r),
                      Text(
                        entry.body,
                        style: AppText.guidanceBody(AppColors.body),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
