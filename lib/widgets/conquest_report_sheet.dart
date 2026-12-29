import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../conquest/conquest_interaction.dart';
import '../conquest/conquest_interaction_providers.dart';
import '../core/theme.dart';
import '../l10n/app_localizations.dart';
import '../services/analytics_service.dart';

Future<ReportConquestPostResult?> showConquestReportSheet(
  BuildContext context, {
  required String postId,
}) =>
    showModalBottomSheet<ReportConquestPostResult>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _ConquestReportSheet(postId: postId),
    );

class _ConquestReportSheet extends ConsumerStatefulWidget {
  const _ConquestReportSheet({required this.postId});
  final String postId;

  @override
  ConsumerState<_ConquestReportSheet> createState() =>
      _ConquestReportSheetState();
}

class _ConquestReportSheetState extends ConsumerState<_ConquestReportSheet> {
  final _details = TextEditingController();
  ReportReason _reason = ReportReason.spam;
  bool _submitting = false;

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) return;
    final l = AppLocalizations.of(context);
    setState(() => _submitting = true);
    try {
      final result = await ref
          .read(conquestInteractionControllerProvider)
          .report(widget.postId, _reason, details: _details.text);
      if (result.created) {
        logAnalyticsBestEffort(
          () => ref
              .read(analyticsServiceProvider)
              .logReportSubmitted(reason: _reason.wireValue),
        );
      }
      if (!mounted) return;
      Navigator.pop(context, result);
    } on ArgumentError {
      _show(l.invalidReportDetails);
    } catch (_) {
      _show(l.reportSubmitError);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _show(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          8,
          20,
          MediaQuery.viewInsetsOf(context).bottom +
              MediaQuery.paddingOf(context).bottom +
              20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l.reportPostAction,
                    style: AppTextStyles.headlineLarge,
                  ),
                ),
                IconButton(
                  onPressed: _submitting ? null : () => Navigator.pop(context),
                  tooltip: l.closeAction,
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              l.reportPrivacyDescription,
              style: AppTextStyles.caption,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<ReportReason>(
              initialValue: _reason,
              decoration: InputDecoration(labelText: l.reportReasonLabel),
              items: [
                for (final reason in ReportReason.values)
                  DropdownMenuItem(
                    value: reason,
                    child: Text(_reasonLabel(l, reason)),
                  ),
              ],
              onChanged: _submitting
                  ? null
                  : (value) => setState(() => _reason = value!),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _details,
              maxLength: ConquestInteractionValidation.maxReportDetailsLength,
              minLines: 2,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: l.optionalReportDetails,
              ),
            ),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: _submitting ? null : _submit,
              icon: _submitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.flag_outlined),
              label: Text(l.submitReport),
            ),
          ],
        ),
      ),
    );
  }
}

String _reasonLabel(AppLocalizations l, ReportReason reason) =>
    switch (reason) {
      ReportReason.spam => l.reportReasonSpam,
      ReportReason.harassment => l.reportReasonHarassment,
      ReportReason.hateSpeech => l.reportReasonHateSpeech,
      ReportReason.violence => l.reportReasonViolence,
      ReportReason.sexualContent => l.reportReasonSexualContent,
      ReportReason.dangerousActivity => l.reportReasonDangerousActivity,
      ReportReason.privacy => l.reportReasonPrivacy,
      ReportReason.misinformation => l.reportReasonMisinformation,
      ReportReason.other => l.reportReasonOther,
    };
