import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/config.dart';
import '../../core/theme.dart';
import '../../core/translations.dart';
import '../../services/media_store.dart';
import '../../state/app_controller.dart';
import '../common/widgets.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(appProvider).currentUser!;
    final color = AppColors.roleColor(user.role);

    Future<void> pick(String field) async {
      final picker = ImagePicker();
      final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85, maxWidth: 1200, maxHeight: 1200);
      if (picked == null) return;
      try {
        final bytes = await picked.readAsBytes();
        final codec = await ui.instantiateImageCodec(bytes, targetWidth: 760, targetHeight: 760);
        final frame = await codec.getNextFrame();
        final encoded = await frame.image.toByteData(format: ui.ImageByteFormat.png);
        if (encoded == null) throw Exception('تعذر ضغط الصورة');
        final value = await MediaStore.save('${user.id}_$field', encoded.buffer.asUint8List());
        final oldValue = field == 'avatar' ? user.avatarBase64 : field == 'front' ? user.cardFrontBase64 : user.cardBackBase64;
        if (oldValue != value) await MediaStore.delete(oldValue);
        ref.read(appProvider.notifier).updateUser(user.copyWith(
              avatarBase64: field == 'avatar' ? value : user.avatarBase64,
              cardFrontBase64: field == 'front' ? value : user.cardFrontBase64,
              cardBackBase64: field == 'back' ? value : user.cardBackBase64,
            ));
        if (context.mounted) showMessage(context, 'تم حفظ الصورة');
      } catch (e) {
        if (context.mounted) showMessage(context, 'تعذر حفظ الصورة: $e', error: true);
      }
    }

    Future<void> remove(String field) async {
      final ok = await confirmAction(context, title: 'حذف الصورة؟', message: 'سيتم حذف الصورة من ملفك الشخصي.');
      if (!ok) return;
      await MediaStore.delete(field == 'avatar' ? user.avatarBase64 : field == 'front' ? user.cardFrontBase64 : user.cardBackBase64);
      ref.read(appProvider.notifier).updateUser(user.copyWith(
            avatarBase64: field == 'avatar' ? '' : user.avatarBase64,
            cardFrontBase64: field == 'front' ? '' : user.cardFrontBase64,
            cardBackBase64: field == 'back' ? '' : user.cardBackBase64,
          ));
    }

    Future<void> editNames() async {
      final arabic = TextEditingController(text: user.name);
      final english = TextEditingController(text: user.nameEn);
      final saved = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const AppText('تعديل الاسم'),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              AppTextField(label: 'الاسم بالعربية', controller: arabic),
              AppTextField(label: 'الاسم بالإنجليزية', controller: english),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const AppText('إلغاء')),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: const AppText('حفظ')),
          ],
        ),
      );
      if (saved != true) return;
      final ar = arabic.text.trim();
      final en = english.text.trim();
      ref.read(appProvider.notifier).updateUser(user.copyWith(
            name: ar.isEmpty ? user.name : ar,
            nameEn: en.isEmpty ? (ar.isEmpty ? user.nameEn : ar) : en,
          ));
      if (context.mounted) showMessage(context, 'تم حفظ الاسم');
    }

    Future<void> copyValue(String value, String label) async {
      if (value.isEmpty || value == '-') return;
      await Clipboard.setData(ClipboardData(text: value));
      if (context.mounted) showMessage(context, '${tx('تم نسخ')} ${tx(label)}');
    }

    Future<void> changePassword() async {
      final current = TextEditingController();
      final next = TextEditingController();
      final confirm = TextEditingController();
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const AppText('تغيير كلمة المرور', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              AppTextField(label: 'كلمة المرور الحالية', controller: current, obscure: true),
              AppTextField(label: 'كلمة المرور الجديدة', controller: next, obscure: true),
              AppTextField(label: 'تأكيد كلمة المرور الجديدة', controller: confirm, obscure: true),
              const SizedBox(height: 4),
              const AppText('6 أحرف على الأقل. لا تشارك كلمة المرور مع أي شخص.', style: TextStyle(fontSize: 10.5, color: AppColors.muted)),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext), child: const AppText('إلغاء')),
            FilledButton(
              onPressed: () {
                if (next.text != confirm.text) {
                  showMessage(dialogContext, 'كلمتا المرور الجديدتان غير متطابقتين', error: true);
                  return;
                }
                final error = ref.read(appProvider.notifier).changePassword(user.id, current.text, next.text);
                if (error != null) {
                  showMessage(dialogContext, error, error: true);
                  return;
                }
                Navigator.pop(dialogContext);
                showMessage(context, 'تم تغيير كلمة المرور بنجاح');
              },
              child: const AppText('حفظ'),
            ),
          ],
        ),
      );
    }

    Widget imageOrInitials(String? value, double radius) {
      final placeholder = CircleAvatar(radius: radius, backgroundColor: color, child: AppText(user.initials, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: Colors.white)));
      if (value == null || value.isEmpty) return placeholder;
      return FutureBuilder<Uint8List?>(
        future: MediaStore.bytes(value),
        builder: (context, snapshot) {
          final bytes = snapshot.data;
          if (bytes == null) return placeholder;
          return CircleAvatar(radius: radius, backgroundColor: color, backgroundImage: MemoryImage(bytes));
        },
      );
    }

    Widget photoTile({required String title, required String subtitle, required IconData icon, required String? value, required String field}) {
      final placeholder = Icon(icon, color: color, size: 21);
      return ListTile(
        leading: Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
          clipBehavior: Clip.antiAlias,
          child: value == null || value.isEmpty
              ? placeholder
              : FutureBuilder<Uint8List?>(
                  future: MediaStore.bytes(value),
                  builder: (context, snapshot) {
                    final bytes = snapshot.data;
                    if (bytes == null) return placeholder;
                    return Image.memory(bytes, fit: BoxFit.cover, errorBuilder: (_, _, _) => placeholder);
                  },
                ),
        ),
        title: AppText(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
        subtitle: AppText(value == null || value.isEmpty ? subtitle : 'تم الرفع · اضغط للتغيير', style: const TextStyle(fontSize: 10.5, color: AppColors.muted)),
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          IconButton(tooltip: tx('تغيير'), onPressed: () => pick(field), icon: const Icon(Icons.camera_alt_outlined, size: 18)),
          if (value != null && value.isNotEmpty)
            IconButton(tooltip: tx('حذف'), onPressed: () => remove(field), icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.danger)),
        ]),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              children: [
                Stack(children: [
                  imageOrInitials(user.avatarBase64, 42),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Material(
                      color: color,
                      shape: const CircleBorder(),
                      clipBehavior: Clip.antiAlias,
                      child: IconButton(
                        padding: const EdgeInsets.all(6),
                        onPressed: () => pick('avatar'),
                        icon: const Icon(Icons.camera_alt, size: 15, color: Colors.white),
                      ),
                    ),
                  ),
                ]),
                const SizedBox(height: 14),
                InkWell(
                  onTap: editNames,
                  borderRadius: BorderRadius.circular(10),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Flexible(
                      child: AppText(userName(user), style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800), maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.edit_outlined, size: 15, color: AppColors.muted),
                  ]),
                ),
                const SizedBox(height: 4),
                StatusChip(user.role.label, color),
                const SizedBox(height: 18),
                const Divider(),
                Row(children: [
                  Expanded(child: InfoRow(icon: Icons.mail_outline, label: 'البريد', value: user.email)),
                  IconButton(
                    tooltip: tx('نسخ الحساب الجامعي'),
                    onPressed: () => copyValue(user.email, 'الحساب الجامعي'),
                    icon: const Icon(Icons.alternate_email, size: 18, color: AppColors.muted),
                  ),
                ]),
                Row(children: [
                  Expanded(child: InfoRow(icon: Icons.phone_outlined, label: 'الهاتف', value: user.phone)),
                  IconButton(
                    tooltip: tx('نسخ الهاتف'),
                    onPressed: () => copyValue(user.phone, 'الهاتف'),
                    icon: const Icon(Icons.copy_outlined, size: 18, color: AppColors.muted),
                  ),
                ]),
                InfoRow(icon: Icons.location_on_outlined, label: 'الفرع', value: user.branch.label),
                InfoRow(icon: Icons.domain_outlined, label: 'القسم', value: user.department),
                Row(children: [
                  Expanded(child: InfoRow(icon: Icons.badge_outlined, label: 'الرقم الأكاديمي', value: user.academicNumber ?? '-')),
                  IconButton(
                    tooltip: tx('نسخ الرقم الأكاديمي'),
                    onPressed: () => copyValue(user.academicNumber ?? '', 'الرقم الأكاديمي'),
                    icon: const Icon(Icons.copy_outlined, size: 18, color: AppColors.muted),
                  ),
                ]),
                const Padding(
                  padding: EdgeInsets.fromLTRB(46, 0, 46, 8),
                  child: AppText('رقم ثابت من الجامعة ولا يمكن تعديله', style: TextStyle(fontSize: 10.5, color: AppColors.muted)),
                ),
                if (user.studentCode != null)
                  Row(children: [
                    Expanded(child: InfoRow(icon: Icons.code_outlined, label: 'الكود', value: user.studentCode!)),
                    IconButton(
                      tooltip: tx('نسخ الكود'),
                      onPressed: () => copyValue(user.studentCode!, 'الكود'),
                      icon: const Icon(Icons.copy_outlined, size: 18, color: AppColors.muted),
                    ),
                  ]),
                if (user.jobTitle != null) InfoRow(icon: Icons.work_outline, label: 'المسمى', value: user.jobTitle!),
                InfoRow(icon: Icons.calendar_today_outlined, label: 'تاريخ الانضمام', value: AppConfig.date(user.joinedAt)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Column(children: [
            ListTile(
              leading: Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                child: Icon(Icons.lock_outline_rounded, color: color, size: 21),
              ),
              title: const AppText('كلمة المرور والأمان', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
              subtitle: AppText(
                user.mustChangePassword
                    ? 'تستخدم كلمة مرور مؤقتة — يُنصح بتغييرها الآن'
                    : 'تغيير كلمة مرور حسابك ومتابعة حالة الأمان',
                style: TextStyle(fontSize: 10.5, color: user.mustChangePassword ? AppColors.warning : AppColors.muted),
              ),
              trailing: FilledButton.tonalIcon(
                onPressed: changePassword,
                icon: const Icon(Icons.key_outlined, size: 16),
                label: const AppText('تغيير'),
              ),
            ),
            if (user.passwordUpdatedAt != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: AppText(
                    'آخر تحديث لكلمة المرور: ${AppConfig.date(user.passwordUpdatedAt!)}',
                    style: const TextStyle(fontSize: 10.5, color: AppColors.muted),
                  ),
                ),
              ),
          ]),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 14, 8, 8),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: AppText('الصور والكارنيه', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
              ),
              const SizedBox(height: 6),
              photoTile(title: 'الصورة الشخصية', subtitle: 'اضغط لإضافة صورة ملفك', icon: Icons.person_outline, value: user.avatarBase64, field: 'avatar'),
              const Divider(height: 1),
              photoTile(title: 'وجه الكارنيه', subtitle: 'اضغط لرفع صورة وجه الكارنيه', icon: Icons.credit_card, value: user.cardFrontBase64, field: 'front'),
              const Divider(height: 1),
              photoTile(title: 'ظهر الكارنيه', subtitle: 'اضغط لرفع صورة ظهر الكارنيه', icon: Icons.credit_card_off_outlined, value: user.cardBackBase64, field: 'back'),
            ]),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(children: [
            ListTile(
              leading: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(13)),
                child: Icon(Icons.palette_outlined, color: color, size: 21),
              ),
              title: const AppText('المظهر واللغة', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800)),
              subtitle: const AppText('الوضع الفاتح والداكن، الألوان، حجم الخط واللغة', style: TextStyle(fontSize: 10.5, color: AppColors.muted)),
              trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.muted),
              onTap: () => context.go('/appearance'),
            ),
            const Divider(height: 1),
            ListTile(
              leading: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: color.withValues(alpha: 0.1), shape: BoxShape.circle),
                clipBehavior: Clip.antiAlias,
                child: Image.asset(
                  'assets/images/islam_hamdy.jpg',
                  width: 44,
                  height: 44,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Icon(Icons.person_rounded, color: color, size: 22),
                ),
              ),
              title: const AppText('مهندس اسلام حمدى', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800)),
              subtitle: const AppText('مطور التطبيق · تواصل معي', style: TextStyle(fontSize: 10.5, color: AppColors.muted)),
              trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.muted),
              onTap: () => context.go('/developer'),
            ),
          ]),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AppText('عن التطبيق', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                const AppText(
                  'منصة موحدة تخدم الطلاب والدكاترة والإدارة والفريق المالي والفريق التقني '
                  'في فرعي المعهد الكندي بزايد والتجمع. تشمل الجداول والدرجات والامتحانات '
                  'والملازم والمدفوعات والأخبار والإيمالات الموحدة والمساعد الذكي.',
                  style: TextStyle(fontSize: 12.5, color: AppColors.muted, height: 1.6),
                ),
                const SizedBox(height: 12),
                Row(children: [
                  const Icon(Icons.info_outline, size: 16, color: AppColors.blue),
                  const SizedBox(width: 8),
                  AppText('الإصدار ${AppConfig.appVersion} · ${AppConfig.appNameEn}', style: const TextStyle(fontSize: 11, color: AppColors.muted)),
                ]),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
