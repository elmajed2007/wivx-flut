import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:flutter_gen/gen_l10n/app_localizations.dart';

import '../../data/matters_repository.dart';
import '../../state/matters_providers.dart';
import '../../widgets/async_view.dart';

class MatterDetailScreen extends ConsumerWidget {
  const MatterDetailScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final detail = ref.watch(matterDetailProvider(id));

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_forward),
          onPressed: () => context.go('/home'),
        ),
        title: Text(l.matterTitle),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/matter/$id/messages'),
        icon: const Icon(Icons.chat_bubble_outline),
        label: Text(l.messagesTitle),
      ),
      body: AsyncView<MatterDetail>(
        value: detail,
        onRetry: () => ref.invalidate(matterDetailProvider(id)),
        data: (m) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(m.title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            _facts(context, l, m),
            if (m.requests.isNotEmpty) ...[
              const SizedBox(height: 16),
              _Section(title: l.sectionRequests),
              ...m.requests.map((r) => Card(
                    color: Theme.of(context).colorScheme.tertiaryContainer,
                    child: ListTile(
                      leading: const Icon(Icons.upload_file_outlined),
                      title: Text(r.title),
                      subtitle: r.due.isEmpty ? null : Text('${l.fieldDue}: ${r.due}'),
                      trailing: const Icon(Icons.chevron_left),
                      onTap: () => context.push('/request/${r.id}'),
                    ),
                  )),
            ],
            if (m.hearings.isNotEmpty) ...[
              const SizedBox(height: 16),
              _Section(title: l.sectionHearings),
              ...m.hearings.map((h) => _HearingTile(
                    h: h,
                    onAnswer: (attend) => _answer(context, ref, h.id, attend),
                  )),
            ],
            if (m.updates.isNotEmpty) ...[
              const SizedBox(height: 16),
              _Section(title: l.sectionUpdates),
              ...m.updates.map((u) => ListTile(
                    dense: true,
                    leading: const Icon(Icons.fiber_manual_record, size: 10),
                    title: Text(u.text),
                    subtitle: Text(u.at),
                  )),
            ],
            if (m.documents.isNotEmpty) ...[
              const SizedBox(height: 16),
              _Section(title: l.sectionDocuments),
              ...m.documents.map((d) => ListTile(
                    dense: true,
                    leading: const Icon(Icons.description_outlined),
                    title: Text(d.name),
                    subtitle: Text(l.documentPages(d.pages)),
                    trailing: const Icon(Icons.chevron_left),
                    onTap: () => context.push('/doc/${d.id}',
                        extra: {'pages': d.pages, 'name': d.name}),
                  )),
            ],
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  Future<void> _answer(BuildContext context, WidgetRef ref, String hid, bool attend) async {
    final l = AppLocalizations.of(context)!;
    String reason = '';
    if (!attend) {
      final c = TextEditingController();
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l.excuseTitle),
          content: TextField(
            controller: c,
            minLines: 2,
            maxLines: 4,
            decoration: InputDecoration(hintText: l.excuseHint),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.submit)),
          ],
        ),
      );
      if (ok != true || c.text.trim().length < 3) return;
      reason = c.text.trim();
    }
    try {
      await ref.read(mattersRepositoryProvider).answerHearing(hid, attend, reason);
      ref.invalidate(matterDetailProvider(id));
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l.errorGeneric)));
      }
    }
  }

  Widget _facts(BuildContext context, AppLocalizations l, MatterDetail m) {
    final rows = <({String k, String v})>[
      (k: l.fieldState, v: m.isOpen ? l.stateOpen : l.stateClosed),
      if (m.lead.isNotEmpty) (k: l.fieldLead, v: m.lead),
      if (m.court.isNotEmpty) (k: l.fieldCourt, v: m.court),
      if (m.caseNumber.isNotEmpty) (k: l.fieldCaseNumber, v: m.caseNumber),
      if (m.opponents.isNotEmpty) (k: l.fieldOpponents, v: m.opponents.join('، ')),
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            for (final r in rows)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 96,
                      child: Text(r.k,
                          style: Theme.of(context).textTheme.bodySmall),
                    ),
                    Expanded(child: Text(r.v)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title});
  final String title;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Text(title,
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w700)),
      );
}

class _HearingTile extends StatelessWidget {
  const _HearingTile({required this.h, required this.onAnswer});
  final Hearing h;
  final void Function(bool attend) onAnswer;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final bits = [h.court, h.place, h.lawyer].where((e) => e.isNotEmpty).join(' · ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListTile(
          dense: true,
          leading: const Icon(Icons.event_outlined),
          title: Text(h.atLocal),
          subtitle: bits.isEmpty ? null : Text(bits),
        ),
        if (h.awaitingAnswer)
          Padding(
            padding: const EdgeInsets.only(right: 16, left: 16, bottom: 8),
            child: Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: () => onAnswer(true),
                    child: Text(l.attend),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => onAnswer(false),
                    child: Text(l.excuse),
                  ),
                ),
              ],
            ),
          )
        else if (h.clientNeeded && h.clientAnswer.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(right: 16, left: 16, bottom: 8),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                h.clientAnswer == 'yes' ? l.answeredAttend : l.answeredExcuse,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ),
      ],
    );
  }
}
