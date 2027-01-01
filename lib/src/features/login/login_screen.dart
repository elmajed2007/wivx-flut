import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flutter_gen/gen_l10n/app_localizations.dart';

import '../../config.dart';
import '../../state/auth_controller.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _office =
      TextEditingController(text: ref.read(configProvider).slug);
  final TextEditingController _mobile = TextEditingController();
  final TextEditingController _code = TextEditingController();

  @override
  void dispose() {
    _office.dispose();
    _mobile.dispose();
    _code.dispose();
    super.dispose();
  }

  void _sendCode() {
    if (_formKey.currentState?.validate() ?? false) {
      ref.read(authProvider.notifier).requestCode(_office.text, _mobile.text);
    }
  }

  void _verify() {
    if (_code.text.trim().length == 6) {
      ref.read(authProvider.notifier).verify(_code.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final auth = ref.watch(authProvider);
    final awaiting = auth.status == AuthStatus.awaitingCode;

    return Scaffold(
      appBar: AppBar(title: Text(l.appTitle)),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l.loginHeading,
                    style: Theme.of(context).textTheme.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  TextFormField(
                    controller: _office,
                    enabled: !awaiting,
                    decoration: InputDecoration(
                      labelText: l.officeLabel,
                      hintText: l.officeHint,
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? l.fieldRequired : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _mobile,
                    enabled: !awaiting,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(labelText: l.mobileLabel),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? l.fieldRequired : null,
                  ),
                  if (awaiting) ...[
                    const SizedBox(height: 16),
                    if (auth.mobile != null)
                      Text(
                        l.codeSentTo(auth.mobile!),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _code,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      decoration: InputDecoration(labelText: l.codeLabel),
                    ),
                  ],
                  if (auth.error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      auth.error!,
                      style: TextStyle(color: Theme.of(context).colorScheme.error),
                    ),
                  ],
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: auth.busy
                        ? null
                        : (awaiting ? _verify : _sendCode),
                    child: auth.busy
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(awaiting ? l.signIn : l.sendCode),
                  ),
                  if (awaiting) ...[
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: auth.busy
                          ? null
                          : () => ref.read(authProvider.notifier).backToMobile(),
                      child: Text(l.changeMobile),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
