import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flutter_gen/gen_l10n/app_localizations.dart';

import '../../data/matters_repository.dart';

class DocumentViewerScreen extends ConsumerWidget {
  const DocumentViewerScreen({super.key, required this.docId, required this.pages, this.name});

  final String docId;
  final int pages;
  final String? name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final count = pages < 1 ? 1 : pages;
    return Scaffold(
      appBar: AppBar(title: Text(name?.isNotEmpty == true ? name! : l.sectionDocuments)),
      body: ListView.builder(
        itemCount: count,
        itemBuilder: (context, i) => _PageTile(
          key: ValueKey('$docId-${i + 1}'),
          docId: docId,
          position: i + 1,
          repo: ref.read(mattersRepositoryProvider),
        ),
      ),
    );
  }
}

class _PageTile extends StatelessWidget {
  const _PageTile({super.key, required this.docId, required this.position, required this.repo});

  final String docId;
  final int position;
  final MattersRepository repo;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return FutureBuilder<DocPage>(
      future: repo.page(docId, position),
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const SizedBox(
            height: 240,
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (snap.hasError || snap.data == null) {
          return _box(Text(l.errorGeneric));
        }
        final page = snap.data!;
        if (page.isImage) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: InteractiveViewer(
              maxScale: 4,
              child: Image.memory(page.bytes, fit: BoxFit.fitWidth),
            ),
          );
        }
        return _box(Text(l.pageNotImage));
      },
    );
  }

  Widget _box(Widget child) => Container(
        height: 200,
        margin: const EdgeInsets.all(12),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.black26),
          borderRadius: BorderRadius.circular(8),
        ),
        child: child,
      );
}
