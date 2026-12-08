import 'package:flutter/material.dart';

import '../core/core.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';
import '../widgets/app_button.dart';
import '../widgets/fieldset_panel.dart';
import '../widgets/form_styles.dart';
import '../widgets/status_panels.dart';
import 'package:go_router/go_router.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false, _show = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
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
      await auth.login(_email.text, _password.text);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = e.status == 429
            ? 'Too many attempts. Please wait a minute and try again.'
            : e.status == 401
                ? 'Incorrect email or password.'
                : e.fullMessage;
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
                FieldsetPanel(legend: 'Sign in', children: [
                  AutofillGroup(
                    child: Form(
                      key: _form,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (_error != null) ...[
                            ErrorBanner(_error!),
                            const SizedBox(height: 12)
                          ],
                          TextFormField(
                            controller: _email,
                            keyboardType: TextInputType.emailAddress,
                            autofillHints: const [
                              AutofillHints.username,
                              AutofillHints.email
                            ],
                            textInputAction: TextInputAction.next,
                            cursorColor: p.accent,
                            style: fieldStyle,
                            decoration:
                                inputDecoration(context, label: 'Email'),
                            validator: (v) => (v == null || !v.contains('@'))
                                ? 'Enter your email address'
                                : null,
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _password,
                            obscureText: !_show,
                            autofillHints: const [AutofillHints.password],
                            cursorColor: p.accent,
                            style: fieldStyle,
                            onFieldSubmitted: (_) => _submit(),
                            decoration:
                                inputDecoration(context, label: 'Password')
                                    .copyWith(
                              suffixIcon: IconButton(
                                tooltip:
                                    _show ? 'Hide password' : 'Show password',
                                icon: Icon(
                                  _show
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  size: 18,
                                ),
                                onPressed: () => setState(() => _show = !_show),
                              ),
                            ),
                            validator: (v) => (v == null || v.length < 6)
                                ? 'Enter your password'
                                : null,
                          ),
                          const SizedBox(height: 16),
                          AppButton(
                            _busy ? 'Signing in…' : 'Sign in',
                            style: AppButtonStyle.primary,
                            onPressed: _submit,
                          ),
                          const SizedBox(height: 8),
                          AppButton(
                            'Create an account',
                            style: AppButtonStyle.ghost,
                            onPressed: () => context.go('/register'),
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
