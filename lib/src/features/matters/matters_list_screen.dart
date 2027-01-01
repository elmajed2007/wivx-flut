import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:flutter_gen/gen_l10n/app_localizations.dart';

import '../../data/matters_repository.dart';
import '../../state/auth_controller.dart';
import '../../state/matters_providers.dart';
import '../../widgets/async_view.dart';

class MattersListScreen extends ConsumerWidget {
  const MattersListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final matters = ref.watch(mattersListProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l.mattersTitle),
        actions: [
          IconButton(
            tooltip: l.logout,
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authProvider.notifier).logout(),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(mattersListProvider);
          await ref.read(mattersListProvider.future);
        },
        child: AsyncView<List<Matter>>(
          value: matters,
          onRetry: () => ref.invalidate(mattersListProvider),
          data: (list) {
            if (list.isEmpty) {
              return ListView(
                children: [
                  const SizedBox(height: 120),
                  Center(child: Text(l.noMatters)),
                ],
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: list.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, i) => _MatterCard(matter: list[i]),
            );
          },
        ),
      ),
    );
  }
}

class _MatterCard extends StatelessWidget {
  const _MatterCard({required this.matter});
  final Matter matter;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        title: Text(matter.title, maxLines: 2, overflow: TextOverflow.ellipsis),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _Chip(text: matter.isOpen ? l.stateOpen : l.stateClosed,
                  color: matter.isOpen ? scheme.primary : scheme.outline),
              if (matter.lead.isNotEmpty) Text(matter.lead, style: Theme.of(context).textTheme.bodySmall),
              if (matter.openRequests > 0)
                _Chip(text: l.requestsBadge(matter.openRequests), color: scheme.tertiary),
            ],
          ),
        ),
        trailing: matter.unread > 0
            ? CircleAvatar(
                radius: 12,
                backgroundColor: scheme.error,
                child: Text('${matter.unread}',
                    style: const TextStyle(color: Colors.white, fontSize: 12)),
              )
            : const Icon(Icons.chevron_left),
        onTap: () => context.go('/matter/${matter.id}'),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.text, required this.color});
  final String text;
  final Color color;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(text, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }
}
