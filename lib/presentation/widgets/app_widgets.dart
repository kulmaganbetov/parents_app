import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/l10n/app_strings.dart';
import '../../theme/app_theme.dart';
import '../providers/locale_provider.dart';

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color? borderColor;
  final double borderRadius;
  final VoidCallback? onTap;
  final double? width;
  final double? height;

  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.borderColor,
    this.borderRadius = 16.0,
    this.onTap,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final color = borderColor ?? AppTheme.accent;
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: Container(
            width: width,
            height: height,
            padding: padding ?? const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.card.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(borderRadius),
              border: Border.all(
                color: color.withValues(alpha: 0.25),
                width: 1.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.06),
                  blurRadius: 24,
                  spreadRadius: -4,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

class GlowText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final Color? glowColor;
  final double glowRadius;

  const GlowText(
    this.text, {
    super.key,
    this.style,
    this.glowColor,
    this.glowRadius = 12.0,
  });

  @override
  Widget build(BuildContext context) {
    final color = glowColor ?? AppTheme.accent;
    return Text(
      text,
      style: (style ?? Theme.of(context).textTheme.bodyLarge!).copyWith(
        shadows: [
          Shadow(color: color.withValues(alpha: 0.8), blurRadius: glowRadius),
          Shadow(color: color.withValues(alpha: 0.4), blurRadius: glowRadius * 2),
        ],
      ),
    );
  }
}

class StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? accentColor;

  const StatCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final color = accentColor ?? AppTheme.accent;
    return GlassCard(
      padding: const EdgeInsets.all(16),
      borderColor: color,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 14),
          Text(
            label,
            style: GoogleFonts.inter(
              color: AppTheme.textSecondary,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: GoogleFonts.rajdhani(
              color: AppTheme.textPrimary,
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class GradeBadge extends StatelessWidget {
  final int grade;

  const GradeBadge({super.key, required this.grade});

  Color get _color {
    if (grade >= 5) return AppTheme.success;
    if (grade >= 4) return AppTheme.accent;
    if (grade >= 3) return const Color(0xFFffd166);
    return AppTheme.warning;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _color.withValues(alpha: 0.4)),
      ),
      child: Text(
        '$grade',
        style: GoogleFonts.rajdhani(
          color: _color,
          fontSize: 20,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class LanguageSwitcher extends StatelessWidget {
  const LanguageSwitcher({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<LocaleProvider>(
      builder: (context, locale, _) {
        return SegmentedButton<AppLanguage>(
          segments: [
            ButtonSegment(
              value: AppLanguage.kk,
              label: Text(
                'KK',
                style: GoogleFonts.rajdhani(fontWeight: FontWeight.w700),
              ),
            ),
            ButtonSegment(
              value: AppLanguage.ru,
              label: Text(
                'RU',
                style: GoogleFonts.rajdhani(fontWeight: FontWeight.w700),
              ),
            ),
          ],
          selected: {locale.language},
          onSelectionChanged: (selected) {
            locale.setLanguage(selected.first);
          },
          style: ButtonStyle(
            visualDensity: VisualDensity.compact,
            backgroundColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return AppTheme.accent.withValues(alpha: 0.2);
              }
              return AppTheme.card;
            }),
            foregroundColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return AppTheme.accent;
              }
              return AppTheme.textSecondary;
            }),
          ),
        );
      },
    );
  }
}
