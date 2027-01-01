import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flutter_gen/gen_l10n/app_localizations.dart';

import '../../data/auth_repository.dart';
import '../../state/auth_controller.dart';
import '../../widgets/async_view.dart';

class AccountScreen extends ConsumerWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final profile = ref.watch(profileProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l.accountTitle)),
      body: AsyncView<Profile>(
        value: profile,
        onRetry: () => ref.invalidate(profileProvider),
        data: (p) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: Column(
                children: [
                  const CircleAvatar(radius: 32, child: Icon(Icons.person, size: 32)),
                  const SizedBox(height: 12),
                  Text(p.name, style: Theme.of(context).textTheme.titleLarge),
                ],
              ),
            ),
            const SizedBox(height: 24),
            if (p.office.isNotEmpty) _row(context, l.labelOffice, p.office),
            if (p.phone.isNotEmpty) _row(context, l.mobileLabel, p.phone),
            if (p.lawyers.isNotEmpty) _row(context, l.labelLawyers, p.lawyers.join('، ')),
            if (p.clients.isNotEmpty) _row(context, l.labelClients, p.clients.join('، ')),
            const SizedBox(height: 32),
            OutlinedButton.icon(
              onPressed: () => ref.read(authProvider.notifier).logout(),
              icon: const Icon(Icons.logout),
              label: Text(l.logout),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(BuildContext context, String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 96, child: Text(k, style: Theme.of(context).textTheme.bodySmall)),
            Expanded(child: Text(v)),
          ],
        ),
      );
}
