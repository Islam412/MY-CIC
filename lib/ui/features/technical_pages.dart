import 'package:flutter/material.dart';

import '../../core/translations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config.dart';
import '../../core/enums.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../state/app_controller.dart';
import '../common/widgets.dart';

class TicketsPage extends ConsumerStatefulWidget {
  const TicketsPage({super.key});

  @override
  ConsumerState<TicketsPage> createState() => _TicketsPageState();
}

class _TicketsPageState extends ConsumerState<TicketsPage> {
  int _filter = 0;

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(appProvider);
    final items = s.tickets.where((t) => _filter == 0 || t.status == TicketStatus.values[_filter - 1]).toList();

    return ListView(
      padding: const EdgeInsets.only(bottom: 100),
      children: [
        PageHeader(
          title: 'الدعم والتذاكر',
          subtitle: 'بلّغ عن أي مشكلة وتابع حالة الحل',
          actions: [
            IconButton(tooltip: tx('تذكرة جديدة'), onPressed: () => _showCreate(context, ref), icon: const Icon(Icons.add_comment_outlined)),
          ],
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: SegmentedButton<int>(
            segments: const [
              ButtonSegment(value: 0, label: AppText('الكل')),
              ButtonSegment(value: 1, label: AppText('مفتوحة')),
              ButtonSegment(value: 2, label: AppText('جارية')),
              ButtonSegment(value: 3, label: AppText('محلولة')),
            ],
            selected: {_filter},
            onSelectionChanged: (v) => setState(() => _filter = v.first),
          ),
        ),
        if (items.isEmpty)
          const EmptyView(title: 'لا توجد تذاكر', icon: Icons.confirmation_number_outlined)
        else
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Column(
              children: items.map((t) {
                final creator = s.users.firstWhere((u) => u.id == t.createdBy, orElse: () => s.users.first);
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Expanded(child: AppText(t.subject, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800))),
                        StatusChip(t.status.label, ticketStatusColor(t.status)),
                      ]),
                      const SizedBox(height: 8),
                      AppText(t.body, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 12,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Row(mainAxisSize: MainAxisSize.min, children: [
                            Icon(Icons.person_outline, size: 14, color: AppColors.muted),
                            const SizedBox(width: 5),
                            AppText(userName(creator), style: const TextStyle(fontSize: 11, color: AppColors.muted)),
                          ]),
                          Row(mainAxisSize: MainAxisSize.min, children: [
                            Icon(Icons.category_outlined, size: 14, color: AppColors.muted),
                            const SizedBox(width: 5),
                            AppText(t.category, style: const TextStyle(fontSize: 11, color: AppColors.muted)),
                          ]),
                          Row(mainAxisSize: MainAxisSize.min, children: [
                            Icon(Icons.schedule_outlined, size: 14, color: AppColors.muted),
                            const SizedBox(width: 5),
                            AppText(AppConfig.date(t.createdAt), style: const TextStyle(fontSize: 10.5, color: AppColors.muted)),
                          ]),
                        ],
                      ),
                      if (t.messages.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(10)),
                          child: AppText('${tx('آخر تحديث')}: ${tx(t.messages.last)}', style: const TextStyle(fontSize: 11, color: AppColors.muted)),
                        ),
                      ],
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          OutlinedButton.icon(onPressed: () => _showDetail(context, t), icon: const Icon(Icons.visibility_outlined, size: 15), label: const AppText('التفاصيل')),
                          FilledButton.tonal(
                            onPressed: () {
                              final next = t.status == TicketStatus.resolved ? TicketStatus.open : TicketStatus.resolved;
                              ref.read(appProvider.notifier).updateTicket(t.id, next);
                              showMessage(context, next == TicketStatus.resolved ? 'تم إغلاق التذكرة' : 'تمت إعادة فتح التذكرة');
                            },
                            child: Row(mainAxisSize: MainAxisSize.min, children: [
                              Icon(t.status == TicketStatus.resolved ? Icons.replay : Icons.check, size: 15),
                              const SizedBox(width: 6),
                              AppText(t.status == TicketStatus.resolved ? 'إعادة فتح' : 'حل'),
                            ]),
                          ),
                        ],
                      ),
                    ]),
                  ),
                );
              }).toList(),
            ),
          ),
      ],
    );
  }

  void _showCreate(BuildContext context, WidgetRef ref) {
    final subject = TextEditingController();
    final body = TextEditingController();
    String category = 'عام';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(builder: (context, setState) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const AppText('تذكرة جديدة'),
          content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
            DropdownButtonFormField<String>(
              initialValue: category,
              decoration: InputDecoration(labelText: tx('التصنيف')),
              items: ['عام', 'حسابات', 'درجات', 'ملازم', 'مدفوعات', 'تطبيق']
                  .map((c) => DropdownMenuItem(value: c, child: AppText(c)))
                  .toList(),
              onChanged: (v) => setState(() => category = v!),
            ),
            const SizedBox(height: 12),
            AppTextField(label: 'العنوان', controller: subject),
            AppTextField(label: 'وصف المشكلة', controller: body, maxLines: 4),
          ])),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const AppText('إلغاء')),
            FilledButton(onPressed: () {
              if (subject.text.trim().isEmpty) return;
              ref.read(appProvider.notifier).addTicket(SupportTicket(
                    id: newId(),
                    subject: subject.text.trim(),
                    body: body.text.trim(),
                    createdBy: ref.read(appProvider).currentUser!.id,
                    category: category,
                    status: TicketStatus.open,
                    createdAt: DateTime.now(),
                  ));
              Navigator.pop(context);
              showMessage(context, 'تم إنشاء التذكرة، سيتم متابعتها قريباً');
            }, child: const AppText('إرسال')),
          ],
        );
      }),
    );
  }

  void _showDetail(BuildContext context, SupportTicket ticket) {
    final reply = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (context) => Padding(
        padding: EdgeInsets.fromLTRB(22, 20, 22, MediaQuery.of(context).viewInsets.bottom + 24),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          AppText(ticket.subject, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          AppText(ticket.body, style: const TextStyle(fontSize: 12.5, color: AppColors.muted)),
          const SizedBox(height: 14),
          if (ticket.messages.isNotEmpty)
            SizedBox(
              height: 140,
              child: ListView.builder(
                itemCount: ticket.messages.length,
                itemBuilder: (context, i) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(children: [
                    const Icon(Icons.chat_bubble_outline, size: 15, color: AppColors.blue),
                    const SizedBox(width: 8),
                    Expanded(child: AppText(ticket.messages[i], style: const TextStyle(fontSize: 12))),
                  ]),
                ),
              ),
            ),
          AppTextField(label: 'إضافة رد', controller: reply, maxLines: 2),
          SizedBox(width: double.infinity, child: ElevatedButton.icon(
            onPressed: () {
              if (reply.text.trim().isEmpty) return;
              ref.read(appProvider.notifier).replyTicket(ticket.id, reply.text.trim());
              Navigator.pop(context);
              showMessage(context, 'تم إضافة الرد وتحديث حالة التذكرة');
            },
            icon: const Icon(Icons.send, size: 16),
            label: const AppText('إرسال الرد'),
          )),
        ]),
      ),
    );
  }
}

class EmailsPage extends ConsumerStatefulWidget {
  const EmailsPage({super.key});

  @override
  ConsumerState<EmailsPage> createState() => _EmailsPageState();
}

class _EmailsPageState extends ConsumerState<EmailsPage> {
  final int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(appProvider);
    return DefaultTabController(
      length: 2,
      initialIndex: _tab,
      child: Scaffold(
        body: ListView(
          padding: const EdgeInsets.only(bottom: 100),
          children: [
            PageHeader(
              title: 'الإيمالات الموحدة',
              subtitle: 'قوالب جاهزة وسجل لكل الرسائل المرسلة',
              actions: [IconButton(tooltip: tx('قالب جديد'), onPressed: () => _showAddTemplate(context, ref), icon: const Icon(Icons.add))],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TabBar(
                tabs: [
                  Tab(text: tx('القوالب (${s.emailTemplates.length})'), icon: Icon(Icons.description_outlined, size: 16)),
                  Tab(text: tx('سجل الإرسال'), icon: Icon(Icons.outbox_outlined, size: 16)),
                ],
              ),
            ),
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.62,
              child: TabBarView(children: [
                _templates(s.emailTemplates),
                _sent(s.sentEmails),
              ]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _templates(List<EmailTemplate> templates) {
    if (templates.isEmpty) return const EmptyView(title: 'لا توجد قوالب', icon: Icons.description_outlined);
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      itemCount: templates.length,
      itemBuilder: (context, i) {
        final t = templates[i];
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              StatusChip(t.category, AppColors.doctor),
              const Spacer(),
              IconButton(onPressed: () => ref.read(appProvider.notifier).deleteEmailTemplate(t.id), icon: const Icon(Icons.delete_outline, size: 17, color: AppColors.danger)),
            ]),
            const SizedBox(height: 6),
            AppText(t.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            AppText(t.subject, style: const TextStyle(fontSize: 12, color: AppColors.blue)),
            const SizedBox(height: 8),
            AppText(t.body, maxLines: 2, style: const TextStyle(fontSize: 11.5, color: AppColors.muted)),
            const SizedBox(height: 10),
            Align(alignment: Alignment.centerLeft, child: FilledButton.tonal(onPressed: () => _showCompose(context, ref, t), child: const AppText('استخدام القالب'))),
          ])),
        );
      },
    );
  }

  Widget _sent(List<SentEmail> emails) {
    if (emails.isEmpty) return const EmptyView(title: 'لم يتم إرسال إيمالات بعد', icon: Icons.outbox_outlined);
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      itemCount: emails.length,
      itemBuilder: (context, i) {
        final e = emails[i];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(backgroundColor: AppColors.success.withValues(alpha: 0.12), child: const Icon(Icons.check, color: AppColors.success, size: 18)),
            title: AppText(e.subject, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
            subtitle: AppText('إلى: ${e.to} · ${AppConfig.date(e.sentAt)}'),
            onTap: () => showMessage(context, e.body),
          ),
        );
      },
    );
  }

  void _showCompose(BuildContext context, WidgetRef ref, EmailTemplate template) {
    final to = TextEditingController();
    final subject = TextEditingController(text: template.subject);
    final body = TextEditingController(text: template.body);
    final user = ref.read(appProvider).currentUser!;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const AppText('إرسال إيمال'),
        content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
          AppTextField(label: 'إلى (بريد أو أكثر بفاصلة)', controller: to, keyboard: TextInputType.emailAddress),
          AppTextField(label: 'الموضوع', controller: subject),
          AppTextField(label: 'النص', controller: body, maxLines: 8),
          const SizedBox(height: 4),
          const AppText('المتغيرات المتاحة: {{name}}، {{date}}، {{course}}، {{ticket}}', style: TextStyle(fontSize: 10.5, color: AppColors.muted)),
        ])),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const AppText('إلغاء')),
          FilledButton(onPressed: () {
            if (to.text.trim().isEmpty) return;
            final filled = body.text
                .replaceAll('{{name}}', userName(user))
                .replaceAll('{{date}}', AppConfig.date(DateTime.now()))
                .replaceAll('{{course}}', 'المادة')
                .replaceAll('{{ticket}}', ' رقم التذكرة');
            ref.read(appProvider.notifier).sendEmail(to.text.trim(), subject.text.trim(), filled);
            Navigator.pop(context);
            showMessage(context, 'تم حفظ الإيمال في سجل الإرسال');
          }, child: const AppText('إرسال')),
        ],
      ),
    );
  }

  void _showAddTemplate(BuildContext context, WidgetRef ref) {
    final name = TextEditingController();
    final subject = TextEditingController();
    final body = TextEditingController();
    String category = 'عام';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(builder: (context, setState) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const AppText('قالب جديد'),
          content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
            AppTextField(label: 'اسم القالب', controller: name),
            AppTextField(label: 'الموضوع', controller: subject),
            AppTextField(label: 'النص', controller: body, maxLines: 6),
            DropdownButtonFormField<String>(
              initialValue: category,
              decoration: InputDecoration(labelText: tx('التصنيف')),
              items: ['عام', 'طلاب', 'مالي', 'أكاديمي', 'تقني'].map((c) => DropdownMenuItem(value: c, child: AppText(c))).toList(),
              onChanged: (v) => setState(() => category = v!),
            ),
          ])),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const AppText('إلغاء')),
            FilledButton(onPressed: () {
              if (name.text.trim().isEmpty) return;
              ref.read(appProvider.notifier).addEmailTemplate(EmailTemplate(
                    id: newId(),
                    name: name.text.trim(),
                    subject: subject.text.trim(),
                    body: body.text.trim(),
                    category: category,
                  ));
              Navigator.pop(context);
              showMessage(context, 'تمت إضافة القالب');
            }, child: const AppText('إضافة')),
          ],
        );
      }),
    );
  }
}
