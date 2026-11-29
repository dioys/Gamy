import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import 'store.dart';

// Gamy's contact: the terms, the Wikipedia name tag and Settings > Report a problem all use this one address.
const contactEmail = 'gamyd022@gmail.com';

// The email a report opens: the student's concern already filled in, nothing sent until they press Send in
// their own email app.
Uri reportMail(String what) => Uri(
      scheme: 'mailto',
      path: contactEmail,
      query: 'subject=${Uri.encodeComponent(store.t('report_subject'))}'
          '&body=${Uri.encodeComponent('${store.t('report_body')}\n\n$what')}',
    );

// What a student can report from Settings (Nov 29). "Other" lets them write their own concern.
// Google Play requires a way to report offensive AI-made content: "rp_offensive" is that.
const reportReasons = ['rp_buttons', 'rp_wrong_answer', 'rp_wrong_question', 'rp_slow', 'rp_offensive', 'rp_other'];

// Settings > Report a problem: pick what's wrong (or Other and write it), add details, then it opens the email.
Future<void> reportProblem(BuildContext context) async {
  final t = store.t, details = TextEditingController();
  String? picked;
  final send = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(builder: (ctx, update) {
      // "Other" needs words; the rest can be sent as they are.
      final ready = picked != null && (picked != 'rp_other' || details.text.trim().isNotEmpty);
      return AlertDialog(
        title: Text(t('report_problem')),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t('report_pick')),
            const SizedBox(height: 8),
            Wrap(spacing: 6, runSpacing: 6, children: [
              for (final r in reportReasons)
                ChoiceChip(label: Text(t(r)), selected: picked == r, onSelected: (_) => update(() => picked = r)),
            ]),
            const SizedBox(height: 12),
            TextField(
              controller: details,
              minLines: 2,
              maxLines: 5,
              onChanged: (_) => update(() {}),
              decoration: InputDecoration(
                hintText: t(picked == 'rp_other' ? 'report_other_hint' : 'report_details'),
                border: const OutlineInputBorder(),
              ),
            ),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(t('cancel'))),
          FilledButton(onPressed: ready ? () => Navigator.pop(ctx, true) : null, child: Text(t('report_send'))),
        ],
      );
    }),
  );
  // Not disposed here: the dialog is still fading out and using it (Nov 29 crash). It is freed with the dialog.
  final words = details.text.trim();
  if (send != true || picked == null || !context.mounted) return;
  await report(context, '${t(picked!)}${words.isEmpty ? '' : '\n$words'}');
}

// Opens the email app; with no email app (common on Windows), copies the address and says where to send it.
Future<void> report(BuildContext context, String what) async {
  final bar = ScaffoldMessenger.of(context);
  var opened = false;
  try {
    opened = await launchUrl(reportMail(what));
  } catch (_) {}
  if (opened) return;
  await Clipboard.setData(ClipboardData(text: '$contactEmail\n\n$what'));
  bar.showSnackBar(SnackBar(content: Text(store.t('report_copied').replaceFirst('{email}', contactEmail))));
}
