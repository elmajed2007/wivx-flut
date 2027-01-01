import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:flutter_gen/gen_l10n/app_localizations.dart';

import '../../data/matters_repository.dart';
import '../../state/matters_providers.dart';
import '../../widgets/async_view.dart';

class MatterMessagesScreen extends ConsumerStatefulWidget {
  const MatterMessagesScreen({super.key, required this.id});
  final String id;

  @override
  ConsumerState<MatterMessagesScreen> createState() => _MatterMessagesScreenState();
}

class _MatterMessagesScreenState extends ConsumerState<MatterMessagesScreen> {
  final TextEditingController _text = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _text.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() => _sending = true);
    try {
      await ref.read(mattersRepositoryProvider).send(widget.id, text);
      _text.clear();
      ref.invalidate(threadProvider(widget.id));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final thread = ref.watch(threadProvider(widget.id));

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_forward),
          onPressed: () => context.go('/matter/${widget.id}'),
        ),
        title: Text(l.messagesTitle),
      ),
      body: Column(
        children: [
          Expanded(
            child: AsyncView<Thread>(
              value: thread,
              onRetry: () => ref.invalidate(threadProvider(widget.id)),
              data: (t) {
                if (t.messages.isEmpty) {
                  return Center(child: Text(l.noMessages));
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: t.messages.length,
                  itemBuilder: (context, i) => _Bubble(message: t.messages[i]),
                );
              },
            ),
          ),
          if (thread.valueOrNull?.open ?? false) _composer(context, l),
        ],
      ),
    );
  }

  Widget _composer(BuildContext context, AppLocalizations l) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _text,
                minLines: 1,
                maxLines: 4,
                textInputAction: TextInputAction.newline,
                decoration: InputDecoration(
                  hintText: l.messageHint,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              onPressed: _sending ? null : _send,
              icon: _sending
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.send),
            ),
          ],
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message});
  final Message message;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final mine = message.fromClient;
    final bg = mine ? scheme.primary : scheme.surfaceContainerHighest;
    final fg = mine ? Colors.white : scheme.onSurface;
    return Align(
      alignment: mine ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        constraints: BoxConstraints(
            maxWidth: MediaQuery.sizeOf(context).width * 0.78),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (message.author.isNotEmpty)
              Text(message.author,
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: fg.withValues(alpha: 0.8))),
            Text(message.text, style: TextStyle(color: fg)),
          ],
        ),
      ),
    );
  }
}
