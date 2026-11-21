import 'package:flutter/material.dart';

import '../../core/translations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/animations.dart';
import '../../core/config.dart';
import '../../core/enums.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../state/app_controller.dart';
import '../common/widgets.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appProvider);
    final user = state.currentUser!;
    final color = AppColors.roleColor(user.role);

    return ListView(
      children: [
        AnimatedEnter(child: _hero(context, user, color)),
        AnimatedEnter(index: 1, child: _stats(context, ref, user.role)),
        AnimatedEnter(index: 2, child: _quickActions(context, user.role)),
        AnimatedEnter(index: 3, child: _roleContent(context, ref, user.role)),
        AnimatedEnter(index: 4, child: _aiBanner(context)),
        const SizedBox(height: 90),
      ],
    );
  }

  Widget _hero(BuildContext context, AppUser user, Color color) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 20, 20, 4),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(colors: [AppColors.navy, color], begin: AlignmentDirectional.topStart, end: AlignmentDirectional.bottomEnd),
        boxShadow: [BoxShadow(color: color.withValues(alpha: 0.22), blurRadius: 22, offset: const Offset(0, 10))],
      ),
      child: Stack(children: [
        Positioned(
          top: -70,
          left: -40,
          child: Container(
            width: 200,
            height: 200,
            decoration: const BoxDecoration(color: Colors.white10, shape: BoxShape.circle),
          ),
        ),
        Positioned(
          bottom: -80,
          right: -30,
          child: Container(
            width: 220,
            height: 220,
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.08), shape: BoxShape.circle),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(22),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                AppText('${tx('مرحباً')}، ${userName(user)}', style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w700, color: Colors.white)),
                const SizedBox(height: 6),
                AppText('${user.role.label} · ${user.branch.label} · ${user.department}', style: const TextStyle(fontSize: 12, color: Colors.white70)),
                const SizedBox(height: 14),
                AppText(AppConfig.tagline, style: const TextStyle(fontSize: 12.5, color: Color(0xFFF2E2B8))),
              ]),
            ),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(18)),
              child: Icon(Icons.account_balance_rounded, color: Colors.white.withValues(alpha: 0.9), size: 30),
            ),
          ]),
        ),
      ]),
    );
  }

  Widget _stats(BuildContext context, WidgetRef ref, AppRole role) {
    final s = ref.watch(appProvider);
    final uid = s.currentUser!.id;
    final myPayments = s.payments.where((p) => p.studentId == uid).toList();
    final myGrades = s.grades.where((g) => g.studentId == uid).toList();
    final avg = myGrades.isEmpty ? 0.0 : myGrades.map((g) => g.percent).reduce((a, b) => a + b) / myGrades.length;
    final doctorExams = s.exams.where((e) => e.createdBy == uid).length;
    final pendingSubs = s.submissions.where((x) => x.status != SubmissionStatus.graded && s.exams.any((e) => e.id == x.examId && e.createdBy == uid)).length;
    final overdue = s.payments.where((p) => p.status == PaymentStatus.overdue).length;
    final openTickets = s.tickets.where((t) => t.status != TicketStatus.resolved).length;

    final cards = switch (role) {
      AppRole.student => [
          StatCard(label: 'معدلي العام', value: '${avg.toStringAsFixed(1)}%', icon: Icons.trending_up, color: AppColors.blue, onTap: () => context.go('/grades')),
          StatCard(label: 'امتحانات قادمة', value: '${s.exams.where((e) => e.status == ExamStatus.published).length}', icon: Icons.assignment, color: AppColors.doctor, onTap: () => context.go('/exams')),
          StatCard(label: 'مدفوعات مستحقة', value: '${myPayments.where((p) => p.status != PaymentStatus.paid).length}', icon: Icons.receipt_long, color: AppColors.finance, onTap: () => context.go('/payments')),
          StatCard(label: 'ملازم متاحة', value: '${s.materials.length}', icon: Icons.menu_book, color: AppColors.teal, onTap: () => context.go('/materials')),
        ],
      AppRole.doctor => [
          StatCard(label: 'امتحاناتي', value: '$doctorExams', icon: Icons.assignment, color: AppColors.doctor, onTap: () => context.go('/exams')),
          StatCard(label: 'حلول بانتظار التصحيح', value: '$pendingSubs', icon: Icons.rule_folder, color: AppColors.warning, onTap: () => context.go('/submissions')),
          StatCard(label: 'ملازمي', value: '${s.materials.where((m) => m.uploadedBy == uid).length}', icon: Icons.menu_book, color: AppColors.teal, onTap: () => context.go('/materials')),
          StatCard(label: 'طلابي', value: '${s.users.where((u) => u.role == AppRole.student).length}', icon: Icons.groups, color: AppColors.blue, onTap: () => context.go('/submissions')),
        ],
      AppRole.admin => [
          StatCard(label: 'إجمالي المستخدمين', value: '${s.users.length}', icon: Icons.groups, color: AppColors.blue, onTap: () => context.go('/people')),
          StatCard(label: 'الأخبار المنشورة', value: '${s.news.length}', icon: Icons.campaign, color: AppColors.doctor, onTap: () => context.go('/news')),
          StatCard(label: 'تذاكر مفتوحة', value: '$openTickets', icon: Icons.support_agent, color: AppColors.warning, onTap: () => context.go('/tickets')),
          StatCard(label: 'فواتير متأخرة', value: '$overdue', icon: Icons.receipt_long, color: AppColors.danger, onTap: () => context.go('/payments')),
        ],
      AppRole.finance => [
          StatCard(label: 'إجمالي الفواتير', value: '${s.payments.length}', icon: Icons.receipt_long, color: AppColors.finance, onTap: () => context.go('/payments')),
          StatCard(label: 'متأخرات', value: '$overdue', icon: Icons.warning_amber, color: AppColors.danger, onTap: () => context.go('/payments')),
          StatCard(label: 'المحصل هذا الشهر', value: '${s.payments.where((p) => p.status == PaymentStatus.paid).length}', icon: Icons.payments, color: AppColors.blue, onTap: () => context.go('/payments')),
          StatCard(label: 'إيمالات مرسلة', value: '${s.sentEmails.length}', icon: Icons.mail, color: AppColors.doctor, onTap: () => context.go('/emails')),
        ],
      AppRole.technical => [
          StatCard(label: 'تذاكر نشطة', value: '$openTickets', icon: Icons.confirmation_number, color: AppColors.technical, onTap: () => context.go('/tickets')),
          StatCard(label: 'قوالب الإيمال', value: '${s.emailTemplates.length}', icon: Icons.mail, color: AppColors.doctor, onTap: () => context.go('/emails')),
          StatCard(label: 'المستخدمون', value: '${s.users.length}', icon: Icons.groups, color: AppColors.blue, onTap: () => context.go('/people')),
          StatCard(label: 'تم حلها', value: '${s.tickets.where((t) => t.status == TicketStatus.resolved).length}', icon: Icons.check_circle, color: AppColors.success, onTap: () => context.go('/tickets')),
        ],
    };
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 4,
      childAspectRatio: 1.15,
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 0),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      children: cards.asMap().entries.map((entry) => AnimatedEnter(index: entry.key + 1, child: entry.value)).toList(),
    );
  }

  Widget _quickActions(BuildContext context, AppRole role) {
    final actions = switch (role) {
      AppRole.student => [('الجدول', Icons.calendar_month, '/schedule'), ('الدرجات', Icons.grading, '/grades'), ('المدفوعات', Icons.payments, '/payments'), ('الأخبار', Icons.campaign, '/news')],
      AppRole.doctor => [('امتحان جديد', Icons.add_task, '/exams'), ('حلول الطلاب', Icons.rule_folder, '/submissions'), ('رفع ملزمة', Icons.upload_file, '/materials'), ('الأخبار', Icons.campaign, '/news')],
      AppRole.admin => [('إضافة مستخدم', Icons.person_add, '/people'), ('نشر خبر', Icons.campaign, '/news'), ('التذاكر', Icons.support_agent, '/tickets'), ('المدفوعات', Icons.payments, '/payments')],
      AppRole.finance => [('الفواتير', Icons.receipt_long, '/payments'), ('إرسال إيمال', Icons.mail, '/emails'), ('الأخبار', Icons.campaign, '/news'), ('الإشعارات', Icons.notifications, '/notifications')],
      AppRole.technical => [('تذكرة جديدة', Icons.add_comment, '/tickets'), ('الإيمالات', Icons.mail, '/emails'), ('المستخدمون', Icons.groups, '/people'), ('المساعد', Icons.auto_awesome, '/ai')],
    };
    final chipColor = context.primary;
    final chipSurface = context.surfaceColor;
    final chipForeground = context.onSurfaceColor;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: actions.asMap().entries.map((entry) {
          final a = entry.value;
          return AnimatedEnter(
            index: entry.key,
            offsetY: 10,
            child: ActionChip(
              avatar: Icon(a.$2, size: 16, color: chipColor),
              label: AppText(a.$1, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: chipForeground)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: BorderSide(color: chipColor.withValues(alpha: 0.16))),
              backgroundColor: chipSurface,
              onPressed: () => context.go(a.$3),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _roleContent(BuildContext context, WidgetRef ref, AppRole role) {
    final s = ref.watch(appProvider);
    final uid = s.currentUser!.id;
    return switch (role) {
      AppRole.student => _studentContent(context, s, uid),
      AppRole.doctor => _doctorContent(context, s, uid),
      AppRole.admin => _adminContent(context, s),
      AppRole.finance => _financeContent(context, s),
      AppRole.technical => _technicalContent(context, s),
    };
  }

  Widget _studentContent(BuildContext context, AppState s, String uid) {
    final overdue = s.payments.where((p) => p.studentId == uid && p.status != PaymentStatus.paid).toList();
    final branch = s.currentUser!.branch;
    final next = s.schedule
        .where((item) => item.weekday == (DateTime.now().weekday + 1) % 7 && (item.branch == branch || item.branch == Branch.both))
        .toList()
      ..sort((a, b) => (a.start.hour * 60 + a.start.minute).compareTo(b.start.hour * 60 + b.start.minute));
    final exams = s.exams.where((e) => e.status == ExamStatus.published).take(2).toList();
    final grades = s.grades.where((g) => g.studentId == uid).toList();
    final meetings = s.meetings.where((m) => m.startsAt.isAfter(DateTime.now())).take(2).toList();
    final videos = s.lectureVideos.take(2).toList();
    return Column(children: [
      if (overdue.isNotEmpty)
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: AppColors.danger.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.danger.withValues(alpha: 0.2))),
            child: Row(children: [
              const Icon(Icons.warning_amber, color: AppColors.danger),
              const SizedBox(width: 10),
              Expanded(child: AppText('لديك ${overdue.length} دفعة مستحقة.', style: const TextStyle(fontSize: 12.5, color: AppColors.danger, fontWeight: FontWeight.w700))),
              TextButton(onPressed: () => context.go('/payments'), child: const AppText('عرض')),
            ]),
          ),
        ),
      SectionTitle('محاضرات اليوم', trailing: TextButton(onPressed: () => context.go('/schedule'), child: const AppText('الكل'))),
      _listCard(next.map((item) {
        final course = s.courses.firstWhere((c) => c.id == item.courseId, orElse: () => s.courses.first);
        return ListTile(
          leading: CircleAvatar(backgroundColor: AppColors.blue.withValues(alpha: 0.1), child: const Icon(Icons.book, color: AppColors.blue, size: 18)),
          title: AppText(course.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
          subtitle: AppText('${item.start.format(context)} - ${item.end.format(context)} · ${item.room} · ${item.type.label}'),
        );
      }).toList()),
      SectionTitle('امتحانات قادمة', trailing: TextButton(onPressed: () => context.go('/exams'), child: const AppText('الكل'))),
      _listCard(exams.map((e) => ListTile(
        leading: const CircleAvatar(backgroundColor: Color(0xFFF3EDFF), child: Icon(Icons.assignment, color: AppColors.doctor, size: 18)),
        title: AppText(e.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
        subtitle: AppText('${AppConfig.date(e.date)} · ${e.durationMinutes} دقيقة'),
      )).toList()),
      SectionTitle('ميتنجات قادمة', trailing: TextButton(onPressed: () => context.go('/meetings'), child: const AppText('الكل'))),
      _listCard(meetings.map((m) => ListTile(
        leading: CircleAvatar(backgroundColor: AppColors.blue.withValues(alpha: 0.1), child: const Icon(Icons.video_call, color: AppColors.blue, size: 18)),
        title: AppText(m.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
        subtitle: AppText('${AppConfig.date(m.startsAt)} · ${AppConfig.time(TimeOfDay.fromDateTime(m.startsAt))}'),
        onTap: () => context.go('/meetings'),
      )).toList()),
      SectionTitle('محاضرات الفيديو', trailing: TextButton(onPressed: () => context.go('/lectures'), child: const AppText('الكل'))),
      _listCard(videos.map((v) {
        final progress = s.videoProgress.firstWhere((p) => p.videoId == v.id && p.studentId == uid, orElse: () => VideoProgress(id: '', videoId: v.id, studentId: uid, watchedSeconds: 0, lastPositionSeconds: 0, updatedAt: DateTime.now()));
        return ListTile(
          leading: CircleAvatar(backgroundColor: AppColors.doctor.withValues(alpha: 0.1), child: const Icon(Icons.play_circle_outline, color: AppColors.doctor, size: 18)),
          title: AppText(v.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
          subtitle: AppText('${(progress.percent(v) * 100).toStringAsFixed(0)}% ${'تمت المشاهدة'}'),
          onTap: () => context.go('/lectures'),
        );
      }).toList()),
      if (grades.isNotEmpty) ...[
        SectionTitle('آخر الدرجات'),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: _progressCard(grades.map((g) => (g.courseId, g.percent)).toList(), s)),
      ],
    ]);
  }

  Widget _doctorContent(BuildContext context, AppState s, String uid) {
    final pending = s.submissions.where((x) => x.status != SubmissionStatus.graded && s.exams.any((e) => e.id == x.examId && e.createdBy == uid)).toList();
    final myExams = s.exams.where((e) => e.createdBy == uid).take(3).toList();
    final myMeetings = s.meetings.where((m) => m.doctorId == uid).take(3).toList();
    return Column(children: [
      SectionTitle('حلول تحتاج مراجعة', trailing: TextButton(onPressed: () => context.go('/submissions'), child: const AppText('الكل'))),
      _listCard(pending.take(4).map((sub) {
        final student = s.users.firstWhere((u) => u.id == sub.studentId, orElse: () => s.users.first);
        return ListTile(
          leading: CircleAvatar(backgroundColor: AppColors.warning.withValues(alpha: 0.12), child: const Icon(Icons.rule_folder, color: AppColors.warning, size: 18)),
          title: AppText(userName(student), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
          subtitle: AppText(sub.needsManualReview ? 'سؤال مقالي يحتاج تقييمك' : 'إجابة موضوعية تم تصحيحها آلياً'),
          trailing: const Icon(Icons.arrow_back_ios, size: 14),
          onTap: () => context.go('/submissions'),
        );
      }).toList()),
      SectionTitle('امتحاناتي', trailing: TextButton(onPressed: () => context.go('/exams'), child: const AppText('إدارة'))),
      _listCard(myExams.map((e) => ListTile(
        leading: CircleAvatar(backgroundColor: AppColors.doctor.withValues(alpha: 0.1), child: const Icon(Icons.assignment, color: AppColors.doctor, size: 18)),
        title: AppText(e.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
        subtitle: AppText('${e.status.label} · ${e.questions.length} سؤال · ${AppConfig.date(e.date)}'),
      )).toList()),
      SectionTitle('ميتنجاتي', trailing: TextButton(onPressed: () => context.go('/meetings'), child: const AppText('إدارة'))),
      _listCard(myMeetings.map((m) => ListTile(
        leading: CircleAvatar(backgroundColor: AppColors.blue.withValues(alpha: 0.1), child: const Icon(Icons.video_call, color: AppColors.blue, size: 18)),
        title: AppText(m.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
        subtitle: AppText('${AppConfig.date(m.startsAt)} · ${m.state.label}'),
        onTap: () => context.go('/meetings'),
      )).toList()),
    ]);
  }

  Widget _adminContent(BuildContext context, AppState s) {
    final byRole = AppRole.values.map((r) => (r, s.users.where((u) => u.role == r).length)).toList();
    return Column(children: [
      SectionTitle('توزيع الحسابات'),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(children: byRole.map((entry) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(children: [
            Icon(entry.$1.icon, size: 16, color: AppColors.roleColor(entry.$1)),
            const SizedBox(width: 8),
            SizedBox(width: 70, child: AppText(entry.$1.label, style: const TextStyle(fontSize: 11.5))),
            Expanded(child: LinearProgressIndicator(value: s.users.isEmpty ? 0 : entry.$2 / s.users.length, color: AppColors.roleColor(entry.$1), backgroundColor: AppColors.border, minHeight: 7, borderRadius: BorderRadius.circular(8))),
            const SizedBox(width: 8),
            AppText('${entry.$2}', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800)),
          ]),
        )).toList()))),
      ),
      SectionTitle('آخر المستخدمين', trailing: TextButton(onPressed: () => context.go('/people'), child: const AppText('إدارة'))),
      _listCard(s.users.take(4).map((u) => ListTile(
        leading: CircleAvatar(backgroundColor: AppColors.roleColor(u.role).withValues(alpha: 0.12), child: AppText(u.initials, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800))),
        title: AppText(userName(u), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
        subtitle: AppText('${u.role.label} · ${u.branch.label}'),
      )).toList()),
    ]);
  }

  Widget _financeContent(BuildContext context, AppState s) {
    final paid = s.payments.where((p) => p.status == PaymentStatus.paid).fold<double>(0, (a, p) => a + p.amount);
    final total = s.payments.fold<double>(0, (a, p) => a + p.amount);
    final overdue = s.payments.where((p) => p.status == PaymentStatus.overdue).toList();
    return Column(children: [
      SectionTitle('نسبة التحصيل'),
      Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: Card(child: Padding(padding: const EdgeInsets.all(18), child: Column(children: [
        Row(children: [
          AppText('${total == 0 ? 0 : (paid / total * 100).toStringAsFixed(1)}%', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: AppColors.success)),
          const Spacer(),
          AppText('${AppConfig.money(paid)} من ${AppConfig.money(total)}', style: const TextStyle(fontSize: 11, color: AppColors.muted)),
        ]),
        const SizedBox(height: 12),
        LinearProgressIndicator(value: total == 0 ? 0 : paid / total, minHeight: 10, color: AppColors.success, backgroundColor: AppColors.border, borderRadius: BorderRadius.circular(8)),
      ])))),
      SectionTitle('فواتير متأخرة', trailing: TextButton(onPressed: () => context.go('/payments'), child: const AppText('عرض'))),
      _listCard(overdue.map((p) {
        final student = s.users.firstWhere((u) => u.id == p.studentId, orElse: () => s.users.first);
        return ListTile(
          leading: const CircleAvatar(backgroundColor: Color(0xFFFDECEC), child: Icon(Icons.warning_amber, color: AppColors.danger, size: 18)),
          title: AppText(userName(student), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
          subtitle: AppText('${AppConfig.money(p.amount)} · ${p.invoiceNo}'),
        );
      }).toList()),
    ]);
  }

  Widget _technicalContent(BuildContext context, AppState s) {
    final open = s.tickets.where((t) => t.status != TicketStatus.resolved).toList();
    return Column(children: [
      SectionTitle('تذاكر تحتاج متابعة', trailing: TextButton(onPressed: () => context.go('/tickets'), child: const AppText('الكل'))),
      _listCard(open.map((t) => ListTile(
        leading: CircleAvatar(backgroundColor: AppColors.technical.withValues(alpha: 0.12), child: const Icon(Icons.confirmation_number, color: AppColors.technical, size: 18)),
        title: AppText(t.subject, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
        subtitle: AppText('${t.category} · ${t.status.label}'),
      )).toList()),
    ]);
  }

  Widget _progressCard(List<(String, double)> items, AppState s) {
    return Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(children: items.map((item) {
      final course = s.courses.firstWhere((c) => c.id == item.$1, orElse: () => s.courses.first);
      final color = item.$2 >= 85 ? AppColors.success : item.$2 >= 65 ? AppColors.blue : AppColors.warning;
      return Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Row(children: [
        SizedBox(width: 100, child: AppText(course.code, style: const TextStyle(fontSize: 11.5))),
        Expanded(child: LinearProgressIndicator(value: (item.$2 / 100).clamp(0, 1), color: color, backgroundColor: AppColors.border, minHeight: 7, borderRadius: BorderRadius.circular(8))),
        const SizedBox(width: 8),
        AppText('${item.$2.toStringAsFixed(0)}%', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800)),
      ]));
    }).toList())));
  }

  Widget _aiBanner(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
        child: InkWell(
          onTap: () => context.go('/ai'),
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: LinearGradient(colors: [AppColors.doctor.withValues(alpha: 0.16), AppColors.blue.withValues(alpha: 0.12)]),
              border: Border.all(color: AppColors.border),
            ),
            child: const Row(children: [
              Icon(Icons.auto_awesome, color: AppColors.doctor, size: 30),
              SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                AppText('جرّب المساعد الذكي', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                SizedBox(height: 3),
                AppText('اسأله عن أي شيء يخص المعهد أو مادتك الدراسية', style: TextStyle(fontSize: 11.5, color: AppColors.muted)),
              ])),
              Icon(Icons.arrow_back_ios, size: 16, color: AppColors.muted),
            ]),
          ),
        ),
      );

  Widget _listCard(List<Widget> children) {
    if (children.isEmpty) {
      return const Padding(padding: EdgeInsets.symmetric(vertical: 18), child: AppText('لا توجد بيانات حالياً', style: TextStyle(color: AppColors.muted, fontSize: 12)));
    }
    return Card(child: Column(children: children.divide(const Divider(height: 1, indent: 16, endIndent: 16)).toList()));
  }
}

extension _Divide<T> on Iterable<T> {
  Iterable<T> divide(T separator) sync* {
    final iterator = this.iterator;
    if (!iterator.moveNext()) return;
    yield iterator.current;
    while (iterator.moveNext()) {
      yield separator;
      yield iterator.current;
    }
  }
}
