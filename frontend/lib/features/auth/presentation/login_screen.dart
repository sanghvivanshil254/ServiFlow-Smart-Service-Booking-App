import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:serviflow/core/theme/app_theme.dart';
import 'package:serviflow/core/utils/validators.dart';
import 'package:serviflow/features/auth/presentation/auth_provider.dart';
import 'package:serviflow/features/auth/presentation/widgets/auth_job_book_shell.dart';
import 'package:serviflow/l10n/app_localizations.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  // shortcut: hardcoded seeded demo accounts, gate or remove before production release.
  static const _demoCredentials = <String, (String email, String password)>{
    'user': ('user@serviflow.com', 'User@123'),
    'admin': ('admin@serviflow.com', 'Admin@123'),
  };

  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  String? _selectedDemoRole;
  bool _submitting = false;
  bool _obscure = true;
  String? _errorMsg;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _quickLogin(String role) {
    final creds = _demoCredentials[role];
    if (creds == null || _submitting) return;
    setState(() => _selectedDemoRole = role);
    _emailCtrl.text = creds.$1;
    _passwordCtrl.text = creds.$2;
    _submit();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _submitting = true;
      _errorMsg = null;
    });
    try {
      await ref.read(authProvider.notifier).login(
            email: _emailCtrl.text,
            password: _passwordCtrl.text,
          );
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMsg = e.toString();
          _selectedDemoRole = null;
        });
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final jc = context.jobColors;
    return AuthJobBookScaffold(
      title: l10n.loginTitle,
      subtitle: l10n.loginSubtitle,
      errorMessage: _errorMsg,
      formBody: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: l10n.emailLabel,
                prefixIcon: const Icon(Icons.email_outlined),
              ),
              validator: (v) => Validators.email(v, l10n: l10n),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _passwordCtrl,
              obscureText: _obscure,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submitting ? null : _submit(),
              decoration: InputDecoration(
                labelText: l10n.passwordLabel,
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
              validator: (v) =>
                  Validators.requiredField(v, label: l10n.passwordLabel, l10n: l10n),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _submitting ? null : _submit,
              child: _submitting
                  ? SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: jc.onOrange),
                    )
                  : Text(l10n.loginButton),
            ),
            const SizedBox(height: 18),
            Divider(height: 1, color: jc.hairline),
            const SizedBox(height: 14),
            Text(
              l10n.quickDemoLoginLabel,
              textAlign: TextAlign.center,
              style: AppTheme.mono(
                context,
                fontSize: 10.5,
                color: jc.muted,
                letterSpacing: 1.0,
              ),
            ),
            const SizedBox(height: 10),
            SegmentedButton<String>(
              emptySelectionAllowed: true,
              showSelectedIcon: false,
              selected: {if (_selectedDemoRole != null) _selectedDemoRole!},
              segments: [
                ButtonSegment(
                  value: 'user',
                  icon: const Icon(Icons.person_outline_rounded, size: 18),
                  label: Text(l10n.demoUserLabel, maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
                ButtonSegment(
                  value: 'admin',
                  icon: const Icon(Icons.admin_panel_settings_outlined, size: 18),
                  label: Text(l10n.demoAdminLabel, maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
              ],
              onSelectionChanged: _submitting
                  ? null
                  : (selection) {
                      if (selection.isNotEmpty) {
                        _quickLogin(selection.first);
                      }
                    },
            ),
          ],
        ),
      ),
      footerAction: TextButton(
        onPressed: _submitting ? null : () => context.go('/register'),
        child: Text(l10n.noAccountPrompt),
      ),
    );
  }
}
