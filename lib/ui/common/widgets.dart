import 'package:flutter/material.dart';

import '../../core/animations.dart';
import '../../core/translations.dart';

import '../../core/enums.dart';
import '../../core/theme.dart';

class PageHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final List<Widget> actions;

  const PageHeader({super.key, required this.title, this.subtitle, this.actions = const []});

  @override
  Widget build(BuildContext context) {
    final color = context.primary;
    final foreground = context.onSurfaceColor;
    return AnimatedEnter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
        child: Row(
          children: [
            Container(
              width: 5,
              height: 44,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                gradient: LinearGradient(colors: [color, color.withValues(alpha: 0.25)], begin: Alignment.topCenter, end: Alignment.bottomCenter),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(title, style: TextStyle(fontSize: 21, fontWeight: FontWeight.w700, color: foreground)),
                  ?(subtitle == null
                      ? null
                      : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          const SizedBox(height: 3),
                          AppText(subtitle!, style: TextStyle(fontSize: 12.5, color: foreground.withValues(alpha: 0.6))),
                        ])),
                ],
              ),
            ),
            ...actions,
          ],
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
              height: 18,
              decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4)),
            ),
            const SizedBox(width: 10),
            AppText(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: context.onSurfaceColor)),
            const Spacer(),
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
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Stack(children: [
          Positioned(
            top: -34,
            left: -30,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(color: color.withValues(alpha: 0.07), shape: BoxShape.circle),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [color.withValues(alpha: 0.18), color.withValues(alpha: 0.08)]),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(icon, color: color, size: 18),
                  ),
                  const SizedBox(height: 6),
                  AppText(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: foreground)),
                  const SizedBox(height: 2),
                  AppText(label, style: TextStyle(fontSize: 11, color: foreground.withValues(alpha: 0.58)), maxLines: 2),
                  if (hint != null) ...[
                    const SizedBox(height: 4),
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
      decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20)),
      child: AppText(label, style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: color)),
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
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 12),
          AppText(label, style: TextStyle(fontSize: 12, color: foreground.withValues(alpha: 0.62))),
          const Spacer(),
          Flexible(child: AppText(value, textAlign: TextAlign.end, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: foreground))),
        ],
      ),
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
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: color.withValues(alpha: 0.09), shape: BoxShape.circle),
                child: Icon(icon, size: 42, color: color.withValues(alpha: 0.65)),
              ),
              const SizedBox(height: 16),
              AppText(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: foreground)),
              ?(message == null
                  ? null
                  : Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: AppText(message!, textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: foreground.withValues(alpha: 0.6))),
                    )),
              ?(action == null
                  ? null
                  : Padding(padding: const EdgeInsets.only(top: 18), child: action)),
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
        validator: validator,
        decoration: InputDecoration(labelText: label, hintText: hint, suffixIcon: suffix),
      ),
    );
  }
}

Future<bool> confirmAction(BuildContext context, {required String title, required String message}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      title: AppText(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      content: AppText(message, style: const TextStyle(fontSize: 13.5)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const AppText('إلغاء')),
        FilledButton(onPressed: () => Navigator.pop(context, true), child: const AppText('تأكيد')),
      ],
    ),
  );
  return result ?? false;
}

void showMessage(BuildContext context, String text, {bool error = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: AppText(text),
      backgroundColor: error ? AppColors.danger : AppColors.navy,
    ));
}
