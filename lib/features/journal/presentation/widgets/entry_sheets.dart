import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/responsive/design_scale.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/journal_entry.dart';

typedef NewEntry = ({String title, String body});

Future<NewEntry?> showAddEntrySheet(BuildContext context) {
  return showModalBottomSheet<NewEntry>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _AddEntrySheet(),
  );
}

Future<void> showEntryDetailSheet(BuildContext context, JournalEntry entry) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _SheetFrame(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            DateFormat('EEEE, d MMMM · hh:mm a').format(entry.createdAt),
            style: AppText.entryTime.copyWith(fontSize: 12.r),
          ),
          SizedBox(height: 8.r),
          Text(entry.title, style: AppText.recentEntries),
          SizedBox(height: 12.r),
          Text(entry.body, style: AppText.guidanceBody(AppColors.body)),
        ],
      ),
    ),
  );
}

class _SheetFrame extends StatelessWidget {
  const _SheetFrame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.yellow11,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        ),
        padding: EdgeInsets.fromLTRB(
          24.r,
          12.r,
          24.r,
          24.r + MediaQuery.paddingOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40.r,
              height: 4.r,
              decoration: BoxDecoration(
                color: AppColors.chipBorder,
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
            SizedBox(height: 20.r),
            child,
          ],
        ),
      ),
    );
  }
}

class _AddEntrySheet extends StatefulWidget {
  const _AddEntrySheet();

  @override
  State<_AddEntrySheet> createState() => _AddEntrySheetState();
}

class _AddEntrySheetState extends State<_AddEntrySheet> {
  final _title = TextEditingController();
  final _body = TextEditingController();

  @override
  void initState() {
    super.initState();
    _title.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  InputDecoration _decoration(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: AppText.cardSubtitle.copyWith(color: AppColors.muted),
    filled: true,
    fillColor: AppColors.white,
    contentPadding: EdgeInsets.symmetric(horizontal: 16.r, vertical: 14.r),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16.r),
      borderSide: const BorderSide(color: AppColors.chipBorder),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16.r),
      borderSide: const BorderSide(color: AppColors.chipBorder),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16.r),
      borderSide: const BorderSide(color: AppColors.teal),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final canSave = _title.text.trim().isNotEmpty;
    return _SheetFrame(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('New Entry', style: AppText.recentEntries),
          SizedBox(height: 16.r),
          TextField(
            controller: _title,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            style: AppText.entryTitle,
            decoration: _decoration('Give today a title'),
          ),
          SizedBox(height: 12.r),
          TextField(
            controller: _body,
            minLines: 3,
            maxLines: 6,
            textCapitalization: TextCapitalization.sentences,
            style: AppText.guidanceBody(AppColors.body),
            decoration: _decoration('What’s on your mind?'),
          ),
          SizedBox(height: 20.r),
          AnimatedOpacity(
            duration: const Duration(milliseconds: 200),
            opacity: canSave ? 1 : 0.4,
            child: FilledButton(
              onPressed: canSave
                  ? () => Navigator.pop<NewEntry>(context, (
                      title: _title.text,
                      body: _body.text,
                    ))
                  : null,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                disabledBackgroundColor: AppColors.primary,
                minimumSize: Size.fromHeight(48.r),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24.r),
                ),
              ),
              child: Text(
                'Save Entry',
                style: AppText.monthChip(selected: true),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
