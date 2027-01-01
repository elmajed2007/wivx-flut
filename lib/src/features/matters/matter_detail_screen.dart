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
        onPressed: () => context.go('/matter/$id/messages'),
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
            if (m.hearings.isNotEmpty) ...[
              const SizedBox(height: 16),
              _Section(title: l.sectionHearings),
              ...m.hearings.map((h) => _HearingTile(h: h)),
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
                  )),
            ],
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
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
  const _HearingTile({required this.h});
  final Hearing h;
  @override
  Widget build(BuildContext context) {
    final bits = [h.court, h.place, h.lawyer].where((e) => e.isNotEmpty).join(' · ');
    return ListTile(
      dense: true,
      leading: const Icon(Icons.event_outlined),
      title: Text(h.atLocal),
      subtitle: bits.isEmpty ? null : Text(bits),
    );
  }
}
