import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../data/models/homework_model.dart';
import '../../../theme/app_theme.dart';
import '../../providers/homework_provider.dart';
import '../../providers/locale_provider.dart';
import '../../widgets/app_widgets.dart';

class HomeworkScreen extends StatefulWidget {
  const HomeworkScreen({super.key});

  @override
  State<HomeworkScreen> createState() => _HomeworkScreenState();
}

class _HomeworkScreenState extends State<HomeworkScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HomeworkProvider>().loadHomework();
    });
  }

  Future<void> _showHomeworkDialog({HomeworkModel? existing}) async {
    final t = context.read<LocaleProvider>().t;
    final isEdit = existing != null;
    final subjectCtrl = TextEditingController(text: existing?.subject ?? '');
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    DateTime deadline = existing?.deadline ?? DateTime.now().add(const Duration(days: 1));

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(
                isEdit ? t('editHomework') : t('addHomework'),
                style: GoogleFonts.rajdhani(fontWeight: FontWeight.w700),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: subjectCtrl,
                      decoration: InputDecoration(
                        labelText: t('subject'),
                        prefixIcon: const Icon(Icons.book_outlined),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: descCtrl,
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: t('description'),
                        prefixIcon: const Icon(Icons.description_outlined),
                      ),
                    ),
                    const SizedBox(height: 14),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.event_outlined),
                      title: Text(
                        DateFormat('dd.MM.yyyy').format(deadline),
                        style: GoogleFonts.inter(color: AppTheme.textPrimary),
                      ),
                      trailing: const Icon(Icons.edit_outlined, size: 18),
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: deadline,
                          firstDate: DateTime.now().subtract(const Duration(days: 30)),
                          lastDate: DateTime.now().add(const Duration(days: 365)),
                          builder: (context, child) {
                            return Theme(
                              data: Theme.of(context).copyWith(
                                colorScheme: Theme.of(context).colorScheme.copyWith(
                                      primary: AppTheme.accent,
                                      onPrimary: AppTheme.background,
                                    ),
                              ),
                              child: child!,
                            );
                          },
                        );
                        if (picked != null) {
                          setDialogState(() => deadline = picked);
                        }
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(t('cancel')),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (subjectCtrl.text.trim().isEmpty ||
                        descCtrl.text.trim().isEmpty) {
                      return;
                    }
                    final provider = context.read<HomeworkProvider>();
                    if (isEdit) {
                      await provider.updateHomework(
                        existing.copyWith(
                          subject: subjectCtrl.text.trim(),
                          description: descCtrl.text.trim(),
                          deadline: deadline,
                        ),
                      );
                    } else {
                      await provider.addHomework(
                        HomeworkModel(
                          subject: subjectCtrl.text.trim(),
                          description: descCtrl.text.trim(),
                          deadline: deadline,
                        ),
                      );
                    }
                    if (context.mounted) Navigator.pop(context);
                  },
                  child: Text(t('save')),
                ),
              ],
            );
          },
        );
      },
    );
    subjectCtrl.dispose();
    descCtrl.dispose();
  }

  Future<void> _confirmDelete(HomeworkModel item) async {
    final t = context.read<LocaleProvider>().t;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t('delete'), style: GoogleFonts.rajdhani(fontWeight: FontWeight.w700)),
        content: Text(t('deleteConfirm')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(t('cancel')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.warning),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(t('delete')),
          ),
        ],
      ),
    );
    if (confirmed == true && item.id != null) {
      await context.read<HomeworkProvider>().deleteHomework(item.id!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.watch<LocaleProvider>().t;
    final provider = context.watch<HomeworkProvider>();

    return Scaffold(
      appBar: AppBar(title: Text(t('homework'))),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showHomeworkDialog(),
        icon: const Icon(Icons.add_rounded),
        label: Text(t('addHomework')),
      ),
      body: provider.loading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.accent))
          : provider.homework.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.assignment_outlined,
                        size: 64,
                        color: AppTheme.textSecondary.withValues(alpha: 0.4),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        t('noHomework'),
                        style: GoogleFonts.inter(
                          color: AppTheme.textSecondary,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  color: AppTheme.accent,
                  backgroundColor: AppTheme.card,
                  onRefresh: () => provider.loadHomework(),
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
                    itemCount: provider.homework.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final item = provider.homework[index];
                      final isOverdue = !item.completed &&
                          item.deadline.isBefore(
                            DateTime.now().subtract(const Duration(days: 1)),
                          );
                      return GlassCard(
                        borderColor: item.completed
                            ? AppTheme.success
                            : isOverdue
                                ? AppTheme.warning
                                : AppTheme.accent,
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Checkbox(
                                  value: item.completed,
                                  onChanged: (v) {
                                    if (v != null && item.id != null) {
                                      provider.toggleCompleted(item.id!, v);
                                    }
                                  },
                                ),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.subject,
                                        style: GoogleFonts.rajdhani(
                                          color: AppTheme.textPrimary,
                                          fontSize: 17,
                                          fontWeight: FontWeight.w700,
                                          decoration: item.completed
                                              ? TextDecoration.lineThrough
                                              : null,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        item.description,
                                        style: GoogleFonts.inter(
                                          color: AppTheme.textSecondary,
                                          fontSize: 13,
                                          decoration: item.completed
                                              ? TextDecoration.lineThrough
                                              : null,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                PopupMenuButton<String>(
                                  icon: const Icon(Icons.more_vert_rounded,
                                      color: AppTheme.textSecondary),
                                  color: AppTheme.card,
                                  onSelected: (value) {
                                    if (value == 'edit') {
                                      _showHomeworkDialog(existing: item);
                                    } else if (value == 'delete') {
                                      _confirmDelete(item);
                                    }
                                  },
                                  itemBuilder: (_) => [
                                    PopupMenuItem(
                                      value: 'edit',
                                      child: Text(t('edit')),
                                    ),
                                    PopupMenuItem(
                                      value: 'delete',
                                      child: Text(
                                        t('delete'),
                                        style: const TextStyle(color: AppTheme.warning),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Icon(
                                  Icons.schedule_rounded,
                                  size: 16,
                                  color: isOverdue && !item.completed
                                      ? AppTheme.warning
                                      : AppTheme.textSecondary,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  '${t('deadline')}: ${DateFormat('dd.MM.yyyy').format(item.deadline)}',
                                  style: GoogleFonts.inter(
                                    color: isOverdue && !item.completed
                                        ? AppTheme.warning
                                        : AppTheme.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                                if (item.completed) ...[
                                  const Spacer(),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppTheme.success.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      t('completed'),
                                      style: GoogleFonts.rajdhani(
                                        color: AppTheme.success,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
