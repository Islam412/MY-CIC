import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/animations.dart';
import '../../core/config.dart';
import '../../core/theme.dart';
import '../../core/translations.dart';
import '../common/widgets.dart';

/// Developer contact and about page. Reachable for every signed-in user from
/// the account menu, profile, appearance settings and the app bar.
class DeveloperPage extends ConsumerWidget {
  const DeveloperPage({super.key});

  static const String nameAr = 'مهندس اسلام حمدى';
  static const String nameEn = 'Eng. Islam Hamdy';
  static const String phone = '01127782279';
  static const String phoneIntl = '201127782279';
  static const String email = 'islam.124.hamdy@gmail.com';
  static const String portfolio = 'https://islam-portfolio-phi.vercel.app/';
  static const String github = 'https://github.com/Islam412';
  static const String linkedin = 'https://www.linkedin.com/in/islam-hamdy-62a94826b/';
  static const String facebook =
      'https://www.facebook.com/people/Islam-Hamdy/pfbid02FXF5z1XE1H55YmmTCX9WxEZLkw34uY44hGGp6n4fFQngG3QEWLjadRYtEBKde6SBl/?rdid=9h3iznnjA6GMPXz6&share_url=https%3A%2F%2Fwww.facebook.com%2Fshare%2F1CuCrx4qPs%2F';
  static const String instagram = 'https://www.instagram.com/islam_hamdy412';
  static const String whatsapp = 'https://wa.me/201127782279';

  Future<void> _open(BuildContext context, String url, String label) async {
    final uri = Uri.parse(url);
    var opened = false;
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      opened = false;
    }
    if (!opened && context.mounted) {
      showMessage(context, '${tx('تعذر فتح الرابط')}: $label', error: true);
    }
  }

  Future<void> _copy(BuildContext context, String value, String label) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (context.mounted) showMessage(context, '${tx('تم نسخ')} $label');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final compact = MediaQuery.sizeOf(context).width < 420;
    final primary = context.primary;

    return ListView(
      padding: const EdgeInsets.only(bottom: 120),
      children: [
        PageHeader(
          title: tx('عن المطور'),
          subtitle: tx('تواصل مع مطور التطبيق وروابط الأعمال'),
          icon: Icons.code_rounded,
        ),
        AnimatedEnter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(26),
                gradient: LinearGradient(
                  colors: [AppColors.navy, primary, AppColors.teal.withValues(alpha: 0.92)],
                  begin: AlignmentDirectional.topStart,
                  end: AlignmentDirectional.bottomEnd,
                ),
                boxShadow: [
                  BoxShadow(color: primary.withValues(alpha: 0.28), blurRadius: 26, offset: const Offset(0, 12)),
                ],
              ),
              child: Stack(
                children: [
                  Positioned(
                    top: -70,
                    left: -50,
                    child: _Glow(size: 200, color: Colors.white.withValues(alpha: 0.08)),
                  ),
                  Positioned(
                    bottom: -90,
                    right: -40,
                    child: _Glow(size: 230, color: Colors.white.withValues(alpha: 0.06)),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        _Avatar(compact: compact),
                        const SizedBox(height: 16),
                        const AppText(
                          nameAr,
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900, color: Colors.white, height: 1.25),
                        ),
                        const SizedBox(height: 4),
                        const AppText(
                          'Full Stack Developer · Flutter Developer',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFFE8C15A), letterSpacing: 0.4),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.verified_rounded, size: 15, color: Color(0xFFE8C15A)),
                              const SizedBox(width: 6),
                              Flexible(
                                child: AppText(
                                  'مطور تطبيق My CIC',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        AppText(
                          'مطور برمجيات مصري شغوف ببناء تجارب رقمية عصرية وسريعة وسهلة الاستخدام. صاحب فكرة وتطوير تطبيق My CIC للمعهد الكندي — مصر.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12, height: 1.65, color: Colors.white.withValues(alpha: 0.86)),
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _heroAction(
                              context,
                              icon: Icons.language_rounded,
                              label: tx('الموقع الشخصي'),
                              url: portfolio,
                            ),
                            _heroAction(
                              context,
                              icon: Icons.code_rounded,
                              label: 'GitHub',
                              url: github,
                            ),
                            _heroAction(
                              context,
                              icon: Icons.chat_rounded,
                              label: 'WhatsApp',
                              url: whatsapp,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SectionTitle('وسائل التواصل'),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final twoColumns = constraints.maxWidth >= 680;
              final tiles = <Widget>[
                _ContactTile(
                  icon: Icons.phone_iphone_rounded,
                  color: AppColors.teal,
                  title: tx('واتساب والهاتف'),
                  value: phone,
                  onTap: () => _open(context, 'https://wa.me/$phoneIntl', 'WhatsApp'),
                  onCopy: () => _copy(context, phone, tx('الهاتف')),
                  copyTooltip: tx('نسخ الهاتف'),
                ),
                _ContactTile(
                  icon: Icons.alternate_email_rounded,
                  color: AppColors.blue,
                  title: tx('البريد الإلكتروني'),
                  value: email,
                  onTap: () => _open(context, 'mailto:$email', tx('البريد الإلكتروني')),
                  onCopy: () => _copy(context, email, tx('البريد الإلكتروني')),
                  copyTooltip: tx('نسخ البريد'),
                ),
                _ContactTile(
                  icon: Icons.language_rounded,
                  color: AppColors.doctor,
                  title: tx('الموقع الشخصي'),
                  value: 'islam-portfolio-phi.vercel.app',
                  onTap: () => _open(context, portfolio, tx('الموقع الشخصي')),
                ),
                _ContactTile(
                  icon: Icons.terminal_rounded,
                  color: AppColors.navy,
                  title: 'GitHub',
                  value: 'github.com/Islam412',
                  onTap: () => _open(context, github, 'GitHub'),
                ),
                _ContactTile(
                  icon: Icons.business_center_outlined,
                  color: const Color(0xFF0A66C2),
                  title: 'LinkedIn',
                  value: 'islam-hamdy-62a94826b',
                  onTap: () => _open(context, linkedin, 'LinkedIn'),
                ),
                _ContactTile(
                  icon: Icons.facebook_rounded,
                  color: const Color(0xFF1877F2),
                  title: 'Facebook',
                  value: 'Islam Hamdy',
                  onTap: () => _open(context, facebook, 'Facebook'),
                ),
                _ContactTile(
                  icon: Icons.camera_alt_outlined,
                  color: const Color(0xFFD62976),
                  title: 'Instagram',
                  value: '@islam_hamdy412',
                  onTap: () => _open(context, instagram, 'Instagram'),
                ),
              ];
              if (!twoColumns) {
                return Column(
                  children: [
                    for (final tile in tiles) Padding(padding: const EdgeInsets.only(bottom: 10), child: tile),
                  ],
                );
              }
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final tile in tiles)
                    SizedBox(
                      width: (constraints.maxWidth - 12) / 2,
                      child: tile,
                    ),
                ],
              );
            },
          ),
        ),
        const SectionTitle('دعم التطبيق'),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
          child: Card(
            child: Column(
              children: [
                ListTile(
                  leading: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(color: context.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(13)),
                    child: Icon(Icons.info_outline_rounded, color: context.primary, size: 21),
                  ),
                  title: const AppText('My CIC — المعهد الكندي بمصر', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800)),
                  subtitle: AppText('الإصدار ${AppConfig.appVersion}', style: const TextStyle(fontSize: 11, color: AppColors.muted)),
                ),
                const Divider(height: 1),
                const Padding(
                  padding: EdgeInsets.fromLTRB(18, 14, 18, 16),
                  child: AppText(
                    'تم تصميم وتطوير هذا التطبيق ليجمع كل خدمات المعهد في تجربة واحدة عربية وإنجليزية، بوضع فاتح وداكن وتخصيص كامل للواجهة.',
                    style: TextStyle(fontSize: 11.5, height: 1.6, color: AppColors.muted),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _heroAction(BuildContext context, {required IconData icon, required String label, required String url}) {
    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.white,
        backgroundColor: Colors.white.withValues(alpha: 0.12),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.22)),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      onPressed: () => _open(context, url, label),
      icon: Icon(icon, size: 16),
      label: AppText(label, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: Colors.white)),
    );
  }
}

class _Avatar extends StatelessWidget {
  final bool compact;

  const _Avatar({required this.compact});

  @override
  Widget build(BuildContext context) {
    final size = compact ? 118.0 : 138.0;
    return Container(
      width: size + 10,
      height: size + 10,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          colors: [Color(0xFFE8C15A), Colors.white, Color(0xFFE8C15A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.22), blurRadius: 22, offset: const Offset(0, 10)),
        ],
      ),
      child: ClipOval(
        child: Image.asset(
          'assets/images/islam_hamdy.jpg',
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => Container(
            color: Colors.white24,
            child: Icon(Icons.person_rounded, color: Colors.white, size: size * 0.55),
          ),
        ),
      ),
    );
  }
}

class _ContactTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String value;
  final VoidCallback onTap;
  final VoidCallback? onCopy;
  final String? copyTooltip;

  const _ContactTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.value,
    required this.onTap,
    this.onCopy,
    this.copyTooltip,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.surfaceColor,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: context.borderColor),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(13)),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(title, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: context.onSurfaceColor)),
                    const SizedBox(height: 2),
                    AppText(
                      value,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 10.5, color: context.mutedColor, height: 1.35),
                    ),
                  ],
                ),
              ),
              if (onCopy != null)
                IconButton(
                  tooltip: copyTooltip,
                  visualDensity: VisualDensity.compact,
                  onPressed: onCopy,
                  icon: Icon(Icons.copy_rounded, size: 17, color: context.mutedColor),
                ),
              Icon(Icons.open_in_new_rounded, size: 16, color: color),
            ],
          ),
        ),
      ),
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
      decoration: BoxDecoration(color: color, shape: BoxShape.circle, boxShadow: [BoxShadow(blurRadius: 70, color: color)]),
    );
  }
}
