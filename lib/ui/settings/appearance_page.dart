import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/animations.dart';
import '../../core/appearance_controller.dart';
import '../../core/config.dart';
import '../../core/locale_controller.dart';
import '../../core/notification_settings.dart';
import '../../core/sound_controller.dart';
import '../../core/theme.dart';
import '../../core/translations.dart';
import '../common/widgets.dart';

class AppearancePage extends ConsumerWidget {
  const AppearancePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final background = ref.watch(backgroundProvider);
    final dark = ref.watch(darkModeProvider);
    final scale = ref.watch(fontScaleProvider);
    final accent = ref.watch(accentColorProvider);
    final showMessage = ScaffoldMessenger.maybeOf(context);
    final locale = ref.watch(localeProvider);

    return ListView(
      padding: const EdgeInsets.only(bottom: 120),
      children: [
        PageHeader(
          title: tx('مظهر التطبيق'),
          subtitle: tx('اختر الخلفية واللون وحجم الخط المناسب لك'),
          actions: [
            Tooltip(
              message: tx('استعادة الإعدادات'),
              child: IconButton(
                icon: const Icon(Icons.restart_alt_rounded),
                onPressed: () {
                  resetAppearance(ref);
                  showMessage?.showSnackBar(SnackBar(content: AppText(tx('تمت استعادة الإعدادات'))));
                },
              ),
            ),
          ],
        ),
        AnimatedEnter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: Container(
              constraints: const BoxConstraints(minHeight: 156),
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: LinearGradient(
                  colors: [AppColors.navy, accent],
                  begin: AlignmentDirectional.topStart,
                  end: AlignmentDirectional.bottomEnd,
                ),
                boxShadow: [BoxShadow(color: accent.withValues(alpha: 0.22), blurRadius: 22, offset: const Offset(0, 10))],
              ),
              child: Stack(children: [
                Positioned(
                  top: -60,
                  left: -40,
                  child: _Glow(size: 180, color: Colors.white.withValues(alpha: 0.11)),
                ),
                Positioned(
                  bottom: -70,
                  right: -30,
                  child: _Glow(size: 200, color: Colors.white.withValues(alpha: 0.08)),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(12)),
                          child: const Icon(Icons.visibility_rounded, color: Colors.white, size: 19),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: AppText(tx('معاينة مباشرة'), style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600), maxLines: 1, overflow: TextOverflow.ellipsis),
                        ),
                      ]),
                      const SizedBox(height: 10),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: AppText(
                          AppConfig.appName,
                          style: TextStyle(fontSize: 25 * scale, fontWeight: FontWeight.w700, color: Colors.white),
                        ),
                      ),
                      AppText(
                        tx(AppConfig.tagline),
                        style: const TextStyle(fontSize: 12.5, color: Color(0xFFF2E2B8)),
                      ),
                    ],
                  ),
                ),
              ]),
            ),
          ),
        ),
        SectionTitle(tx('اللغة')),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: accent.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
                    child: Icon(Icons.language_rounded, color: accent, size: 19),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: AppText(tx('اختر لغة واجهة التطبيق'), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                  ),
                ]),
                const SizedBox(height: 12),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final option in const [(code: 'ar', label: 'العربية'), (code: 'en', label: 'English')])
                    Builder(builder: (context) {
                      final selected = locale.languageCode == option.code;
                      return ChoiceChip(
                        avatar: Icon(
                          selected ? Icons.check_circle_rounded : Icons.circle_outlined,
                          size: 16,
                          color: selected ? accent : AppColors.muted,
                        ),
                        label: AppText(option.label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: selected ? accent : context.onSurfaceColor)),
                        selected: selected,
                        showCheckmark: false,
                        selectedColor: accent.withValues(alpha: 0.14),
                        side: BorderSide(color: selected ? accent : context.borderColor),
                        onSelected: (_) => ref.read(localeProvider.notifier).setLocale(Locale(option.code)),
                      );
                    }),
                ]),
                const SizedBox(height: 8),
                AppText(
                  tx('يتغير اتجاه الواجهة تلقائياً مع اللغة، وتُحفظ اللغة على هذا الجهاز.'),
                  style: const TextStyle(fontSize: 10.5, color: AppColors.muted, height: 1.45),
                ),
              ]),
            ),
          ),
        ),
        SectionTitle(tx('الخلفية')),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final crossAxisCount = constraints.maxWidth >= 760 ? 3 : 2;
              return GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: crossAxisCount,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: constraints.maxWidth < 600 ? 1.15 : 1.55,
                children: AppBackground.values.asMap().entries.map((entry) {
                  final item = entry.value;
                  final selected = item == background;
                  final previewForeground = item.isDark ? Colors.white : const Color(0xFF16263D);
                  return AnimatedEnter(
                    index: entry.key,
                    child: InkWell(
                      onTap: () => setBackground(ref, item),
                      borderRadius: BorderRadius.circular(20),
                      child: AnimatedContainer(
                        duration: AppMotion.fast,
                        curve: AppMotion.curve,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          gradient: LinearGradient(colors: item.gradient, begin: Alignment.topRight, end: Alignment.bottomLeft),
                          border: Border.all(color: selected ? accent : AppColors.border, width: selected ? 2.2 : 1),
                          boxShadow: selected
                              ? [BoxShadow(color: accent.withValues(alpha: 0.18), blurRadius: 14, offset: const Offset(0, 6))]
                              : [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 3))],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(children: [
                              Expanded(
                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Container(width: 34, height: 6, decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(6))),
                                  const SizedBox(height: 5),
                                  Container(width: 60, height: 4, decoration: BoxDecoration(color: previewForeground.withValues(alpha: 0.22), borderRadius: BorderRadius.circular(6))),
                                  const SizedBox(height: 4),
                                  Container(width: 46, height: 4, decoration: BoxDecoration(color: previewForeground.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(6))),
                                ]),
                              ),
                              AnimatedScale(
                                scale: selected ? 1 : 0,
                                duration: AppMotion.fast,
                                curve: Curves.easeOutBack,
                                child: CircleAvatar(radius: 11, backgroundColor: accent, child: const Icon(Icons.check, color: Colors.white, size: 13)),
                              ),
                            ]),
                            const Spacer(),
                            AppText(
                              tx(item.label),
                              style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: previewForeground),
                            ),
                            AppText(
                              tx(item.hint),
                              style: TextStyle(fontSize: 10.5, color: previewForeground.withValues(alpha: 0.6)),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ),
        SectionTitle(tx('اللون الأساسي')),
        AnimatedEnter(
          index: 2,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Wrap(
                  spacing: 14,
                  runSpacing: 14,
                  children: accentOptions.map((option) {
                    final selected = option.color == accent;
                    final color = option.color;
                    return InkWell(
                      onTap: () => setAccentColor(ref, color),
                      borderRadius: BorderRadius.circular(16),
                      child: AnimatedContainer(
                        duration: AppMotion.fast,
                        curve: AppMotion.curve,
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                          color: selected ? color.withValues(alpha: 0.08) : Colors.transparent,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: selected ? color : AppColors.border),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AnimatedContainer(
                              duration: AppMotion.fast,
                              width: selected ? 26 : 22,
                              height: selected ? 26 : 22,
                              decoration: BoxDecoration(
                                color: color,
                                shape: BoxShape.circle,
                                boxShadow: [BoxShadow(color: color.withValues(alpha: 0.35), blurRadius: selected ? 12 : 4)],
                              ),
                              child: AnimatedScale(
                                scale: selected ? 1 : 0,
                                duration: AppMotion.fast,
                                child: const Icon(Icons.check, color: Colors.white, size: 15),
                              ),
                            ),
                            const SizedBox(width: 8),
                            AppText(tx(option.label), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: selected ? color : AppColors.muted)),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ),
        ),
        AnimatedEnter(
          index: 3,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: Card(
              child: AnimatedContainer(
                duration: AppMotion.normal,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  gradient: dark ? LinearGradient(colors: [accent.withValues(alpha: 0.16), Colors.transparent]) : null,
                ),
                child: SwitchListTile(
                  key: const Key('dark-mode-switch'),
                  value: dark,
                  onChanged: (value) => setDarkMode(ref, value),
                  secondary: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: accent.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
                    child: Icon(Icons.dark_mode_outlined, color: accent),
                  ),
                  title: AppText(tx('الوضع الداكن'), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                  subtitle: AppText(dark ? tx('مفعل') : tx('غير مفعل'), style: const TextStyle(fontSize: 11.5, color: AppColors.muted)),
                ),
              ),
            ),
          ),
        ),
        AnimatedEnter(
          index: 4,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  AppText(tx('حجم الخط'), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  Row(children: [
                    Icon(Icons.text_fields, size: 19, color: accent),
                    Expanded(
                      child: Slider(
                        value: scale,
                        min: 0.9,
                        max: 1.25,
                        divisions: 7,
                        label: '${(scale * 100).toStringAsFixed(0)}%',
                        onChanged: (value) => setFontScale(ref, value),
                      ),
                    ),
                    AppText('${(scale * 100).toStringAsFixed(0)}%', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: accent)),
                  ]),
                  const Divider(height: 20),
                  AppText('المعهد الكندي — مصر', style: TextStyle(fontSize: 14 * scale, fontWeight: FontWeight.w700)),
                ]),
              ),
            ),
          ),
        ),
        SectionTitle(tx('الإشعارات')),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
          child: Card(
            child: SwitchListTile(
              key: const Key('system-notifications-switch'),
              value: ref.watch(systemNotificationsProvider),
              onChanged: (value) => setSystemNotifications(ref, value),
              secondary: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: accent.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
                child: Icon(Icons.notifications_active_outlined, color: accent),
              ),
              title: const AppText('إشعارات النظام', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
              subtitle: const AppText('إظهار الإشعارات وتنبيهات الأحداث على شريط النظام', style: TextStyle(fontSize: 11, color: AppColors.muted)),
            ),
          ),
        ),
        SectionTitle(tx('الأصوات والنغمات')),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: context.surfaceColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              AppText(tx('نغمة الإشعارات'), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: ref.watch(notificationSoundProvider),
                items: [for (final entry in soundOptions.entries) DropdownMenuItem(value: entry.key, child: AppText(tx(entry.value)))],
                onChanged: (value) => setNotificationSound(ref, value ?? 'tone_chime'),
              ),
              const SizedBox(height: 14),
              AppText(tx('نغمة مكالمات الميتنج'), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: ref.watch(meetingSoundProvider),
                items: [for (final entry in soundOptions.entries) DropdownMenuItem(value: entry.key, child: AppText(tx(entry.value)))],
                onChanged: (value) => setMeetingSound(ref, value ?? 'tone_bell'),
              ),
            ]),
          ),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(22, 16, 22, 0),
          child: AppText('يتم حفظ اختياراتك تلقائياً على هذا الجهاز.', style: TextStyle(fontSize: 11, color: AppColors.muted)),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
          child: Card(
            child: ListTile(
              leading: Icon(Icons.code_rounded, color: accent),
              title: const AppText('عن المطور', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800)),
              subtitle: const AppText('معلومات التواصل مع مطور التطبيق', style: TextStyle(fontSize: 10.5, color: AppColors.muted)),
              trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
              onTap: () => context.go('/developer'),
            ),
          ),
        ),
      ],
    );
  }
}

class _Glow extends StatelessWidget {
  final double size;
  final Color color;

  const _Glow({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle, boxShadow: [BoxShadow(blurRadius: 60, color: color)]),
    );
  }
}
