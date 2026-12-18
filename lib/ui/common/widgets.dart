import 'package:flutter/material.dart';

import '../../core/animations.dart';
import '../../core/translations.dart';

import '../../core/enums.dart';
import '../../core/theme.dart';

class PageHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final IconData? icon;

  const PageHeader({super.key, required this.title, this.subtitle, this.actions = const [], this.icon});

  @override
  Widget build(BuildContext context) {
    final color = context.primary;
    final foreground = context.onSurfaceColor;
    final badge = Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        gradient: LinearGradient(
          colors: [color.withValues(alpha: 0.16), color.withValues(alpha: 0.08)],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        border: Border.all(color: color.withValues(alpha: 0.14)),
      ),
      child: icon == null
          ? Center(
              child: Container(
                width: 6,
                height: 22,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            )
          : Icon(icon, color: color, size: 22),
    );
    final heading = Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(title, style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: foreground)),
          ?(subtitle == null
              ? null
              : Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: AppText(subtitle!, style: TextStyle(fontSize: 12.5, color: foreground.withValues(alpha: 0.6))),
                )),
        ],
      ),
    );
    return AnimatedEnter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (actions.isEmpty) {
              return Row(children: [badge, const SizedBox(width: 13), heading]);
            }
            if (constraints.maxWidth < 420) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(children: [badge, const SizedBox(width: 13), heading]),
                  const SizedBox(height: 10),
                  Wrap(
                    alignment: WrapAlignment.end,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: actions,
                  ),
                ],
              );
            }
            return Row(children: [badge, const SizedBox(width: 13), heading, ...actions]);
          },
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String title;
  final Widget? trailing;

  const SectionTitle(this.title, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) {
    final color = context.primary;
    return AnimatedEnter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
        child: Row(
          children: [
            Container(
              width: 4,
              height: 17,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: AppText(
                title,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: context.onSurfaceColor),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}

class StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final String? hint;
  final VoidCallback? onTap;

  const StatCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    this.hint,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final foreground = context.onSurfaceColor;
    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Stack(children: [
          Positioned(
            top: -38,
            left: -32,
            child: Container(
              width: 104,
              height: 104,
              decoration: BoxDecoration(color: color.withValues(alpha: 0.08), shape: BoxShape.circle),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(13),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [color.withValues(alpha: 0.20), color.withValues(alpha: 0.09)],
                        begin: Alignment.topRight,
                        end: Alignment.bottomLeft,
                      ),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: color.withValues(alpha: 0.14)),
                    ),
                    child: Icon(icon, color: color, size: 19),
                  ),
                  const SizedBox(height: 9),
                  AppText(
                    value,
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: foreground, height: 1.15),
                  ),
                  const SizedBox(height: 3),
                  AppText(
                    label,
                    style: TextStyle(fontSize: 11.5, color: foreground.withValues(alpha: 0.62), fontWeight: FontWeight.w600),
                    maxLines: 2,
                  ),
                  if (hint != null) ...[
                    const SizedBox(height: 5),
                    AppText(hint!, style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.w700)),
                  ],
                ],
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

class StatusChip extends StatelessWidget {
  final String label;
  final Color color;

  const StatusChip(this.label, this.color, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.18)),
      ),
      child: AppText(label, style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: color)),
    );
  }
}

Color statusColor(PaymentStatus s) => switch (s) {
      PaymentStatus.paid => AppColors.success,
      PaymentStatus.pending => AppColors.warning,
      PaymentStatus.overdue => AppColors.danger,
    };

Color examStatusColor(ExamStatus s) => switch (s) {
      ExamStatus.draft => AppColors.muted,
      ExamStatus.published => AppColors.blue,
      ExamStatus.closed => AppColors.success,
    };

Color ticketStatusColor(TicketStatus s) => switch (s) {
      TicketStatus.open => AppColors.danger,
      TicketStatus.inProgress => AppColors.warning,
      TicketStatus.resolved => AppColors.success,
    };

class InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const InfoRow({super.key, required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final color = context.primary;
    final foreground = context.onSurfaceColor;
    final icon = Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(color: color.withValues(alpha: 0.09), borderRadius: BorderRadius.circular(11)),
      child: Icon(this.icon, size: 17, color: color),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 280;
        final labelText = AppText(
          label,
          style: TextStyle(fontSize: 12, color: foreground.withValues(alpha: 0.6)),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        );
        final valueText = AppText(
          value,
          textAlign: compact ? TextAlign.start : TextAlign.end,
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: foreground),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        );
        if (compact) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 7),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                icon,
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      labelText,
                      const SizedBox(height: 2),
                      valueText,
                    ],
                  ),
                ),
              ],
            ),
          );
        }
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 9),
          child: Row(
            children: [
              icon,
              const SizedBox(width: 11),
              Flexible(
                flex: 2,
                child: labelText,
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 3,
                child: valueText,
              ),
            ],
          ),
        );
      },
    );
  }
}

class EmptyView extends StatelessWidget {
  final String title;
  final String? message;
  final IconData icon;
  final Widget? action;

  const EmptyView({super.key, required this.title, this.message, this.icon = Icons.inbox_outlined, this.action});

  @override
  Widget build(BuildContext context) {
    final color = context.primary;
    final foreground = context.onSurfaceColor;
    return Center(
      child: AnimatedEnter(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [color.withValues(alpha: 0.16), color.withValues(alpha: 0.05)],
                  ),
                  border: Border.all(color: color.withValues(alpha: 0.12)),
                ),
                child: Icon(icon, size: 42, color: color.withValues(alpha: 0.8)),
              ),
              const SizedBox(height: 16),
              AppText(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: foreground), textAlign: TextAlign.center),
              ?(message == null
                  ? null
                  : Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: AppText(message!, textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: foreground.withValues(alpha: 0.6))),
                    )),
              ?(action == null ? null : Padding(padding: const EdgeInsets.only(top: 18), child: action)),
            ],
          ),
        ),
      ),
    );
  }
}

class AppTextField extends StatelessWidget {
  final String label;
  final TextEditingController? controller;
  final String? hint;
  final bool obscure;
  final int maxLines;
  final TextInputType keyboard;
  final String? Function(String?)? validator;
  final Widget? suffix;
  final Widget? prefixIcon;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final bool autofocus;

  const AppTextField({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.obscure = false,
    this.maxLines = 1,
    this.keyboard = TextInputType.text,
    this.validator,
    this.suffix,
    this.prefixIcon,
    this.textInputAction,
    this.onSubmitted,
    this.autofocus = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        obscureText: obscure,
        maxLines: maxLines,
        keyboardType: keyboard,
        textInputAction: textInputAction,
        onFieldSubmitted: onSubmitted,
        autofocus: autofocus,
        validator: validator,
        decoration: InputDecoration(
          labelText: tx(label),
          hintText: hint == null ? null : tx(hint!),
          prefixIcon: prefixIcon,
          suffixIcon: suffix,
        ),
      ),
    );
  }
}

Future<bool> confirmAction(
  BuildContext context, {
  required String title,
  required String message,
  String? confirmLabel,
  String? cancelLabel,
  bool danger = false,
}) async {
  final color = danger ? AppColors.danger : context.primary;
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Row(children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
          child: Icon(danger ? Icons.warning_amber_rounded : Icons.help_outline_rounded, color: color, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(child: AppText(title, style: const TextStyle(fontWeight: FontWeight.w800))),
      ]),
      content: AppText(message, style: const TextStyle(fontSize: 13.5)),
      actionsPadding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: AppText(cancelLabel ?? 'إلغاء')),
        FilledButton(
          style: danger ? FilledButton.styleFrom(backgroundColor: AppColors.danger) : null,
          onPressed: () => Navigator.pop(context, true),
          child: AppText(confirmLabel ?? 'تأكيد'),
        ),
      ],
    ),
  );
  return result ?? false;
}

void showMessage(BuildContext context, String text, {bool error = false}) {
  final color = error ? AppColors.danger : AppColors.navy;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      backgroundColor: color,
      duration: const Duration(seconds: 2),
      content: Row(children: [
        Icon(error ? Icons.error_outline_rounded : Icons.check_circle_outline_rounded, color: Colors.white, size: 18),
        const SizedBox(width: 9),
        Expanded(child: AppText(text, style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w600))),
      ]),
    ));
}
