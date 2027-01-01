import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import 'package:flutter_gen/gen_l10n/app_localizations.dart';

import '../../data/matters_repository.dart';
import '../../state/matters_providers.dart';
import '../../widgets/async_view.dart';

class RequestScreen extends ConsumerStatefulWidget {
  const RequestScreen({super.key, required this.rid});
  final String rid;

  @override
  ConsumerState<RequestScreen> createState() => _RequestScreenState();
}

class _RequestScreenState extends ConsumerState<RequestScreen> {
  bool _busy = false;

  MattersRepository get _repo => ref.read(mattersRepositoryProvider);

  Future<void> _guard(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
      ref.invalidate(requestDetailProvider(widget.rid));
    } catch (_) {
      if (mounted) {
        final l = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l.errorGeneric)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _add(ImageSource source) async {
    final x = await ImagePicker()
        .pickImage(source: source, imageQuality: 70, maxWidth: 2200);
    if (x == null) return;
    final bytes = await x.readAsBytes();
    await _guard(() => _repo.uploadPage(widget.rid, bytes, x.mimeType ?? 'image/jpeg'));
  }

  Future<void> _send() async {
    await _guard(() => _repo.sendRequest(widget.rid));
    if (mounted) {
      ref.invalidate(mattersListProvider);
      context.pop();
    }
  }

  Future<void> _cannot() async {
    final l = AppLocalizations.of(context)!;
    final text = await _reasonDialog(l);
    if (text == null || text.trim().length < 3) return;
    await _guard(() => _repo.cannotRequest(widget.rid, text.trim()));
    if (mounted) {
      ref.invalidate(mattersListProvider);
      context.pop();
    }
  }

  Future<String?> _reasonDialog(AppLocalizations l) {
    final c = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.cannotProvide),
        content: TextField(
          controller: c,
          minLines: 2,
          maxLines: 4,
          decoration: InputDecoration(hintText: l.cannotReasonHint),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, c.text), child: Text(l.submit)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final req = ref.watch(requestDetailProvider(widget.rid));

    return Scaffold(
      appBar: AppBar(title: Text(l.requestTitle)),
      body: AsyncView<RequestDetail>(
        value: req,
        onRetry: () => ref.invalidate(requestDetailProvider(widget.rid)),
        data: (r) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(r.title, style: Theme.of(context).textTheme.titleLarge),
            if (r.text.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(r.text),
            ],
            if (r.due.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text('${l.fieldDue}: ${r.due}',
                  style: Theme.of(context).textTheme.bodySmall),
            ],
            const Divider(height: 32),
            Text(l.uploadedPages(r.pages.length),
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            if (r.pages.isEmpty)
              Text(l.noPagesYet, style: Theme.of(context).textTheme.bodySmall),
            for (final p in r.pages)
              ListTile(
                dense: true,
                leading: const Icon(Icons.insert_drive_file_outlined),
                title: Text(l.pageNumber(p)),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: _busy ? null : () => _guard(() => _repo.deletePage(widget.rid, p)),
                ),
              ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _busy ? null : () => _add(ImageSource.camera),
                    icon: const Icon(Icons.photo_camera_outlined),
                    label: Text(l.fromCamera),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _busy ? null : () => _add(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library_outlined),
                    label: Text(l.fromGallery),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: (_busy || r.pages.isEmpty) ? null : _send,
              child: Text(l.sendRequest),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _busy ? null : _cannot,
              child: Text(l.cannotProvide),
            ),
          ],
        ),
      ),
    );
  }
}
