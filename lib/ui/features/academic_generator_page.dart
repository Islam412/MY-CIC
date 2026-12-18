import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/ai_persona.dart';
import '../../core/enums.dart';
import '../../core/locale_controller.dart';
import '../../core/theme.dart';
import '../../core/translations.dart';
import '../../data/models.dart';
import '../../services/academic_generator_service.dart';
import '../../state/app_controller.dart';
import '../common/widgets.dart';

class AcademicGeneratorPage extends ConsumerStatefulWidget {
  const AcademicGeneratorPage({super.key});

  @override
  ConsumerState<AcademicGeneratorPage> createState() => _AcademicGeneratorPageState();
}

class _AcademicGeneratorPageState extends ConsumerState<AcademicGeneratorPage> {
  final _topic = TextEditingController();
  final _student = TextEditingController();
  String _courseId = '';
  int _sections = 5;
  int _questions = 6;
  String _level = 'medium';
  StudyMaterialType _materialType = StudyMaterialType.notes;

  @override
  void dispose() {
    _topic.dispose();
    _student.dispose();
    super.dispose();
  }

  String get _lang => appLocale.value.languageCode;

  Widget _courseField(List<Course> courses) => DropdownButtonFormField<String>(
        initialValue: _courseId.isEmpty ? null : _courseId,
        isExpanded: true,
        decoration: InputDecoration(labelText: tx('المادة')),
        items: [
          const DropdownMenuItem(value: '', child: AppText('بدون مادة')),
          ...courses.map((c) => DropdownMenuItem(value: c.id, child: AppText(c.name, maxLines: 1, overflow: TextOverflow.ellipsis))),
        ],
        onChanged: (value) => setState(() => _courseId = value ?? ''),
      );

  Widget _topicField() => AppTextField(label: 'الموضوع أو عنوان المحاضرة', controller: _topic);

  void _generateMaterial() {
    final topic = _topic.text.trim();
    if (topic.isEmpty) {
      showMessage(context, 'اكتب الموضوع أولاً', error: true);
      return;
    }
    final user = ref.read(appProvider).currentUser!;
    final material = StudyMaterial(
      id: newId(),
      courseId: _courseId,
      title: _lang == 'en' ? 'Handout: $topic' : 'ملزمة: $topic',
      description: AcademicGeneratorService.materialOutline(topic, _sections, _lang),
      type: _materialType,
      uploadedBy: user.id,
      uploadedAt: DateTime.now(),
      size: 'AI',
    );
    ref.read(appProvider.notifier).addMaterial(material);
    showMessage(context, 'تم إنشاء الملزمة — راجعها من صفحة الملازم');
  }

  void _generateExam() {
    final topic = _topic.text.trim();
    if (topic.isEmpty) {
      showMessage(context, 'اكتب الموضوع أولاً', error: true);
      return;
    }
    final user = ref.read(appProvider).currentUser!;
    final exam = Exam(
      id: newId(),
      courseId: _courseId,
      title: _lang == 'en' ? 'Exam: $topic' : 'امتحان: $topic',
      date: DateTime.now().add(const Duration(days: 7)),
      durationMinutes: _questions * 2 + 10,
      totalMarks: 100,
      status: ExamStatus.draft,
      questions: AcademicGeneratorService.examQuestions(topic, _questions, _level, _lang),
      createdBy: user.id,
    );
    ref.read(appProvider.notifier).addExam(exam);
    showMessage(context, 'تم إنشاء امتحان مسودة — راجع الأسئلة من صفحة الامتحانات');
  }

  Future<void> _uploadFiles() async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx', 'ppt', 'pptx', 'txt', 'mp4', 'mov', 'webm'],
    );
    if (result == null || result.files.isEmpty) return;
    final user = ref.read(appProvider).currentUser!;
    final controller = ref.read(appProvider.notifier);
    var materialCount = 0;
    var examCount = 0;
    for (final file in result.files) {
      final ext = file.extension?.toLowerCase() ?? '';
      final isVideo = ['mp4', 'mov', 'webm'].contains(ext);
      final isExam = file.name.toLowerCase().contains('exam') || file.name.contains('امتحان');
      final title = file.name.replaceAll(RegExp(r'\.[^.]+$'), '');
      controller.addMaterial(StudyMaterial(
        id: newId(),
        courseId: _courseId,
        title: title,
        description: 'ملف مرفوع: ${file.name}\n${file.path ?? ''}',
        type: file.name.contains('عملي') || file.name.toLowerCase().contains('practical')
            ? StudyMaterialType.practical
            : isVideo
                ? StudyMaterialType.video
                : ext == 'pdf'
                    ? StudyMaterialType.pdf
                    : StudyMaterialType.notes,
        uploadedBy: user.id,
        uploadedAt: DateTime.now(),
        size: '${(file.size / 1024).toStringAsFixed(0)} KB',
      ));
      materialCount++;
      if (isExam) {
        controller.addExam(Exam(
          id: newId(),
          courseId: _courseId,
          title: 'امتحان مرفوع: $title',
          date: DateTime.now().add(const Duration(days: 7)),
          durationMinutes: 60,
          totalMarks: 100,
          status: ExamStatus.draft,
          questions: [
            ExamQuestion(
              id: newId(),
              text: 'راجع الملف المرفوع "$title" وأجب عن الأسئلة داخله.',
              type: 'text',
              options: const [],
              correctAnswer: 'تُصحح يدوياً من الملف المرفوع.',
              marks: 100,
            ),
          ],
          createdBy: user.id,
        ));
        examCount++;
      }
    }
    if (mounted) showMessage(context, 'تم رفع $materialCount ملف وإنشاء $examCount امتحان مسودة');
  }

  Future<void> _copy(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) showMessage(context, 'تم النسخ');
  }

  @override
  Widget build(BuildContext context) {
    final courses = ref.watch(appProvider).courses;
    return DefaultTabController(
      length: 4,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 110),
        children: [
          const PageHeader(title: 'توليد تلقائي ومساعدة الدكاترة', subtitle: 'ملازم وامتحانات جاهزة للمراجعة، ورفع المحاضرات والامتحانات'),
          TabBar(
            isScrollable: true,
            tabs: [
              Tab(icon: Icon(Icons.menu_book_outlined, size: 18), text: tx('ملزمة')),
              Tab(icon: Icon(Icons.assignment_outlined, size: 18), text: tx('امتحان')),
              Tab(icon: Icon(Icons.upload_file_outlined, size: 18), text: tx('رفع ملفات')),
              Tab(icon: Icon(Icons.support_agent_outlined, size: 18), text: tx('مساعد دكتور')),
            ],
          ),
          SizedBox(
            height: 620,
            child: TabBarView(children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Card(child: Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  _courseField(courses),
                  const SizedBox(height: 12),
                  _topicField(),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<StudyMaterialType>(
                    initialValue: _materialType,
                    decoration: InputDecoration(labelText: tx('النوع')),
                    items: [StudyMaterialType.notes, StudyMaterialType.practical, StudyMaterialType.pdf, StudyMaterialType.video]
                        .map((t) => DropdownMenuItem(value: t, child: AppText(t.label)))
                        .toList(),
                    onChanged: (v) => setState(() => _materialType = v ?? StudyMaterialType.notes),
                  ),
                  const SizedBox(height: 16),
                  AppText('عدد الوحدات: $_sections', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                  Slider(value: _sections.toDouble(), min: 3, max: 8, divisions: 5, onChanged: (v) => setState(() => _sections = v.round())),
                  const SizedBox(height: 8),
                  SizedBox(width: double.infinity, child: FilledButton.icon(onPressed: _generateMaterial, icon: const Icon(Icons.auto_fix_high, size: 18), label: const AppText('توليد الملزمة'))),
                  const SizedBox(height: 10),
                  const AppText('تُنشأ الملزمة كمسودة قابلة للتعديل في صفحة الملازم.', style: TextStyle(fontSize: 10.5, color: AppColors.muted)),
                ]))),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Card(child: Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  _courseField(courses),
                  const SizedBox(height: 12),
                  _topicField(),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _level,
                    decoration: InputDecoration(labelText: tx('الصعوبة')),
                    items: const [
                      DropdownMenuItem(value: 'easy', child: AppText('سهلة')),
                      DropdownMenuItem(value: 'medium', child: AppText('متوسطة')),
                      DropdownMenuItem(value: 'hard', child: AppText('صعبة')),
                    ],
                    onChanged: (v) => setState(() => _level = v ?? 'medium'),
                  ),
                  const SizedBox(height: 16),
                  AppText('عدد الأسئلة: $_questions', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                  Slider(value: _questions.toDouble(), min: 3, max: 12, divisions: 9, onChanged: (v) => setState(() => _questions = v.round())),
                  const SizedBox(height: 8),
                  SizedBox(width: double.infinity, child: FilledButton.icon(onPressed: _generateExam, icon: const Icon(Icons.quiz_outlined, size: 18), label: const AppText('توليد الامتحان'))),
                  const SizedBox(height: 10),
                  const AppText('يُنشأ الامتحان كمسودة؛ راجع الإجابات الصحيحة قبل النشر.', style: TextStyle(fontSize: 10.5, color: AppColors.muted)),
                ]))),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Card(child: Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  _courseField(courses),
                  const SizedBox(height: 18),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(color: AppColors.blue.withValues(alpha: 0.06), borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
                    child: Column(children: [
                      const Icon(Icons.cloud_upload_outlined, size: 44, color: AppColors.blue),
                      const SizedBox(height: 12),
                      const AppText('ملاحظات، محاضرات، وامتحانات', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 6),
                      const AppText('PDF · Word · PowerPoint · نص · فيديو', textAlign: TextAlign.center, style: TextStyle(fontSize: 10.5, color: AppColors.muted)),
                      const SizedBox(height: 16),
                      FilledButton.icon(onPressed: _uploadFiles, icon: const Icon(Icons.upload, size: 18), label: const AppText('اختر الملفات')),
                    ]),
                  ),
                  const SizedBox(height: 12),
                  const AppText('الملفات التي اسمها يحتوي على "امتحان" تُنشئ امتحان مسودة تلقائياً.', style: TextStyle(fontSize: 10.5, color: AppColors.muted)),
                ]))),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Card(child: Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  _topicField(),
                  const SizedBox(height: 12),
                  AppTextField(label: 'اسم الطالب', controller: _student),
                  const SizedBox(height: 16),
                  SizedBox(width: double.infinity, child: OutlinedButton.icon(
                    onPressed: () async => _copy(AcademicGeneratorService.announcement(_topic.text.trim().isEmpty ? 'المحاضرة القادمة' : _topic.text.trim(), _lang)),
                    icon: const Icon(Icons.campaign_outlined, size: 18),
                    label: const AppText('صياغة إعلان للطلاب'),
                  )),
                  const SizedBox(height: 10),
                  SizedBox(width: double.infinity, child: OutlinedButton.icon(
                    onPressed: () async => _copy(AcademicGeneratorService.feedback(
                      _student.text.trim().isEmpty ? 'الطالب' : _student.text.trim(),
                      78,
                      _lang,
                    )),
                    icon: const Icon(Icons.feedback_outlined, size: 18),
                    label: const AppText('ملاحظة تصحيح جاهزة'),
                  )),
                  const SizedBox(height: 10),
                  SizedBox(width: double.infinity, child: FilledButton.icon(
                    onPressed: () {
                      setPersona(ref, aiPersonas.firstWhere((p) => p.id == 'doctor'));
                      showMessage(context, 'تم اختيار شخصية مساعد الدكاترة — افتح المساعد من القائمة');
                    },
                    icon: const Icon(Icons.auto_awesome, size: 18),
                    label: const AppText('تفعيل مساعد الدكاترة'),
                  )),
                ]))),
              ),
            ]),
          ),
        ],
      ),
    );
  }
}
