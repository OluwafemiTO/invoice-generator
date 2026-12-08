import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/core.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';
import '../widgets/app_button.dart';
import '../widgets/fieldset_panel.dart';
import '../widgets/form_styles.dart';
import '../widgets/status_panels.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false, _show = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      // On success the router sees the new session and moves on by itself.
      await auth.register(_name.text, _email.text, _password.text);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = switch (e.status) {
          409 => 'An account with that email already exists. Try signing in instead.',
          403 => 'Creating new accounts is turned off.',
          429 => 'Too many attempts. Please try again later.',
          _ => e.fullMessage,
        };
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = 'Something went wrong. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final fieldStyle = sans(14, c: p.text, height: 1.4);
    return Scaffold(
      backgroundColor: p.page,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Invoice Generator',
                    textAlign: TextAlign.center, style: grotesk(28, c: p.text)),
                const SizedBox(height: 24),
                FieldsetPanel(legend: 'Create an account', children: [
                  AutofillGroup(
                    child: Form(
                      key: _form,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (_error != null) ...[ErrorBanner(_error!), const SizedBox(height: 12)],
                          TextFormField(
                            controller: _name,
                            textCapitalization: TextCapitalization.words,
                            autofillHints: const [AutofillHints.name],
                            textInputAction: TextInputAction.next,
                            cursorColor: p.accent,
                            style: fieldStyle,
                            decoration: inputDecoration(context, label: 'Your name'),
                            validator: (v) =>
                                (v == null || v.trim().isEmpty) ? 'Enter your name' : null,
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _email,
                            keyboardType: TextInputType.emailAddress,
                            autofillHints: const [AutofillHints.newUsername, AutofillHints.email],
                            textInputAction: TextInputAction.next,
                            cursorColor: p.accent,
                            style: fieldStyle,
                            decoration: inputDecoration(context, label: 'Email'),
                            validator: (v) =>
                                (v == null || !v.contains('@')) ? 'Enter your email address' : null,
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _password,
                            obscureText: !_show,
                            autofillHints: const [AutofillHints.newPassword],
                            textInputAction: TextInputAction.next,
                            cursorColor: p.accent,
                            style: fieldStyle,
                            decoration: inputDecoration(context, label: 'Password (8 or more characters)')
                                .copyWith(
                              suffixIcon: IconButton(
                                tooltip: _show ? 'Hide password' : 'Show password',
                                icon: Icon(
                                  _show ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                  size: 18,
                                ),
                                onPressed: () => setState(() => _show = !_show),
                              ),
                            ),
                            validator: (v) => (v == null || v.length < 8)
                                ? 'Use at least 8 characters'
                                : v.length > 64
                                    ? 'Use 64 characters or fewer'
                                    : null,
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _confirm,
                            obscureText: !_show,
                            autofillHints: const [AutofillHints.newPassword],
                            cursorColor: p.accent,
                            style: fieldStyle,
                            onFieldSubmitted: (_) => _submit(),
                            decoration: inputDecoration(context, label: 'Confirm password'),
                            validator: (v) =>
                                v != _password.text ? 'The passwords do not match' : null,
                          ),
                          const SizedBox(height: 16),
                          AppButton(
                            _busy ? 'Creating account…' : 'Create account',
                            style: AppButtonStyle.primary,
                            onPressed: _submit,
                          ),
                          const SizedBox(height: 8),
                          AppButton(
                            'I already have an account',
                            style: AppButtonStyle.ghost,
                            onPressed: () => context.go('/login'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}