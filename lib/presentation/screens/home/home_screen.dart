import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../theme/app_theme.dart';
import '../../providers/grade_provider.dart';
import '../../providers/homework_provider.dart';
import '../../providers/locale_provider.dart';
import '../../providers/student_provider.dart';
import '../../widgets/app_widgets.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
  }

  Future<void> _loadData() async {
    await Future.wait([
      context.read<StudentProvider>().loadStudent(),
      context.read<GradeProvider>().loadGrades(),
      context.read<HomeworkProvider>().loadHomework(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.watch<LocaleProvider>().t;
    final student = context.watch<StudentProvider>().student;
    final grades = context.watch<GradeProvider>();
    final homework = context.watch<HomeworkProvider>();

    final childName = student?.childName.isNotEmpty == true
        ? student!.childName
        : t('notSet');
    final school = student?.school.isNotEmpty == true
        ? student!.school
        : t('notSet');
    final className = student?.className.isNotEmpty == true
        ? student!.className
        : t('notSet');
    final avgText = grades.average != null
        ? grades.average!.toStringAsFixed(1)
        : '—';

    return RefreshIndicator(
      color: AppTheme.accent,
      backgroundColor: AppTheme.card,
      onRefresh: _loadData,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverAppBar(
            floating: true,
            title: Text(t('overview')),
            actions: const [
              Padding(
                padding: EdgeInsets.only(right: 16),
                child: LanguageSwitcher(),
              ),
            ],
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                GlassCard(
                  borderColor: AppTheme.accent,
                  child: Row(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: AppTheme.accent.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.person_rounded,
                          color: AppTheme.accent,
                          size: 30,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              childName,
                              style: GoogleFonts.rajdhani(
                                color: AppTheme.textPrimary,
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '$school · $className',
                              style: GoogleFonts.inter(
                                color: AppTheme.textSecondary,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        icon: Icons.grade_rounded,
                        label: t('averageGrade'),
                        value: avgText,
                        accentColor: AppTheme.success,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatCard(
                        icon: Icons.assignment_outlined,
                        label: t('homeworkCount'),
                        value: '${homework.pendingCount}',
                        accentColor: AppTheme.warning,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                GlassCard(
                  borderColor: AppTheme.success,
                  child: Row(
                    children: [
                      const Icon(Icons.star_rounded,
                          color: AppTheme.success, size: 28),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              t('latestGrade'),
                              style: GoogleFonts.inter(
                                color: AppTheme.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              grades.grades.isNotEmpty
                                  ? '${grades.grades.first.subject} — ${grades.grades.first.grade} (${DateFormat('dd.MM.yyyy').format(grades.grades.first.date)})'
                                  : t('noData'),
                              style: GoogleFonts.rajdhani(
                                color: AppTheme.textPrimary,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (grades.grades.isNotEmpty)
                        GradeBadge(grade: grades.grades.first.grade),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _InfoTile(
                  icon: Icons.school_outlined,
                  label: t('school'),
                  value: school,
                ),
                const SizedBox(height: 10),
                _InfoTile(
                  icon: Icons.class_outlined,
                  label: t('className'),
                  value: className,
                ),
                const SizedBox(height: 10),
                _InfoTile(
                  icon: Icons.pending_actions_outlined,
                  label: t('pendingTasks'),
                  value: '${homework.pendingCount} ${t('tasksRemaining')}',
                  accent: AppTheme.warning,
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? accent;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
    this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final color = accent ?? AppTheme.accent;
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      borderColor: color,
      child: Row(
        children: [
          Icon(icon, color: color, size: 22),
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
                  value,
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
}
