import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/responsive/design_scale.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/line_icons.dart';
import '../../../../core/widgets/pressable.dart';
import '../../domain/entities/journal_entry.dart';

class JournalEntryCard extends StatelessWidget {
  const JournalEntryCard({super.key, required this.entry, this.onTap});

  final JournalEntry entry;
  final VoidCallback? onTap;

  static Object heroTag(String entryId) => 'journal-entry-$entryId';

  @override
  Widget build(BuildContext context) {
    final date = entry.createdAt;
    final radius = BorderRadius.circular(24.r);
    return Pressable(
      onTap: onTap,
      pressedScale: 0.98,
      semanticLabel: '${entry.title}, ${DateFormat('d MMMM').format(date)}',
      child: Hero(
        tag: heroTag(entry.id),
        child: Material(
          type: MaterialType.transparency,
          child: Container(
            width: 352.r,
            height: 110.r,
            decoration: BoxDecoration(
              borderRadius: radius,
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppColors.entryBorderTop, AppColors.entryBorderBottom],
              ),
            ),
            padding: EdgeInsets.all(1.r),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(23.r),
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [AppColors.entryTop, AppColors.entryBottom],
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    left: -1.r,
                    width: 88.r,
                    top: 15.8.r,
                    child: Column(
                      children: [
                        Text('${date.day}', style: AppText.entryDay),
                        SizedBox(height: 5.2.r),
                        Text(
                          DateFormat('MMM').format(date),
                          style: AppText.entryMonth,
                        ),
                        SizedBox(height: 8.3.r),
                        Text(
                          DateFormat('EEE').format(date),
                          style: AppText.entryWeekday,
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    left: 85.r,
                    top: 12.r,
                    child: Container(
                      width: 1.r,
                      height: 82.r,
                      color: AppColors.divider,
                    ),
                  ),
                  Positioned(
                    left: 104.r,
                    top: 17.4.r,
                    right: 40.r,
                    child: Text(
                      entry.title,
                      style: AppText.entryTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Positioned(
                    left: 320.5.r,
                    top: 29.5.r,
                    child: const ChevronIcon(
                      width: 7,
                      height: 13,
                      color: Color(0xFF000000),
                    ),
                  ),
                  Positioned(
                    left: 104.r,
                    top: 40.3.r,
                    width: 212.r,
                    child: Text(
                      entry.body,
                      style: AppText.entryBody,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Positioned(
                    left: 104.r,
                    top: 85.r,
                    child: Text(
                      DateFormat('hh:mm a').format(date),
                      style: AppText.entryTime,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
