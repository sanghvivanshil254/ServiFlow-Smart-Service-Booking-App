import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:serviflow/core/theme/app_theme.dart';
import 'package:serviflow/core/utils/validators.dart';
import 'package:serviflow/core/widgets/jobcard/ink_stamp.dart';
import 'package:serviflow/core/widgets/jobcard/ticket_card.dart';
import 'package:serviflow/core/widgets/jobcard/tour_provider.dart';
import 'package:serviflow/core/widgets/jobcard/work_lamp_background.dart';
import 'package:serviflow/features/auth/presentation/auth_provider.dart';
import 'package:serviflow/features/profile/presentation/settings_provider.dart';
import 'package:serviflow/l10n/app_localizations.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _saving = false;
  String? _seededUserId;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await ref.read(authProvider.notifier).updateProfile(
            name: _nameCtrl.text,
            phone: _phoneCtrl.text,
            password: _passwordCtrl.text.isEmpty ? null : _passwordCtrl.text,
          );
      _passwordCtrl.clear();
      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.profileUpdated)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final jc = context.jobColors;
    final user = ref.watch(authProvider).valueOrNull;
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);

    if (user != null && _seededUserId != user.id) {
      _nameCtrl.text = user.name;
      _phoneCtrl.text = user.phone;
      _passwordCtrl.clear();
      _seededUserId = user.id;
    }

    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final initial = user.name.trim().isNotEmpty ? user.name.trim()[0].toUpperCase() : '?';
    final isAdmin = user.role.toLowerCase() == 'admin';
    final roleLabel = isAdmin ? l10n.roleAdmin : l10n.roleCustomer;
    final badgeCode = '#${formatTicketNumber(user.id)}';

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navProfile)),
      body: WorkLampBackground(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          children: [
            // Worker ID Card Header
            Container(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              decoration: BoxDecoration(
                color: jc.paperObject,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: jc.paperObjectBorder, width: 1.5),
              ),
              child: Column(
                children: [
                  // Lanyard slot + ID header row
                  Row(
                    children: [
                      Text(
                        l10n.workerIdHeader,
                        style: AppTheme.mono(
                          context,
                          fontSize: 10.5,
                          color: jc.onPaperObjectMuted,
                          letterSpacing: 1.0,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        width: 44,
                        height: 8,
                        decoration: BoxDecoration(
                          color: jc.paper,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: jc.paperObjectBorder, width: 1.2),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        badgeCode,
                        style: AppTheme.mono(
                          context,
                          fontSize: 11,
                          color: jc.onPaperObjectMuted,
                        ),
                      ),
                    ],
                  ),
                  Divider(height: 22, color: jc.paperObjectHairline),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: 58,
                        height: 58,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: jc.orangeTint,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: jc.paperObjectBorder, width: 1.5),
                        ),
                        child: Text(
                          initial,
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                color: jc.orange,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: jc.onPaperObject,
                                  ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              user.email,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTheme.mono(
                                context,
                                fontSize: 12,
                                color: jc.onPaperObjectMuted,
                              ),
                            ),
                            const SizedBox(height: 10),
                            InkStamp(
                              label: roleLabel,
                              color: isAdmin ? jc.blueprintBlue : jc.verifiedGreen,
                              fontSize: 10.5,
                              angle: -0.04,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        l10n.profileEditHeader,
                        style: AppTheme.mono(
                          context,
                          fontSize: 11,
                          color: jc.muted,
                          letterSpacing: 1.0,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _nameCtrl,
                        decoration: InputDecoration(labelText: l10n.nameLabel),
                        validator: (v) =>
                            Validators.requiredField(v, label: l10n.nameLabel, l10n: l10n),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _phoneCtrl,
                        keyboardType: TextInputType.phone,
                        decoration: InputDecoration(labelText: l10n.phoneLabel),
                        validator: (v) => Validators.phone(v, l10n: l10n),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _passwordCtrl,
                        obscureText: true,
                        decoration: InputDecoration(labelText: l10n.newPasswordOptionalLabel),
                        validator: (v) => Validators.password(v, optional: true, l10n: l10n),
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: _saving ? null : _saveProfile,
                        child: _saving
                            ? SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: jc.onOrange,
                                ),
                              )
                            : Text(l10n.saveProfileButton),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.appearanceTitle,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 10),
                    SegmentedButton<ThemeMode>(
                      segments: [
                        ButtonSegment(value: ThemeMode.system, label: Text(l10n.themeSystem)),
                        ButtonSegment(value: ThemeMode.light, label: Text(l10n.themeLight)),
                        ButtonSegment(value: ThemeMode.dark, label: Text(l10n.themeDark)),
                      ],
                      selected: {themeMode},
                      onSelectionChanged: (set) =>
                          ref.read(themeModeProvider.notifier).setThemeMode(set.first),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      l10n.languageTitle,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 10),
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'en', label: Text('English')),
                        ButtonSegment(value: 'gu', label: Text('ગુજરાતી')),
                      ],
                      selected: {locale.languageCode},
                      onSelectionChanged: (set) =>
                          ref.read(localeProvider.notifier).setLocaleCode(set.first),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: jc.orangeTint,
                  child: Icon(Icons.explore_outlined, color: jc.orange),
                ),
                title: Text(
                  l10n.appTourReplay,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(l10n.appTourReplaySub),
                trailing: Icon(Icons.chevron_right_rounded, color: jc.muted),
                onTap: () {
                  if (isAdmin) {
                    ref.read(adminTourTriggerProvider.notifier).state++;
                    GoRouter.maybeOf(context)?.go('/admin');
                  } else {
                    ref.read(customerTourTriggerProvider.notifier).state++;
                    GoRouter.maybeOf(context)?.go('/home');
                  }
                },
              ),
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: () => ref.read(authProvider.notifier).logout(),
              icon: const Icon(Icons.logout_rounded),
              label: Text(l10n.logoutButton),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                foregroundColor: jc.stampRed,
                side: BorderSide(color: jc.stampRed, width: 1.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
