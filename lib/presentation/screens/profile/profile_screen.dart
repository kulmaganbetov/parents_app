import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../data/models/student_model.dart';
import '../../../theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/locale_provider.dart';
import '../../providers/student_provider.dart';
import '../../widgets/app_widgets.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _parentNameCtrl = TextEditingController();
  final _childNameCtrl = TextEditingController();
  final _schoolCtrl = TextEditingController();
  final _classCtrl = TextEditingController();
  bool _editing = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadProfile());
  }

  Future<void> _loadProfile() async {
    await context.read<StudentProvider>().loadStudent();
    if (!mounted) return;
    _fillFields();
    setState(() {});
  }

  void _fillFields() {
    final auth = context.read<AuthProvider>().user;
    final student = context.read<StudentProvider>().student;
    _parentNameCtrl.text = auth?.name ?? '';
    _childNameCtrl.text = student?.childName ?? '';
    _schoolCtrl.text = student?.school ?? '';
    _classCtrl.text = student?.className ?? '';
  }

  @override
  void dispose() {
    _parentNameCtrl.dispose();
    _childNameCtrl.dispose();
    _schoolCtrl.dispose();
    _classCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    await context.read<AuthProvider>().updateName(_parentNameCtrl.text.trim());
    final studentProvider = context.read<StudentProvider>();
    final current = studentProvider.student ??
        const StudentModel(childName: '', school: '', className: '');

    await studentProvider.updateStudent(
      current.copyWith(
        childName: _childNameCtrl.text.trim(),
        school: _schoolCtrl.text.trim(),
        className: _classCtrl.text.trim(),
      ),
    );

    if (!mounted) return;
    setState(() {
      _saving = false;
      _editing = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.read<LocaleProvider>().t('save')),
        backgroundColor: AppTheme.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Future<void> _logout() async {
    await context.read<AuthProvider>().logout();
    if (!mounted) return;
    await Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.watch<LocaleProvider>().t;
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(t('profile')),
        actions: [
          if (!_editing)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => setState(() => _editing = true),
              tooltip: t('editProfile'),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        child: Column(
          children: [
            GlassCard(
              borderColor: AppTheme.accent,
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: AppTheme.accent.withValues(alpha: 0.15),
                    child: Text(
                      (auth.user?.name.isNotEmpty == true
                              ? auth.user!.name[0]
                              : '?')
                          .toUpperCase(),
                      style: GoogleFonts.rajdhani(
                        color: AppTheme.accent,
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    auth.user?.name ?? t('notSet'),
                    style: GoogleFonts.rajdhani(
                      color: AppTheme.textPrimary,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    auth.user?.email ?? '',
                    style: GoogleFonts.inter(
                      color: AppTheme.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                t('language'),
                style: GoogleFonts.rajdhani(
                  color: AppTheme.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1,
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Align(
              alignment: Alignment.centerLeft,
              child: LanguageSwitcher(),
            ),
            const SizedBox(height: 24),
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _SectionTitle(t('parentInfo')),
                  const SizedBox(height: 10),
                  _ProfileField(
                    controller: _parentNameCtrl,
                    label: t('parentName'),
                    icon: Icons.person_outline,
                    enabled: _editing,
                    validator: (v) =>
                        _editing && (v == null || v.trim().isEmpty)
                            ? t('enterName')
                            : null,
                  ),
                  const SizedBox(height: 20),
                  _SectionTitle(t('studentInfo')),
                  const SizedBox(height: 10),
                  _ProfileField(
                    controller: _childNameCtrl,
                    label: t('childName'),
                    icon: Icons.child_care_outlined,
                    enabled: _editing,
                  ),
                  const SizedBox(height: 14),
                  _ProfileField(
                    controller: _schoolCtrl,
                    label: t('school'),
                    icon: Icons.school_outlined,
                    enabled: _editing,
                  ),
                  const SizedBox(height: 14),
                  _ProfileField(
                    controller: _classCtrl,
                    label: t('className'),
                    icon: Icons.class_outlined,
                    enabled: _editing,
                  ),
                  if (_editing) ...[
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _saving
                                ? null
                                : () {
                                    _fillFields();
                                    setState(() => _editing = false);
                                  },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppTheme.textSecondary,
                              side: const BorderSide(color: AppTheme.cardBorder),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(t('cancel')),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _saving ? null : _save,
                            child: _saving
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      color: AppTheme.background,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(t('save')),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _logout,
                icon: const Icon(Icons.logout_rounded, color: AppTheme.warning),
                label: Text(
                  t('logout'),
                  style: GoogleFonts.rajdhani(
                    color: AppTheme.warning,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: AppTheme.warning.withValues(alpha: 0.5)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: GoogleFonts.rajdhani(
        color: AppTheme.accent,
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.5,
      ),
    );
  }
}

class _ProfileField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final bool enabled;
  final String? Function(String?)? validator;

  const _ProfileField({
    required this.controller,
    required this.label,
    required this.icon,
    required this.enabled,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    if (!enabled) {
      return GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, color: AppTheme.accent, size: 22),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: GoogleFonts.inter(
                      color: AppTheme.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  Text(
                    controller.text.isEmpty
                        ? context.watch<LocaleProvider>().t('notSet')
                        : controller.text,
                    style: GoogleFonts.rajdhani(
                      color: AppTheme.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return TextFormField(
      controller: controller,
      enabled: enabled,
      validator: validator,
      style: GoogleFonts.inter(color: AppTheme.textPrimary),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
      ),
    );
  }
}
