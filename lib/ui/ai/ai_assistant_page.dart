import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../core/ai_persona.dart';
import '../../core/ai_settings.dart';
import '../../core/ai_voice_controller.dart';
import '../../core/animations.dart';
import '../../core/config.dart';
import '../../core/enums.dart';
import '../../core/locale_controller.dart';
import '../../core/theme.dart';
import '../../core/translations.dart';
import '../../data/models.dart';
import '../../services/ai_service.dart';
import '../../services/media_store.dart';
import '../../services/tts_service.dart';
import '../../state/app_controller.dart';

class AiAssistantPage extends ConsumerStatefulWidget {
  const AiAssistantPage({super.key});

  @override
  ConsumerState<AiAssistantPage> createState() => _AiAssistantPageState();
}

class _AiAssistantPageState extends ConsumerState<AiAssistantPage> with TickerProviderStateMixin {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  final _scroll = ScrollController();
  final List<AiAttachment> _pendingAttachments = [];
  final SpeechToText _speech = SpeechToText();
  final AudioRecorder _recorder = AudioRecorder();
  bool _speechReady = false;
  bool _listening = false;
  bool _recording = false;
  bool _busy = false;
  String? _speakingId;
  late final AnimationController _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))..repeat();

  @override
  void dispose() {
    TtsService.instance.stop();
    _speech.cancel();
    _recorder.dispose();
    _pulse.dispose();
    _controller.dispose();
    _focus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  List<String> _suggestions(AppRole role) {
    if (appLocale.value.languageCode == 'en') {
      return switch (role) {
        AppRole.student => ['Explain normalization in databases', 'Build me a study plan', 'Summarize my grades', 'My upcoming exams'],
        AppRole.doctor => ['Suggest 5 questions about networks', 'Write grading feedback', 'Draft an exam announcement', 'Summarize the institute'],
        AppRole.admin => ['Summarize the institute this week', 'Write an announcement', 'Review payment reports', 'Analyze open tickets'],
        AppRole.finance => ['Write a polite payment reminder', 'Summarize overdue fees', 'Draft a payment receipt', 'Review this month’s collection'],
        AppRole.technical => ['Draft a support reply', 'Analyze user tickets', 'Suggest an app improvement', 'Draft a maintenance email'],
      };
    }
    return switch (role) {
      AppRole.student => ['اشرح التطبيع في قاعدة البيانات', 'رتب لي خطة مذاكرة', 'لخص المرفق', 'اصنع لي أسئلة امتحان'],
      AppRole.doctor => ['اقترح 5 أسئلة عن الشبكات', 'اكتب ملاحظة تصحيح للطالب', 'صيغ إعلان اختبار', 'لخص المرفق واصنع منه أسئلة'],
      AppRole.admin => ['لخص حالة المعهد هذا الأسبوع', 'اكتب إعلان للطلاب', 'راجع تقارير المدفوعات', 'حلل التذاكر المفتوحة'],
      AppRole.finance => ['اكتب تذكير دفع مهذب', 'لخص المتأخرات', 'صيغ إيصال دفع', 'راجع تحصيل الشهر'],
      AppRole.technical => ['اكتب رد على تذكرة دعم', 'حلل تذاكر المستخدمين', 'اقترح تحسين للتطبيق', 'صيغ إيمال صيانة'],
    };
  }

  Map<String, String> _context() {
    final s = ref.read(appProvider);
    final uid = s.currentUser!.id;
    return {
      'الاسم': userName(s.currentUser!),
      'الرقم الأكاديمي': s.currentUser!.academicNumber ?? s.currentUser!.studentCode ?? '-',
      'الفرع': s.currentUser!.branch.label,
      'الدور': s.currentUser!.role.label,
      'عدد الطلاب': '${s.users.where((u) => u.role == AppRole.student).length}',
      'الامتحانات النشطة': '${s.exams.where((e) => e.status == ExamStatus.published).length}',
      'الملازم': '${s.materials.length}',
      'الفواتير المتأخرة': '${s.payments.where((p) => p.status == PaymentStatus.overdue).length}',
      'تذاكر مفتوحة': '${s.tickets.where((t) => t.status != TicketStatus.resolved).length}',
      'درجاتي': '${s.grades.where((g) => g.studentId == uid).length}',
    };
  }

  Future<void> _send([String? preset]) async {
    final typed = (preset ?? _controller.text).trim();
    final attachments = List<AiAttachment>.from(_pendingAttachments);
    if ((typed.isEmpty && attachments.isEmpty) || _busy) return;
    final text = typed.isEmpty ? (appLocale.value.languageCode == 'ar' ? 'حلل المرفق' : 'Analyze the attachment') : typed;
    final controller = ref.read(appProvider.notifier);
    final role = ref.read(appProvider).currentUser!.role;
    final history = ref.read(appProvider).chat.toList();
    _controller.clear();
    _pendingAttachments.clear();
    if (mounted) {
      setState(() {
        _speakingId = null;
        _busy = true;
      });
    }
    _scrollToEnd();

    try {
      controller.addChatMessage(AiChatMessage(id: newId(), text: text, isUser: true, at: DateTime.now(), mode: AiMode.local, attachments: attachments));
      final reply = await AiService.instance.ask(
        text,
        role,
        context: _context(),
        persona: ref.read(personaProvider),
        history: history,
        attachments: attachments,
        apiKey: ref.read(aiKeyProvider),
        model: ref.read(aiModelProvider),
        provider: ref.read(aiProviderProvider),
        baseUrl: ref.read(aiBaseUrlProvider),
      );
      if (!mounted) return;
      final id = newId();
      controller.addChatMessage(AiChatMessage(id: id, text: reply.text, isUser: false, at: DateTime.now(), mode: reply.mode));
      _scrollToEnd();
      if (reply.fallback && (reply.error ?? '').trim().isNotEmpty) {
        _toast(reply.error!);
      }
      if (ref.read(autoSpeakProvider)) await _speak(reply.text, id);
    } catch (_) {
      if (!mounted) return;
      controller.addChatMessage(AiChatMessage(
        id: newId(),
        text: appLocale.value.languageCode == 'ar'
            ? 'تعذر الاتصال بالمساعد الآن. جرّب مرة أخرى أو غيّر المزود من الإعدادات.'
            : 'Could not reach the assistant right now. Try again or switch provider from settings.',
        isUser: false,
        at: DateTime.now(),
        mode: AiMode.local,
      ));
      _scrollToEnd();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _speak(String text, String id) async {
    setState(() => _speakingId = id);
    await TtsService.instance.speak(
      text,
      languageCode: appLocale.value.languageCode,
      rate: ref.read(speechRateProvider),
    );
    if (mounted) setState(() => _speakingId = null);
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 280), curve: Curves.easeOut);
      }
    });
  }

  void _showVoiceSettings() {
    final autoSpeak = ref.read(autoSpeakProvider);
    double localRate = ref.read(speechRateProvider);
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(22, 6, 22, 26),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: context.primary.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(14)),
              child: Icon(Icons.record_voice_over_outlined, color: context.primary),
            ),
            const SizedBox(width: 12),
            AppText(tx('إعدادات الصوت'), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          ]),
          const SizedBox(height: 14),
          SwitchListTile(
            value: autoSpeak,
            onChanged: (value) => setState(() => setAutoSpeak(ref, value)),
            title: AppText(tx('التحدث تلقائياً بعد كل رد'), style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
            subtitle: AppText(tx('كي هيقرأ الرد بصوت عربي ذكوري واضح'), style: const TextStyle(fontSize: 11.5, color: AppColors.muted)),
          ),
          const SizedBox(height: 8),
          AppText(tx('سرعة الصوت'), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
          StatefulBuilder(
            builder: (context, setLocal) => Slider(
              value: localRate,
              min: 0.7,
              max: 1.25,
              divisions: 11,
              label: '${(localRate * 100).toStringAsFixed(0)}%',
              onChanged: (value) {
                setLocal(() => localRate = value);
                setSpeechRate(ref, value);
              },
            ),
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: FilledButton.icon(
              onPressed: () => TtsService.instance.speak(
                appLocale.value.languageCode == 'ar' ? 'أهلاً، أنا كي، مساعدك الذكي في المعهد الكندي.' : 'Hi, I’m Ki, your assistant at the Canadian Institute.',
                languageCode: appLocale.value.languageCode,
                rate: ref.read(speechRateProvider),
              ),
              icon: const Icon(Icons.volume_up_rounded, size: 18),
              label: AppText(tx('تجربة الصوت')),
            ),
          ),
        ]),
      ),
    );
  }

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: AppText(tx(message))));
  }

  Future<bool> _requestPermissions({bool camera = false, bool microphone = false, bool media = true}) async {
    final permissions = <Permission>[];
    if (microphone) permissions.add(Permission.microphone);
    if (camera) permissions.add(Permission.camera);
    if (media) permissions.addAll([Permission.photos, Permission.videos, Permission.audio]);
    if (permissions.isEmpty) return true;
    final results = await permissions.request();
    return results.values.every((status) => status.isGranted || status.isLimited);
  }

  Future<Uint8List?> _readPath(String? path) async {
    if (path == null) return null;
    try {
      return await File(path).readAsBytes();
    } catch (_) {
      return null;
    }
  }

  Future<void> _addBytesAttachment(String name, Uint8List bytes, {String? mime}) async {
    if (bytes.isEmpty) {
      _toast('الملف فارغ');
      return;
    }
    if (bytes.lengthInBytes > 15 * 1024 * 1024) {
      _toast('الحد الأقصى للمرفق 15 ميجابايت');
      return;
    }
    final mimeType = mime ?? _mimeFor(name);
    final path = await MediaStore.save('ai_${newId()}_${name.replaceAll(RegExp(r'\s+'), '_')}', bytes);
    final attachment = AiAttachment(
      id: newId(),
      name: name,
      path: path,
      mimeType: mimeType,
      kind: mimeType.startsWith('image/')
          ? AiAttachmentKind.image
          : mimeType.startsWith('video/')
              ? AiAttachmentKind.video
              : AiAttachmentKind.file,
    );
    if (!mounted) return;
    setState(() => _pendingAttachments.add(attachment));
  }

  Future<void> _pickFiles() async {
    if (!await _requestPermissions()) {
      _toast('السماح بالوصول للملفات مطلوب');
      return;
    }
    final result = await FilePicker.platform.pickFiles(allowMultiple: true, type: FileType.any, withData: true);
    if (result == null) return;
    for (final file in result.files) {
      final bytes = file.bytes ?? await _readPath(file.path);
      if (bytes != null) await _addBytesAttachment(file.name, bytes);
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    if (!await _requestPermissions(camera: source == ImageSource.camera, media: source == ImageSource.gallery)) {
      _toast('السماح بالكاميرا أو الصور مطلوب');
      return;
    }
    final picked = await ImagePicker().pickImage(source: source, imageQuality: 85, maxWidth: 1920, maxHeight: 1920);
    if (picked == null) return;
    await _addBytesAttachment(picked.name, await picked.readAsBytes(), mime: 'image/jpeg');
  }

  Future<void> _pickVideo(ImageSource source) async {
    if (!await _requestPermissions(camera: source == ImageSource.camera, media: source == ImageSource.gallery)) {
      _toast('السماح بالكاميرا أو الفيديو مطلوب');
      return;
    }
    final picked = await ImagePicker().pickVideo(source: source, maxDuration: const Duration(seconds: 60));
    if (picked == null) return;
    await _addBytesAttachment(picked.name, await picked.readAsBytes(), mime: 'video/mp4');
  }

  Future<void> _toggleRecording() async {
    if (_recording) {
      final path = await _recorder.stop();
      if (mounted) setState(() => _recording = false);
      if (path == null) return;
      final bytes = await _readPath(path);
      if (bytes != null) await _addBytesAttachment('ki_audio_${newId()}.m4a', bytes, mime: 'audio/mp4');
      return;
    }
    if (!await _requestPermissions(microphone: true, media: false)) {
      _toast('السماح بالميكروفون مطلوب');
      return;
    }
    final directory = await getTemporaryDirectory();
    await _recorder.start(
      RecordConfig(encoder: AudioEncoder.aacLc, bitRate: 128000, sampleRate: 44100),
      path: '${directory.path}/ki_audio_${newId()}.m4a',
    );
    if (mounted) setState(() => _recording = true);
  }

  void _showAttachmentOptions() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: AppText(tx('صورة من المعرض')),
            onTap: () {
              Navigator.pop(context);
              _pickImage(ImageSource.gallery);
            },
          ),
          ListTile(
            leading: const Icon(Icons.photo_camera_outlined),
            title: AppText(tx('تصوير صورة جديدة')),
            onTap: () {
              Navigator.pop(context);
              _pickImage(ImageSource.camera);
            },
          ),
          ListTile(
            leading: const Icon(Icons.video_library_outlined),
            title: AppText(tx('فيديو من المعرض')),
            onTap: () {
              Navigator.pop(context);
              _pickVideo(ImageSource.gallery);
            },
          ),
          ListTile(
            leading: const Icon(Icons.videocam_outlined),
            title: AppText(tx('تسجيل فيديو')),
            onTap: () {
              Navigator.pop(context);
              _pickVideo(ImageSource.camera);
            },
          ),
          ListTile(
            leading: const Icon(Icons.mic_none_outlined),
            title: AppText(tx('تسجيل صوتي')),
            onTap: () {
              Navigator.pop(context);
              _toggleRecording();
            },
          ),
          ListTile(
            leading: const Icon(Icons.folder_open_outlined),
            title: AppText(tx('ملف')),
            onTap: () {
              Navigator.pop(context);
              _pickFiles();
            },
          ),
        ]),
      ),
    );
  }

  Future<void> _toggleListening() async {
    if (_listening) {
      await _speech.stop();
      if (mounted) setState(() => _listening = false);
      return;
    }
    if (!_speechReady) {
      _speechReady = await _speech.initialize();
    }
    if (!_speechReady) {
      _toast('التعرف على الصوت غير متاح على هذا الجهاز');
      return;
    }
    if (!await _requestPermissions(microphone: true, media: false)) {
      _toast('السماح بالميكروفون مطلوب');
      return;
    }
    setAutoSpeak(ref, true);
    if (mounted) setState(() => _listening = true);
    await _speech.listen(
      listenOptions: SpeechListenOptions(localeId: appLocale.value.languageCode == 'ar' ? 'ar-SA' : 'en-US'),
      onResult: (result) async {
        if (!result.finalResult || !mounted) return;
        await _speech.stop();
        if (!mounted) return;
        setState(() => _listening = false);
        _controller.text = result.recognizedWords;
        _send();
      },
    );
  }

  String _mimeFor(String name) {
    final extension = name.contains('.') ? name.split('.').last.toLowerCase() : '';
    return switch (extension) {
      'jpg' || 'jpeg' => 'image/jpeg',
      'png' => 'image/png',
      'gif' => 'image/gif',
      'webp' => 'image/webp',
      'mp4' => 'video/mp4',
      'mov' => 'video/quicktime',
      'webm' => 'video/webm',
      'pdf' => 'application/pdf',
      'txt' => 'text/plain',
      'csv' => 'text/csv',
      'doc' => 'application/msword',
      'docx' => 'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
      'xls' => 'application/vnd.ms-excel',
      'xlsx' => 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      _ => 'application/octet-stream',
    };
  }

  void _showAiSettings() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => const _AiSettingsSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(appProvider);
    final role = s.currentUser!.role;
    final messages = s.chat;
    final persona = ref.watch(personaProvider);
    final autoSpeak = ref.watch(autoSpeakProvider);
    final lang = appLocale.value.languageCode;
    final provider = ref.watch(aiProviderProvider);
    final apiKey = ref.watch(aiKeyProvider).trim();
    final providerLabel = tx(AppConfig.aiProviders[provider]?['label'] ?? provider);
    final isFree = provider == 'free';
    final isLocal = provider == 'local';
    final ready = isFree || isLocal || apiKey.isNotEmpty;
    final freeBase = ref.watch(aiBaseUrlProvider);
    final freeModelLabel = AppConfig.freeAiEndpoints
            .where((endpoint) => endpoint['baseUrl'] == freeBase)
            .map((endpoint) => endpoint['label'])
            .firstOrNull ??
        AppConfig.freeAiEndpoints.first['label']!;
    final statusText = isLocal
        ? tx('وضع محلي بدون إنترنت')
        : isFree
            ? '${tx('ذكاء اصطناعي مجاني متصل')} · $freeModelLabel'
            : !ready
                ? tx('أضف مفتاح API للتفعيل')
                : provider == 'gemini'
                    ? tx('متصل بـ Gemini')
                    : '${tx('متصل بـ')} $providerLabel';
    ref.listen(aiFocusRequestProvider, (_, _) {
      _focus.requestFocus();
      _scrollToEnd();
    });

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 14, 16, 12),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [context.primary.withValues(alpha: 0.14), Colors.transparent]),
            border: Border(bottom: BorderSide(color: Theme.of(context).dividerColor)),
          ),
          child: Row(children: [
            AnimatedBuilder(
              animation: _pulse,
              builder: (context, child) => Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: context.primary.withValues(alpha: 0.14 + 0.06 * (1 + _pulse.value) / 2),
                ),
                child: child,
              ),
              child: const Icon(Icons.auto_awesome, color: AppColors.doctor, size: 21),
            ),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const AppText('كي', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              AppText(
                '${persona.label(lang)} · ${role.label} · $statusText',
                style: TextStyle(fontSize: 10.5, color: context.onSurfaceColor.withValues(alpha: 0.6)),
              ),
            ])),
            if (_speakingId != null)
              IconButton(
                tooltip: tx('إيقاف الصوت'),
                icon: const Icon(Icons.stop_circle_outlined, size: 20),
                onPressed: () async {
                  await TtsService.instance.stop();
                  if (mounted) setState(() => _speakingId = null);
                },
              ),
            IconButton(
              tooltip: tx('إعدادات الصوت'),
              icon: Icon(autoSpeak ? Icons.record_voice_over : Icons.volume_off_outlined, size: 20),
              onPressed: _showVoiceSettings,
            ),
            IconButton(
              tooltip: tx('إعدادات الذكاء الاصطناعي'),
              icon: const Icon(Icons.tune_outlined, size: 20),
              onPressed: _showAiSettings,
            ),
            IconButton(tooltip: tx('مسح المحادثة'), icon: const Icon(Icons.delete_sweep_outlined, size: 20), onPressed: () => ref.read(appProvider.notifier).clearChat()),
          ]),
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 4),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: [
              AppText('${tx('الشخصية')}: ', style: TextStyle(fontSize: 11, color: context.onSurfaceColor.withValues(alpha: 0.6), fontWeight: FontWeight.w700)),
              ...aiPersonas.map((item) => Padding(
                    padding: const EdgeInsetsDirectional.only(start: 6),
                    child: ChoiceChip(
                      avatar: Icon(_personaIcon(item.id), size: 15, color: item.id == persona.id ? context.primary : AppColors.muted),
                      label: AppText(item.label(lang), style: const TextStyle(fontSize: 10.5)),
                      selected: item.id == persona.id,
                      onSelected: (_) => setPersona(ref, item),
                      side: BorderSide(color: item.id == persona.id ? context.primary : Theme.of(context).dividerColor),
                    ),
                  )),
            ]),
          ),
        ),
        if (!ready)
          Container(
            margin: const EdgeInsets.fromLTRB(20, 10, 20, 0),
            padding: const EdgeInsets.fromLTRB(12, 6, 6, 6),
            decoration: BoxDecoration(color: AppColors.warning.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(12)),
            child: Row(children: [
              const Icon(Icons.key_outlined, size: 16, color: AppColors.warning),
              const SizedBox(width: 8),
              const Expanded(
                child: AppText(
                  'أضف مفتاح API من الإعدادات لتشغيل الردود الحقيقية عبر المزود المختار.',
                  style: TextStyle(fontSize: 10.5, color: AppColors.warning, height: 1.35),
                ),
              ),
              TextButton(
                onPressed: _showAiSettings,
                child: AppText(tx('ربط الآن'), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),
              ),
            ]),
          )
        else if (isLocal)
          Container(
            margin: const EdgeInsets.fromLTRB(20, 10, 20, 0),
            padding: const EdgeInsets.fromLTRB(12, 6, 6, 6),
            decoration: BoxDecoration(color: context.primary.withValues(alpha: 0.06), borderRadius: BorderRadius.circular(12)),
            child: Row(children: [
              Icon(Icons.smartphone_outlined, size: 16, color: context.primary),
              const SizedBox(width: 8),
              const Expanded(
                child: AppText(
                  'المساعد شغال محلياً بدون إنترنت.',
                  style: TextStyle(fontSize: 10.5, color: AppColors.muted, height: 1.35),
                ),
              ),
              TextButton(
                onPressed: _showAiSettings,
                child: AppText(tx('فتح الإعدادات'), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),
              ),
            ]),
          ),
        Expanded(
          child: messages.isEmpty
              ? ListView(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 10),
                  children: [
                    AnimatedEnter(
                      duration: AppMotion.slow,
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(color: context.primary.withValues(alpha: 0.1), shape: BoxShape.circle),
                        child: Icon(Icons.auto_awesome, size: 48, color: context.primary),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const AnimatedEnter(index: 1, child: AppText('كيف أقدر أساعدك اليوم؟', textAlign: TextAlign.center, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700))),
                    const SizedBox(height: 6),
                    const AnimatedEnter(
                      index: 2,
                      child: AppText('اسأل عن المذاكرة، الامتحانات، الدرجات، المدفوعات، أو اطلب مني أكتب لك رسالة',
                          textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: AppColors.muted)),
                    ),
                    const SizedBox(height: 24),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
                      children: _suggestions(role).asMap().entries.map((entry) => AnimatedEnter(
                            index: entry.key + 3,
                            offsetY: 10,
                            child: ActionChip(
                              avatar: Icon(Icons.lightbulb_outline, size: 15, color: context.primary),
                              label: AppText(entry.value, style: const TextStyle(fontSize: 11)),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Theme.of(context).dividerColor)),
                              backgroundColor: context.surfaceColor,
                              onPressed: () => _send(entry.value),
                            ),
                          )).toList(),
                    ),
                  ],
                )
              : ListView.builder(
                  controller: _scroll,
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
                  itemCount: messages.length + (_busy ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (_busy && index == messages.length) {
                      return const _TypingIndicator();
                    }
                    return _bubble(messages[index]);
                  },
                ),
        ),
        Container(
          padding: EdgeInsets.fromLTRB(12, 10, 12, MediaQuery.of(context).viewInsets.bottom + 14),
          decoration: BoxDecoration(
            color: context.surfaceColor,
            border: Border(top: BorderSide(color: Theme.of(context).dividerColor)),
          ),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (_listening || _recording)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: ActionChip(
                  avatar: SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2, color: _recording ? AppColors.danger : context.primary),
                  ),
                  label: AppText(tx(_recording ? 'جاري التسجيل... اضغط لإيقاف التسجيل' : 'كي بيسمعك... اتكلم دلوقتي'), style: const TextStyle(fontSize: 11)),
                  onPressed: _recording ? _toggleRecording : null,
                ),
              ),
            if (_pendingAttachments.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final attachment in _pendingAttachments)
                      Chip(
                        avatar: Icon(
                          attachment.kind == AiAttachmentKind.image ? Icons.image_outlined : attachment.kind == AiAttachmentKind.video ? Icons.video_file_outlined : Icons.attach_file,
                          size: 15,
                        ),
                        label: SizedBox(
                          width: 110,
                          child: AppText(attachment.name, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10.5)),
                        ),
                        deleteIcon: const Icon(Icons.close, size: 14),
                        onDeleted: () => setState(() => _pendingAttachments.remove(attachment)),
                      ),
                  ],
                ),
              ),
            Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              IconButton(
                tooltip: tx('إرفاق ملف أو صورة أو فيديو أو تسجيل'),
                onPressed: _busy ? null : _showAttachmentOptions,
                icon: const Icon(Icons.attach_file, size: 21),
              ),
              IconButton(
                tooltip: _listening ? tx('إيقاف الاستماع') : tx('تحدث إلى كي'),
                onPressed: _busy ? null : _toggleListening,
                color: _listening ? AppColors.danger : null,
                icon: Icon(_listening ? Icons.stop_circle_outlined : Icons.mic_none_outlined, size: 21),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: TextField(
                  controller: _controller,
                  focusNode: _focus,
                  maxLines: 3,
                  minLines: 1,
                  onChanged: (_) => setState(() {}),
                  onSubmitted: (_) => _send(),
                  decoration: InputDecoration(hintText: tx('اكتب سؤالك هنا...')),
                ),
              ),
              const SizedBox(width: 10),
              FilledButton.icon(
                onPressed: _busy || (_controller.text.trim().isEmpty && _pendingAttachments.isEmpty) ? null : () => _send(),
                style: FilledButton.styleFrom(minimumSize: const Size(56, 48), padding: const EdgeInsets.symmetric(horizontal: 12)),
                icon: _busy
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.send_rounded, size: 18),
                label: AppText(tx('إرسال'), style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800)),
              ),
            ]),
          ]),
        ),
      ],
    );
  }

  Widget _bubble(AiChatMessage m) {
    final isUser = m.isUser;
    final color = context.primary;
    final speaking = _speakingId == m.id;
    return AnimatedEnter(
      offsetY: 12,
      child: Align(
        alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.84),
          decoration: BoxDecoration(
            gradient: isUser
                ? LinearGradient(colors: [color, color.withValues(alpha: 0.78)], begin: AlignmentDirectional.topStart, end: AlignmentDirectional.bottomEnd)
                : LinearGradient(colors: [color.withValues(alpha: 0.06), context.surfaceColor], begin: AlignmentDirectional.topStart, end: AlignmentDirectional.bottomEnd),
            borderRadius: BorderRadius.only(
              topRight: Radius.circular(isUser ? 18 : 6),
              topLeft: Radius.circular(isUser ? 6 : 18),
              bottomRight: const Radius.circular(18),
              bottomLeft: const Radius.circular(18),
            ),
            border: isUser ? null : Border.all(color: color.withValues(alpha: 0.12)),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (m.attachments.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [for (final attachment in m.attachments) _messageAttachment(attachment, isUser)],
                ),
              ),
            AppText(m.text, style: TextStyle(fontSize: 13, height: 1.6, color: isUser ? Colors.white : context.onSurfaceColor)),
            const SizedBox(height: 8),
            Row(mainAxisSize: MainAxisSize.min, children: [
              if (!isUser) ...[
                Icon(m.mode != AiMode.local ? Icons.cloud_done_outlined : Icons.smartphone_outlined, size: 11, color: color.withValues(alpha: 0.8)),
                const SizedBox(width: 4),
                InkWell(
                  onTap: () => speaking ? TtsService.instance.stop() : _speak(m.text, m.id),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(color: color.withValues(alpha: speaking ? 0.22 : 0.1), shape: BoxShape.circle),
                    child: Icon(speaking ? Icons.stop : Icons.volume_up_outlined, size: 13, color: color),
                  ),
                ),
                const SizedBox(width: 6),
              ],
              AppText('${m.at.hour.toString().padLeft(2, '0')}:${m.at.minute.toString().padLeft(2, '0')}',
                  style: TextStyle(fontSize: 9.5, color: isUser ? Colors.white70 : context.onSurfaceColor.withValues(alpha: 0.5))),
            ]),
          ]),
        ),
      ),
    );
  }

  Widget _messageAttachment(AiAttachment attachment, bool isUser) {
    final icon = attachment.kind == AiAttachmentKind.image
        ? Icons.image_outlined
        : attachment.kind == AiAttachmentKind.video
            ? Icons.video_file_outlined
            : Icons.insert_drive_file_outlined;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: isUser ? Colors.white.withValues(alpha: 0.14) : context.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (attachment.kind == AiAttachmentKind.image)
          FutureBuilder<Uint8List?>(
            future: MediaStore.bytes(attachment.path),
            builder: (context, snapshot) {
              final bytes = snapshot.data;
              if (bytes == null) return Icon(icon, size: 16, color: isUser ? Colors.white : context.primary);
              return ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Image.memory(bytes, width: 30, height: 30, fit: BoxFit.cover),
              );
            },
          )
        else
          Icon(icon, size: 16, color: isUser ? Colors.white : context.primary),
        const SizedBox(width: 6),
        SizedBox(
          width: 96,
          child: AppText(attachment.name, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 10, color: isUser ? Colors.white70 : context.onSurfaceColor.withValues(alpha: 0.7))),
        ),
      ]),
    );
  }
}

class _TypingIndicator extends StatelessWidget {
  const _TypingIndicator();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: context.surfaceColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Theme.of(context).dividerColor),
          ),
          child: Row(children: [
            const SizedBox(width: 12, height: 12, child: CircularProgressIndicator(strokeWidth: 2)),
            const SizedBox(width: 10),
            AppText(tx('كي بيفكر...'), style: TextStyle(fontSize: 12, color: context.onSurfaceColor.withValues(alpha: 0.6))),
          ]),
        ),
      ]),
    );
  }
}

class _AiSettingsSheet extends ConsumerStatefulWidget {
  const _AiSettingsSheet();

  @override
  ConsumerState<_AiSettingsSheet> createState() => _AiSettingsSheetState();
}

class _AiSettingsSheetState extends ConsumerState<_AiSettingsSheet> {
  late String _provider;
  late final TextEditingController _keyController;
  late final TextEditingController _baseController;
  late final TextEditingController _modelController;
  bool _obscure = true;
  bool _testing = false;
  String? _testError;
  String? _testOk;

  @override
  void initState() {
    super.initState();
    final saved = ref.read(aiProviderProvider);
    _provider = AppConfig.aiProviders.containsKey(saved) ? saved : AppConfig.defaultAiProvider;
    _keyController = TextEditingController(text: ref.read(aiKeyProvider));
    _baseController = TextEditingController(text: ref.read(aiBaseUrlProvider));
    _modelController = TextEditingController(text: ref.read(aiModelProvider));
  }

  @override
  void dispose() {
    _keyController.dispose();
    _baseController.dispose();
    _modelController.dispose();
    super.dispose();
  }

  bool get _isFree => _provider == 'free';
  bool get _isLocal => _provider == 'local';

  void _selectProvider(String next) {
    final preset = AppConfig.aiProviders[next] ?? const <String, String>{};
    setState(() {
      _provider = next;
      _baseController.text = preset['baseUrl'] ?? '';
      final model = preset['model'] ?? '';
      _modelController.text = model.isEmpty ? AppConfig.geminiModel : model;
      _testError = null;
      _testOk = null;
    });
  }

  Future<void> _testConnection() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _testing = true;
      _testError = null;
      _testOk = null;
    });
    final error = await AiService.instance.testConnection(
      provider: _provider,
      apiKey: _keyController.text,
      baseUrl: _baseController.text,
      model: _modelController.text,
    );
    if (!mounted) return;
    setState(() {
      _testing = false;
      _testError = error;
      _testOk = error == null ? 'الاتصال ناجح — المزود جاهز للرد' : null;
    });
  }

  void _save() {
    final messenger = ScaffoldMessenger.of(context);
    setAiProvider(ref, _provider);
    if (!_isFree && !_isLocal) {
      setAiKey(ref, _keyController.text);
    }
    if (!_isLocal) {
      setAiBaseUrl(ref, _baseController.text);
      setAiModel(ref, _modelController.text);
    }
    Navigator.pop(context);
    messenger.showSnackBar(const SnackBar(content: AppText('تم حفظ إعدادات الذكاء الاصطناعي')));
  }

  @override
  Widget build(BuildContext context) {
    final primary = context.primary;
    final needsKey = !_isFree && !_isLocal;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, bottomInset + 20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(color: primary.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(13)),
                child: Icon(Icons.bolt_outlined, color: primary, size: 20),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText('ربط كي بأي ذكاء مجاني', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                    AppText('اختر مزوداً واضغط اختبار الاتصال للتأكد من أنه يعمل', style: TextStyle(fontSize: 10.5, color: AppColors.muted)),
                  ],
                ),
              ),
            ]),
            const SizedBox(height: 14),
            const AppText('المزود', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              key: ValueKey('provider-$_provider'),
              initialValue: _provider,
              isExpanded: true,
              items: [
                for (final entry in AppConfig.aiProviders.entries)
                  DropdownMenuItem(
                    value: entry.key,
                    child: AppText(entry.value['label'] ?? entry.key, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12.5)),
                  ),
              ],
              onChanged: (value) {
                if (value != null) _selectProvider(value);
              },
            ),
            const SizedBox(height: 12),
            if (_isFree) ...[
              const AppText('الموديل المجاني', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                key: ValueKey('free-model-${_baseController.text}'),
                initialValue: AppConfig.freeAiEndpoints.any((e) => e['baseUrl'] == _baseController.text) ? _baseController.text : AppConfig.freeAiEndpoints.first['baseUrl'],
                isExpanded: true,
                items: [
                  for (final endpoint in AppConfig.freeAiEndpoints)
                    DropdownMenuItem(
                      value: endpoint['baseUrl'],
                      child: AppText('${endpoint['label']} · ${endpoint['model']}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12)),
                    ),
                ],
                onChanged: (value) {
                  if (value == null) return;
                  final endpoint = AppConfig.freeAiEndpoints.firstWhere((e) => e['baseUrl'] == value, orElse: () => AppConfig.freeAiEndpoints.first);
                  setState(() {
                    _baseController.text = endpoint['baseUrl'] ?? '';
                    _modelController.text = endpoint['model'] ?? '';
                    _testError = null;
                    _testOk = null;
                  });
                },
              ),
              const SizedBox(height: 10),
              _infoBox(
                context,
                icon: Icons.auto_awesome_outlined,
                color: AppColors.doctor,
                title: 'ذكاء اصطناعي مجاني فوري (بدون مفتاح)',
                body: 'يعمل مباشرة بدون مفتاح API: يجرّب الموديل المختار أولاً ثم يوزّع الطلب على بقية المزودات المجانية بالتوازي، ولا يرجع للرد المحلي إلا عند فشل الجميع.',
              ),
            ]
            else if (_isLocal)
              _infoBox(
                context,
                icon: Icons.smartphone_outlined,
                color: AppColors.muted,
                title: 'وضع محلي بدون إنترنت',
                body: 'المساعد شغال محلياً بدون إنترنت.',
              )
            else ...[
              const AppText('مفتاح API المجاني', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              TextField(
                controller: _keyController,
                obscureText: _obscure,
                decoration: InputDecoration(
                  hintText: tx('الصق المفتاح هنا'),
                  prefixIcon: const Icon(Icons.key_outlined, size: 19),
                  suffixIcon: IconButton(
                    tooltip: _obscure ? tx('إظهار المفتاح') : tx('إخفاء المفتاح'),
                    icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined, size: 19),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
              ),
              if (_provider != 'gemini') ...[
                const SizedBox(height: 12),
                const AppText('رابط الـ API', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                TextField(
                  controller: _baseController,
                  keyboardType: TextInputType.url,
                  decoration: const InputDecoration(hintText: 'https://api.provider.com/v1', prefixIcon: Icon(Icons.link_outlined, size: 19)),
                ),
                const SizedBox(height: 6),
                const AppText('أدخل رابط الـ API واسم الموديل للمزود المخصص', style: TextStyle(fontSize: 10, color: AppColors.muted)),
              ],
              const SizedBox(height: 12),
              const AppText('اسم الموديل', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              TextField(
                controller: _modelController,
                decoration: const InputDecoration(prefixIcon: Icon(Icons.memory_outlined, size: 19)),
              ),
            ],
            if (_testOk != null || _testError != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: (_testOk != null ? AppColors.success : AppColors.danger).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(children: [
                  Icon(
                    _testOk != null ? Icons.check_circle_outline : Icons.error_outline,
                    size: 17,
                    color: _testOk != null ? AppColors.success : AppColors.danger,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: AppText(
                      _testOk ?? _testError!,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: _testOk != null ? AppColors.success : AppColors.danger,
                        height: 1.35,
                      ),
                    ),
                  ),
                ]),
              ),
            ],
            const SizedBox(height: 14),
            Row(children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _testing ? null : _testConnection,
                  icon: _testing
                      ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.wifi_tethering_outlined, size: 17),
                  label: AppText(tx(_testing ? 'جاري اختبار الاتصال...' : 'اختبار الاتصال'), style: const TextStyle(fontSize: 12)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  onPressed: _testing ? null : _save,
                  icon: const Icon(Icons.check_circle_outline, size: 17),
                  label: const AppText('حفظ الإعدادات', style: TextStyle(fontSize: 12)),
                ),
              ),
            ]),
            if (needsKey && !_isFree && !_isLocal) ...[
              const SizedBox(height: 8),
              const AppText(
                'المفتاح يُحفظ محلياً على جهازك فقط ولا يُرسل لأي طرف غير المزود المختار.',
                style: TextStyle(fontSize: 10, color: AppColors.muted, height: 1.4),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _infoBox(BuildContext context, {required IconData icon, required Color color, required String title, required String body}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(icon, size: 17, color: color),
            const SizedBox(width: 8),
            Expanded(child: AppText(title, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: color))),
          ]),
          const SizedBox(height: 6),
          AppText(body, style: TextStyle(fontSize: 10.5, color: context.onSurfaceColor.withValues(alpha: 0.72), height: 1.45)),
        ],
      ),
    );
  }
}


IconData _personaIcon(String id) => switch (id) {
      'doctor' => Icons.school_outlined,
      'study' => Icons.menu_book_outlined,
      'career' => Icons.rocket_launch_outlined,
      'strict' => Icons.search_rounded,
      _ => Icons.auto_awesome_outlined,
    };
