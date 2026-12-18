import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../core/ai_persona.dart';
import '../core/config.dart';
import '../core/enums.dart';
import '../core/locale_controller.dart';
import '../data/models.dart';
import 'media_store.dart';

class AiReply {
  final String text;
  final AiMode mode;
  final String? provider;
  final String? error;
  final bool fallback;

  const AiReply({
    required this.text,
    required this.mode,
    this.provider,
    this.error,
    this.fallback = false,
  });
}

class GeminiHttpException implements Exception {
  final int statusCode;

  const GeminiHttpException(this.statusCode);

  @override
  String toString() => 'Gemini $statusCode';
}

class AiService {
  static final AiService instance = AiService._();

  AiService._();

  Future<AiReply> ask(
    String prompt,
    AppRole role, {
    Map<String, String> context = const {},
    AiPersona? persona,
    List<AiChatMessage> history = const [],
    List<AiAttachment> attachments = const [],
    String? apiKey,
    String? model,
    String? provider,
    String? baseUrl,
  }) async {
    final language = appLocale.value.languageCode;
    final key = (apiKey ?? AppConfig.geminiApiKey).trim();
    // When no provider is passed explicitly the assistant stays local; the UI
    // always passes the selected provider (defaults to the keyless free AI).
    final chosen = (provider == null || provider.trim().isEmpty) ? 'local' : provider.trim();
    if (chosen == 'local') {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      return _local(prompt, role, context, language, persona, attachments);
    }
    try {
      final system = _systemPrompt(role, context, language, persona);
      if (chosen == 'free') {
        final text = await _askFree(prompt, language, history, attachments, model, system, preferredBaseUrl: baseUrl);
        return AiReply(text: text, mode: AiMode.online, provider: chosen);
      }
      if (chosen == 'gemini') {
        if (key.isEmpty) {
          return _fallbackLocal(prompt, role, context, language, persona, attachments, chosen, 'أضف مفتاح Gemini من الإعدادات لتشغيل الردود الذكية');
        }
        final text = await _askGemini(prompt, language, history, attachments, key, model, system);
        return AiReply(text: text, mode: AiMode.gemini, provider: chosen);
      }
      final preset = AppConfig.aiProviders[chosen] ?? AppConfig.aiProviders['custom']!;
      final url = (baseUrl ?? '').trim().isEmpty ? (preset['baseUrl'] ?? '') : baseUrl!.trim();
      final selectedModel = (model ?? '').trim().isEmpty ? (preset['model'] ?? '') : model!.trim();
      if (key.isEmpty) {
        return _fallbackLocal(prompt, role, context, language, persona, attachments, chosen, 'أضف مفتاح API من إعدادات كي لتشغيل هذا المزود');
      }
      final text = await _askOpenAiCompatible(prompt, language, history, attachments, key, url, selectedModel, system);
      return AiReply(text: text, mode: AiMode.online, provider: chosen);
    } catch (error) {
      return _fallbackLocal(prompt, role, context, language, persona, attachments, chosen, _friendlyError(error));
    }
  }

  AiReply _fallbackLocal(
    String prompt,
    AppRole role,
    Map<String, String> context,
    String language,
    AiPersona? persona,
    List<AiAttachment> attachments,
    String provider,
    String error,
  ) {
    final local = _local(prompt, role, context, language, persona, attachments);
    return AiReply(
      text: local.text,
      mode: AiMode.local,
      provider: provider,
      error: error,
      fallback: true,
    );
  }

  /// Verifies the configured AI provider by sending a tiny real request.
  /// Returns `null` when the connection works, or a friendly Arabic error.
  Future<String?> testConnection({
    required String provider,
    required String apiKey,
    required String baseUrl,
    required String model,
  }) async {
    final language = appLocale.value.languageCode;
    final probe = language == 'ar' ? 'اكتب كلمة واحدة فقط: تمام' : 'Reply with one word: OK';
    final system = 'You are a connectivity test. Reply with one short word only.';
    try {
      if (provider == 'local') {
        final reply = _local(probe, AppRole.student, const {}, language, null, const []);
        return reply.text.trim().isEmpty ? 'تعذر تشغيل الوضع المحلي' : null;
      }
      final key = apiKey.trim();
      if (provider == 'free') {
        final text = await _askFree(probe, language, const [], const [], model, system, preferredBaseUrl: baseUrl);
        return text.trim().isEmpty ? 'رد فارغ من المزود المجاني' : null;
      }
      if (provider == 'gemini') {
        if (key.isEmpty) return 'أضف مفتاح Gemini أولاً';
        final text = await _askGemini(probe, language, const [], const [], key, model, system);
        return text.trim().isEmpty ? 'رد فارغ من Gemini' : null;
      }
      if (key.isEmpty) return 'أضف مفتاح API أولاً';
      final preset = AppConfig.aiProviders[provider] ?? const {};
      final url = baseUrl.trim().isEmpty ? (preset['baseUrl'] ?? '') : baseUrl.trim();
      final selectedModel = model.trim().isEmpty ? (preset['model'] ?? '') : model.trim();
      if (url.isEmpty) return 'أدخل رابط الـ API';
      if (selectedModel.isEmpty) return 'أدخل اسم الموديل';
      final text = await _askOpenAiCompatible(probe, language, const [], const [], key, url, selectedModel, system);
      return text.trim().isEmpty ? 'رد فارغ من المزود' : null;
    } catch (error) {
      return _friendlyError(error);
    }
  }

  String _friendlyError(Object error) {
    if (error is GeminiHttpException) {
      return switch (error.statusCode) {
        400 => 'طلب غير صالح — راجع اسم الموديل أو الرابط (400)',
        401 || 403 => 'مفتاح API غير صحيح أو غير مصرح (${error.statusCode})',
        404 => 'الموديل أو الرابط غير موجود (404)',
        429 => 'تم تجاوز الحد المجاني مؤقتاً، حاول بعد قليل (429)',
        _ => 'خدمة الذكاء الاصطناعي غير متاحة حالياً (${error.statusCode})',
      };
    }
    if (error is TimeoutException) return 'انتهت مهلة الاتصال بخدمة الذكاء الاصطناعي';
    if (error is SocketException) return 'لا يوجد اتصال بالإنترنت حالياً';
    if (error is FormatException) return 'استجابة غير متوقعة من مزود الذكاء الاصطناعي';
    return 'تعذر الاتصال بالذكاء الاصطناعي، تم استخدام الرد المحلي';
  }

  Future<String> _tryFreeEndpoint(
    Map<String, String> endpoint,
    String prompt,
    String language,
    List<AiChatMessage> history,
    List<AiAttachment> attachments,
    String? preferredModel,
    String system, {
    Duration timeout = const Duration(seconds: 16),
  }) {
    final model = (endpoint['model'] ?? '').trim();
    return _askOpenAiCompatible(
      prompt,
      language,
      history,
      attachments,
      '',
      endpoint['baseUrl'] ?? '',
      model.isEmpty ? (preferredModel ?? 'auto') : model,
      system,
      chatUrl: endpoint['chatUrl'],
      timeout: timeout,
    );
  }

  /// Tries the preferred free endpoint first (if one is configured), then
  /// races the remaining keyless endpoints in parallel so the fastest healthy
  /// provider answers. Falls back to local replies only when all fail.
  Future<String> _askFree(
    String prompt,
    String language,
    List<AiChatMessage> history,
    List<AiAttachment> attachments,
    String? preferredModel,
    String system, {
    String? preferredBaseUrl,
  }) async {
    final preferredBase = (preferredBaseUrl ?? '').trim();
    Map<String, String>? preferred;
    final backups = <Map<String, String>>[];
    for (final endpoint in AppConfig.freeAiEndpoints) {
      if (preferredBase.isNotEmpty && _normalizedBase(endpoint['baseUrl'] ?? '') == _normalizedBase(preferredBase)) {
        preferred ??= endpoint;
      } else {
        backups.add(endpoint);
      }
    }
    if (preferredBase.isNotEmpty && preferred == null) {
      // The user configured a custom free endpoint in the base URL field.
      preferred = {
        'label': 'Custom free endpoint',
        'baseUrl': preferredBase,
        'model': (preferredModel ?? '').trim(),
      };
    }

    Object? lastError;
    if (preferred != null) {
      try {
        return await _tryFreeEndpoint(preferred, prompt, language, history, attachments, preferredModel, system, timeout: const Duration(seconds: 14));
      } catch (error) {
        lastError = error;
      }
    }
    if (backups.isEmpty) {
      throw lastError ?? Exception('No free AI endpoint available');
    }

    final completer = Completer<String>();
    var remaining = backups.length;
    Object? raceError = lastError;
    void finishError(Object error) {
      raceError = error;
      remaining--;
      if (remaining <= 0 && !completer.isCompleted) {
        completer.completeError(raceError ?? Exception('No free AI endpoint available'));
      }
    }

    for (final endpoint in backups) {
      Future<void>.microtask(() async {
        try {
          final text = await _tryFreeEndpoint(endpoint, prompt, language, history, attachments, preferredModel, system, timeout: const Duration(seconds: 18));
          if (!completer.isCompleted && text.trim().isNotEmpty) {
            completer.complete(text);
          } else if (!completer.isCompleted) {
            finishError(Exception('Empty free AI response'));
          }
        } catch (error) {
          if (!completer.isCompleted) finishError(error);
        }
      });
    }
    return completer.future.timeout(
      const Duration(seconds: 22),
      onTimeout: () => throw (raceError ?? TimeoutException('Free AI timeout')),
    );
  }

  String _normalizedBase(String url) => url.trim().replaceAll(RegExp(r'/+$'), '').toLowerCase();

  String _cleanModelText(String text) {
    var cleaned = text
        .replaceAll(RegExp(r'<think>[\s\S]*?</think>', caseSensitive: false), '')
        .replaceAll(RegExp(r'<reasoning>[\s\S]*?</reasoning>', caseSensitive: false), '')
        .trim();
    if (cleaned.isEmpty) cleaned = text.trim();
    return cleaned;
  }

  String _systemPrompt(AppRole role, Map<String, String> context, String language, AiPersona? persona) {
    final contextText = context.entries.map((e) => '${e.key}: ${e.value}').join('\n');
    final system = language == 'en'
        ? 'You are "Ki", a warm, sharp and human-like personal assistant inside the Canadian Institute Egypt app. '
            'You are speaking with: ${role.label}. Address the user by name when you know it. '
            'Answer naturally: short sentences, empathy, a little personality, and one follow-up question at the end. '
            'Explain ideas step by step, draft polished messages when asked, and use the live context only for real facts. '
            'Keep replies short and easy to speak aloud in a calm male voice; avoid symbols, tables and long lists. '
            'Suggest exact in-app page names when helpful. Never say you are an AI model and never invent personal data. '
            'If the user asks for their academic number, reply with the live context value exactly.\n'
            'Live context:\n$contextText'
        : 'أنت "كي"، مساعد شخصي ذكي وودود داخل تطبيق المعهد الكندي بمصر. '
            'بتكلم دلوقتي مع: ${role.label}. خاطب المستخدم باسمه لو عارفه. '
            'رد بشكل طبيعي: جمل قصيرة، دافئة، فيها روح، وسؤال متابعة واحد في الآخر. '
            'اشرح الأفكار خطوة بخطوة، واكتب رسائل جاهزة عندما يُطلب ذلك، واستخدم البيانات الحية في السياق فقط للحقائق المعروفة. '
            'اكتب ردوداً قصيرة سهلة النطق بصوت ذكوري هادئ، بدون رموز أو جداول أو قوائم طويلة. '
            'اقترح أسماء صفحات التطبيق بالظبط عند اللزوم. '
            'ما تقولش إنك نموذج ذكاء اصطناعي وما تخترعش بيانات شخصية. '
            'لو المستخدم سأل عن رقمه الأكاديمي، رد بالقيمة الموجودة في البيانات الحية بالظبط.\n'
            'البيانات الحية:\n$contextText';
    if (persona == null || persona.id == 'assistant') return system;
    return '$system\n\nActive persona: ${persona.label(language)}\n${persona.prompt(language)}';
  }

  AiReply _local(String prompt, AppRole role, Map<String, String> context, String language, AiPersona? persona, List<AiAttachment> attachments) {
    var text = language == 'en'
        ? _localReplyEn(prompt, role, context, attachments)
        : _localReplyAr(prompt, role, context, attachments);
    if (persona != null && persona.id != 'assistant') {
      text = '${persona.icon} ${persona.label(language)}: $text';
    }
    return AiReply(text: _humanize(text, role, context, language), mode: AiMode.local);
  }

  Future<String> _askGemini(
    String prompt,
    String language,
    List<AiChatMessage> history,
    List<AiAttachment> attachments,
    String apiKey,
    String? model,
    String system,
  ) async {
    final recent = history.length > 12 ? history.sublist(history.length - 12) : history;
    final userParts = <Map<String, dynamic>>[{'text': prompt}];
    for (final attachment in attachments) {
      final bytes = await MediaStore.bytes(attachment.path);
      if (bytes == null || bytes.lengthInBytes > 8 * 1024 * 1024) continue;
      userParts.add({
        'inlineData': {
          'mimeType': attachment.mimeType,
          'data': base64Encode(bytes),
        },
      });
    }
    final contents = <Map<String, dynamic>>[
      for (final m in recent)
        if (m.text.trim().isNotEmpty)
          {'role': m.isUser ? 'user' : 'model', 'parts': [{'text': m.text}]},
      {'role': 'user', 'parts': userParts},
    ];
    final models = <String>{model ?? AppConfig.geminiModel, ...AppConfig.geminiModels}.toList();
    Object? lastError;
    for (final model in models) {
      try {
        return await _callGemini(model, system, contents, apiKey);
      } catch (error) {
        lastError = error;
        if (_isFatal(error)) break;
      }
    }
    throw lastError ?? Exception('No Gemini model available');
  }

  Future<String> _callGemini(String model, String system, List<Map<String, dynamic>> contents, String apiKey) async {
    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent?key=$apiKey',
    );
    final response = await http
        .post(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'systemInstruction': {'parts': [{'text': system}]},
            'contents': contents,
            'generationConfig': {
              'temperature': 0.6,
              'topP': 0.95,
              'maxOutputTokens': 700,
              'responseMimeType': 'text/plain',
            },
          }),
        )
        .timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) {
      throw GeminiHttpException(response.statusCode);
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final candidates = data['candidates'] as List<dynamic>? ?? [];
    if (candidates.isEmpty) throw Exception('No candidates');
    final parts = (candidates.first['content'] as Map<String, dynamic>)['parts'] as List<dynamic>? ?? [];
    final text = parts.map((p) => p['text'] ?? '').join().toString().trim();
    final cleaned = _cleanModelText(text);
    if (cleaned.isEmpty) throw Exception('Empty response');
    return cleaned;
  }

  Future<String> _askOpenAiCompatible(
    String prompt,
    String language,
    List<AiChatMessage> history,
    List<AiAttachment> attachments,
    String apiKey,
    String baseUrl,
    String model,
    String system, {
    String? chatUrl,
    Duration timeout = const Duration(seconds: 25),
  }) async {
    final cleanBase = baseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    final cleanModel = model.trim();
    final targetUrl = (chatUrl ?? '').trim().isNotEmpty ? chatUrl!.trim() : (cleanBase.isEmpty ? '' : '$cleanBase/chat/completions');
    if (targetUrl.isEmpty || cleanModel.isEmpty) throw const GeminiHttpException(400);
    final names = attachments.map((a) => a.name).take(5).join(language == 'ar' ? '، ' : ', ');
    final attachmentNote = names.isEmpty
        ? ''
        : language == 'ar'
            ? '\n\nالمرفقات: $names. اشرح أنك استلمتها واطلب وصفاً أو نصاً منها لو احتجت تحليلاً دقيقاً.'
            : '\n\nAttachments: $names. Acknowledge them and ask for text or a description if detailed analysis is needed.';
    final recent = history.length > 12 ? history.sublist(history.length - 12) : history;
    final messages = <Map<String, dynamic>>[
      {'role': 'system', 'content': system},
      for (final m in recent)
        if (m.text.trim().isNotEmpty) {'role': m.isUser ? 'user' : 'assistant', 'content': m.text},
      {'role': 'user', 'content': '$prompt$attachmentNote'},
    ];
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'User-Agent': 'MyCIC/1.7 (Flutter; Canadian Institute Egypt)',
    };
    if (apiKey.trim().isNotEmpty) headers['Authorization'] = 'Bearer ${apiKey.trim()}';
    final response = await http
        .post(
          Uri.parse(targetUrl),
          headers: headers,
          body: jsonEncode({'model': cleanModel, 'messages': messages, 'temperature': 0.6, 'max_tokens': 700}),
        )
        .timeout(timeout);
    if (response.statusCode != 200) throw GeminiHttpException(response.statusCode);
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final choices = data['choices'] as List<dynamic>? ?? [];
    if (choices.isEmpty) throw Exception('No choices');
    final message = choices.first['message'] as Map<String, dynamic>? ?? {};
    final raw = (message['content'] ?? '').toString();
    final text = _cleanModelText(raw);
    if (text.isEmpty) throw Exception('Empty response');
    return text;
  }

  bool _isFatal(Object error) =>
      error is GeminiHttpException && const {400, 401, 403, 429}.contains(error.statusCode);

  String _localReplyAr(String prompt, AppRole role, Map<String, String> context, List<AiAttachment> attachments) {
    final p = prompt.toLowerCase();
    if (attachments.isNotEmpty) {
      final names = attachments.map((a) => a.name).take(3).join('، ');
      return 'استلمت المرفق: $names.\n\n'
          'اكتب لي "لخص المرفق" أو "اشرح المرفق" أو "اصنع منه أسئلة امتحان" وسأجهز لك الرد. '
          'لو حبيت أضيف مفتاح Gemini المجاني من إعدادات كي، هقدر أقرأ المرفق وتحليله بشكل كامل.\n\n'
          'تحب أبدأ بإيه؟';
    }
    if (_has(p, ['مرحبا', 'أهلا', 'هاي', 'hello', 'hi'])) {
      return 'أهلاً! أنا كي، مساعدك هنا في تطبيق المعهد. '
          'اسألني عن مذاكرة، امتحانات، درجات، مدفوعات، ميتنجات، أو حتى اطلب مني أكتب لك إيمال أو إعلان جاهز.';
    }
    if (_has(p, ['من انت', 'مين انت', 'who are you', 'اسمك'])) {
      return 'أنا كي ✨، مساعدك الذكي والشخصي في تطبيق المعهد الكندي. '
          'أقدر أشرح لك المفاهيم، أرتب لك خطة مذاكرة، أجهز أسئلة امتحان، أكتب رسائل وإعلانات، '
          'وأساعدك في أي حاجة تخص المعهد. قولي محتاج إيه؟';
    }
    if (_has(p, ['شكرا', 'thanks', 'thank you'])) {
      return 'العفو! أي حاجة تانية أقدر أساعدك فيها؟';
    }
    if (_has(p, ['رقمي الأكاديمي', 'الرقم الأكاديمي', 'اكاديمي', 'academic number', 'my id'])) {
      final number = context['الرقم الأكاديمي'] ?? '-';
      return 'رقمك الأكاديمي هو $number.\n\nتحب أضيفه في أي رسالة أو إعلان جاهز؟';
    }
    final concept = _explainAr(p);
    if (concept != null) return concept;
    if (_has(p, ['لخص', 'ملخص', 'حالة المعهد', 'summarize', 'summary'])) {
      return _summaryAr(context);
    }
    if (_has(p, ['اكتب', 'صيغ', 'جهز', 'أنشئ', 'اصنع', 'توليد', 'دraft', 'draft', 'create', 'generate', 'إعلان', 'ايميل', 'رسالة'])) {
      return _draftAr(p, context, role);
    }
    if (_has(p, ['ميتنج', 'اجتماع', 'meeting', 'video call', 'zoom', 'jitsi'])) {
      return 'الميتنجات متاحة في شاشة «الميتنجات». الدكاترة يقدروا ينشئوا غرفة، '
          'والطلاب ينضموا مباشرة من التطبيق. لو الدكتور بدأ الميتنج هتلاقي حالة «جارية الآن».\n\n'
          'تحب أذكّرك بمواعيد الميتنجات القادمة؟';
    }
    if (_has(p, ['فيديو', 'محاضرة', 'lecture', 'video', 'مشاهدة'])) {
      return role == AppRole.doctor
          ? 'ارفع المحاضرات من شاشة «المحاضرات»، ومتابعة الطلاب من «تطور الطلاب» هتوريك نسبة مشاهدة كل طالب بالدقيقة.\n\nتحب أجهز لك نص إعلان للطلاب بالفيديو الجديد؟'
          : 'محاضرات الفيديو في شاشة «المحاضرات»، ونسبة المشاهدة بتتحفظ تلقائياً أثناء التشغيل. '
              'ممكن تكمل المشاهدة من نفس النقطة في أي وقت.';
    }
    if (_has(p, ['خبر', 'أخبار', 'إعلان', 'news', 'announcement'])) {
      return 'أخبار المعهد والإعلانات في شاشة «الأخبار»، من الفرعين زايد والتجمع. '
          'الإدارة تقدر تنشر إعلان جديد من نفس الشاشة.';
    }
    if (_has(p, ['امتحان', 'اختبار', 'exam', 'quiz'])) {
      if (role == AppRole.doctor) {
        return 'أقدر أساعدك في تجهيز الامتحان:\n'
            '1) افتح «الامتحانات» وأنشئ اختباراً جديداً.\n'
            '2) أضف الأسئلة وحدد الدرجة لكل سؤال.\n'
            '3) راجع حلول الطلاب من «حلول الطلاب» وارصد الدرجات.\n\n'
            'قولي المادة وعدد الأسئلة وهجهز لك مسودة.';
      }
      return 'للاستعداد للامتحان:\n'
          '1) راجع الملازم من شاشة «الملازم».\n'
          '2) حلّ نماذج الامتحانات في «الامتحانات».\n'
          '3) قسّم الوقت جلسات 25 دقيقة وراحة 5 دقائق.\n\n'
          'تحب أشرح لك أي مفهوم قبل الامتحان؟';
    }
    if (_has(p, ['درجة', 'درجات', 'grade', 'mark', 'معدل'])) {
      return role == AppRole.doctor
          ? 'متابعة درجات الطلاب من «حلول الطلاب» بعد الرصد، وبتظهر تلقائياً في سجل الطالب.\n\nتحب أكتب ملاحظة تصحيح جاهزة؟'
          : 'درجاتك في شاشة «الدرجات» لكل مادة. لو في درجة غير صحيحة افتح تذكرة من «الدعم».\n\nتحب أحسب لك متوسط درجاتك؟';
    }
    if (_has(p, ['مدفوع', 'رسوم', 'دفع', 'فاتورة', 'payment', 'invoice'])) {
      return role == AppRole.finance
          ? 'من «المدفوعات» تشوف المدفوع والمتأخر، وتقدر تضيف فاتورة أو تحدث الحالة.\n\nتحب أكتب تذكير دفع للمتأخرين؟'
          : 'المدفوعات والفواتير في شاشة «المدفوعات»: المبلغ، الموعد، والحالة. '
              'لو في استفسار راسل الفريق المالي من «الإيمالات».';
    }
    if (_has(p, ['جدول', 'محاضرة', 'schedule', 'time'])) {
      return 'الجدول الأسبوعي في شاشة «الجدول» مرتب حسب اليوم والفرع، '
          'والمحاضرات القادمة بتظهر كمان في الصفحة الرئيسية.\n\nتحب ألخص لك جدول اليوم؟';
    }
    if (_has(p, ['تذكرة', 'دعم', 'مشكلة', 'ticket', 'support'])) {
      return 'افتح «الدعم» وأنشئ تذكرة بعنوان واضح ووصف للمشكلة. '
          'الفريق التقني بيتابعها ويحدث حالتها أولاً بأول.';
    }
    if (_has(p, ['ملزم', 'مذكرة', 'مادة', 'material', 'pdf'])) {
      return role == AppRole.doctor
          ? 'ارفع الملزمة من «الملازم» مع تحديد المادة ونوع الملف (PDF / فيديو / ملاحظات).'
          : 'ملازم كل مادة في شاشة «الملازم»، وتقدر تفتحها مباشرة من الهاتف.';
    }
    if (_has(p, ['مذاكرة', 'دراسة', 'تحصيل', 'تطوير', 'study', 'learn', 'خطة'])) {
      return 'خطة سريعة لتحسين التحصيل:\n'
          '1) حدد أضعف مادة من «الدرجات».\n'
          '2) راجع ملازمها 20 دقيقة يومياً.\n'
          '3) اعمل اختبار تجريبي وقلّل الأخطاء.\n'
          '4) اسألني عن أي مفهوم مش واضح وأشرحه خطوة بخطوة.\n\n'
          'قولي أنجح مادة عندك وهبدأ منين؟';
    }
    return switch (role) {
      AppRole.doctor => 'أنا كي، مساعدك الأكاديمي. أقدر أجهز امتحانات، أصيغ ملازم، '
          'أحلل أداء الطلاب، وأكتب إعلانات. جرّب: "اقترح 5 أسئلة عن التطبيع".',
      AppRole.finance => 'أنا كي، أقدر أتابع المتأخرات، أكتب تذكيرات الدفع، وألخص التحصيل. '
          'جرّب: "اكتب إيميل تذكير للطلاب المتأخرين".',
      AppRole.admin || AppRole.technical => 'أنا كي، أقدر أساعدك في المستخدمين، التذاكر، الإعلانات، '
          'والإيمالات الموحدة. قولي إيه اللي محتاج تنفذه؟',
      AppRole.student => 'أنا كي، مساعدك في المذاكرة والامتحانات والدرجات والمدفوعات. '
          'جرّب: "اشرح التطبيع في قاعدة البيانات" أو "رتب لي خطة مذاكرة".',
    };
  }

  String _localReplyEn(String prompt, AppRole role, Map<String, String> context, List<AiAttachment> attachments) {
    final p = prompt.toLowerCase();
    if (attachments.isNotEmpty) {
      final names = attachments.map((a) => a.name).take(3).join(', ');
      return 'I received: $names.\n\n'
          'Ask me to summarize it, explain it, or turn it into quiz questions. '
          'Add a free Gemini key from Ki settings and I can read the full file.\n\n'
          'What should I do first?';
    }
    if (_has(p, ['hello', 'hi', 'hey', 'مرحبا', 'أهلا'])) {
      return 'Hey! I’m Ki, your assistant here at the institute. '
          'Ask me about studying, exams, grades, payments, meetings, or ask me to draft an email or announcement.';
    }
    if (_has(p, ['who are you', 'your name', 'من انت', 'اسمك'])) {
      return 'I’m Ki ✨, your smart personal assistant in the Canadian Institute app. '
          'I can explain concepts, plan your study time, draft exam questions, write messages and help with anything institute-related.';
    }
    if (_has(p, ['thanks', 'thank you', 'شكرا'])) return 'You’re welcome! Anything else I can help with?';
    if (_has(p, ['academic number', 'my id', 'my academic id', 'الرقم الأكاديمي'])) {
      final number = context['الرقم الأكاديمي'] ?? '-';
      return 'Your academic number is $number.\n\nWant me to include it in a message or announcement?';
    }
    final concept = _explainEn(p);
    if (concept != null) return concept;
    if (_has(p, ['summarize', 'summary', 'overview', 'لخص'])) return _summaryEn(context);
    if (_has(p, ['write', 'draft', 'compose', 'create', 'generate', 'announcement', 'email', 'رسالة', 'اكتب'])) return _draftEn(p, context, role);
    if (_has(p, ['meeting', 'video call', 'zoom', 'jitsi', 'ميتنج'])) {
      return 'Meetings live in the Meetings page. Doctors can start a room and students can join right inside the app.';
    }
    if (_has(p, ['lecture', 'video', 'watch', 'محاضرة', 'فيديو'])) {
      return role == AppRole.doctor
          ? 'Upload lectures from Lectures, then check Student Progress to see exactly how many minutes each student watched.'
          : 'Lecture videos are in Lectures. Your watched percentage is saved automatically so you can resume anytime.';
    }
    if (_has(p, ['news', 'announcement', 'خبر', 'أخبار'])) {
      return 'Institute news and announcements are in the News page, covering both Zayed and Tagamo branches.';
    }
    if (_has(p, ['exam', 'quiz', 'امتحان'])) {
      return role == AppRole.doctor
          ? 'Open Exams to create a new exam, add questions and marks, then grade submissions from Submissions. '
              'Tell me the course and question count and I’ll draft a starting set.'
          : 'Review course materials, solve past papers and study in 25-minute blocks. Ask me to explain any tricky concept.';
    }
    if (_has(p, ['grade', 'mark', 'average', 'درجة', 'معدل'])) {
      return role == AppRole.doctor
          ? 'Grades appear in each student’s record after you assign them in Submissions.'
          : 'Your grades are in the Grades page. If something looks wrong, open a ticket from Support.';
    }
    if (_has(p, ['payment', 'invoice', 'fees', 'مدفوع', 'فاتورة'])) {
      return 'Fees and invoices are in Payments with the amount, due date and status. '
          'Contact the finance team from Unified Emails for any question.';
    }
    if (_has(p, ['schedule', 'timetable', 'جدول'])) {
      return 'The weekly schedule is in Schedule, organized by day and branch. Upcoming lectures also appear on Home.';
    }
    if (_has(p, ['ticket', 'support', 'issue', 'تذكرة', 'دعم'])) {
      return 'Open Support and create a ticket with a clear title and description. The technical team will follow up.';
    }
    if (_has(p, ['material', 'pdf', 'ملزم', 'مادة'])) {
      return role == AppRole.doctor
          ? 'Upload materials from Materials with the course and file type (PDF / video / notes).'
          : 'Course materials are in Materials and can be opened directly on your phone.';
    }
    if (_has(p, ['study', 'learn', 'plan', 'مذاكرة', 'خطة'])) {
      return 'Quick study plan:\n1) Find your weakest course in Grades.\n'
          '2) Review its materials 20 minutes daily.\n3) Take a practice quiz.\n4) Ask me to explain anything unclear.';
    }
    return switch (role) {
      AppRole.doctor => 'I’m Ki, your academic assistant. I can prepare exams, draft materials and analyze student performance. Try: "Suggest 5 questions about normalization".',
      AppRole.finance => 'I can track overdue fees, write reminders and summarize collection. Try: "Write a polite payment reminder".',
      AppRole.admin || AppRole.technical => 'I can help with users, tickets, announcements and unified emails. Tell me what you need.',
      AppRole.student => 'I can help with studying, exams, grades and payments. Try: "Explain normalization in databases".',
    };
  }

  String? _explainAr(String p) {
    if (_has(p, ['تطبيع', 'normalization', 'bcnf', '3nf'])) {
      return 'التطبيع (Normalization) في قاعدة البيانات يعني ترتيب الجداول لتقليل التكرار ومنع الأخطاء.\n'
          '1) 1NF: كل خلية فيها قيمة واحدة فقط، مفيش قوائم أو قيم متعددة.\n'
          '2) 2NF: كل عمود غير مفتاح يعتمد على المفتاح كامل.\n'
          '3) 3NF: مفيش اعتماد على عمود غير مفتاح.\n'
          '4) BCNF: كل determinant مرشح مفتاح.\n\n'
          'الفكرة: جدول لكل كيان، وربطهم بالمفاتيح. تحب أمثل لك بمثال عملي؟';
    }
    if (_has(p, ['acid', 'transaction', 'ترانزاكشن'])) {
      return 'خصائص ACID للـ Transaction:\n'
          '• Atomicity: كل العمليات تنجح أو كلها تترجع.\n'
          '• Consistency: البيانات تفضل صحيحة قبل وبعد.\n'
          '• Isolation: كل Transaction منفصل عن غيره.\n'
          '• Durability: النتائج بتتحفظ حتى بعد إعادة التشغيل.\n\n'
          'تحب أشرح لك مثال على الـ rollback؟';
    }
    if (_has(p, ['ospf', 'توجيه', 'routing'])) {
      return 'بروتوكول OSPF بيستخدم خوارزمية Dijkstra لبناء أقصر مسار لكل راوتر.\n'
          '1) كل راوتر يعرف جيرانه (Hello packets).\n'
          '2) يتبادلوا حالة الروابط (LSA).\n'
          '3) كل راوتر يحسب أقصر طريق لكل شبكة.\n\n'
          'ميزته إنه بيتجمع بسرعة وبيستخدم metric اسمه Cost.';
    }
    if (_has(p, ['جدولة', 'scheduling', 'round robin', 'starvation'])) {
      return 'خوارزميات جدولة العمليات:\n'
          '• FCFS: أول واصل يخدم أول، بسيطة بس ممكن تسبب انتظار طويل.\n'
          '• Round Robin: شريحة زمنية ثابتة لكل عملية، عادلة.\n'
          '• Priority: الأهمية أولاً، وممكن تسبب Starvation.\n'
          '• Aging: بيقلل الـ Starvation بزيادة أولوية المنتظر.\n\n'
          'تحب أقارن بينهم في جدول سريع؟';
    }
    if (_has(p, ['4ps', 'تسويق', 'marketing', 'stp'])) {
      return 'نموذج 4Ps في التسويق:\n'
          '• Product: المنتج والقيمة اللي بيقدمها.\n'
          '• Price: السعر المناسب للعميل والسوق.\n'
          '• Place: قنوات التوزيع.\n'
          '• Promotion: الإعلان والترويج.\n\n'
          'أما STP: Segmentation → Targeting → Positioning.';
    }
    if (_has(p, ['sdlc', 'agile', 'waterfall', 'هندسة البرمجيات'])) {
      return 'دورة حياة تطوير البرمجيات (SDLC): تحليل → تصميم → تنفيذ → اختبار → نشر → صيانة.\n'
          '• Waterfall: مراحل متسلسلة وواضحة.\n'
          '• Agile: دورات قصيرة (Sprints) ومرونة في التغيير.\n\n'
          'الاختيار بيعتمد على ثبات المتطلبات وحجم الفريق.';
    }
    return null;
  }

  String? _explainEn(String p) {
    if (_has(p, ['normalization', 'bcnf', '3nf', 'تطبيع'])) {
      return 'Normalization organizes database tables to reduce redundancy and anomalies.\n'
          '1) 1NF: atomic values only.\n2) 2NF: no partial dependency on a composite key.\n'
          '3) 3NF: no dependency on a non-key column.\n4) BCNF: every determinant is a candidate key.\n\n'
          'Want a concrete example with a Students table?';
    }
    if (_has(p, ['acid', 'transaction'])) {
      return 'ACID transactions: Atomicity (all or nothing), Consistency (valid state), '
          'Isolation (no interference) and Durability (saved after a crash).';
    }
    if (_has(p, ['scheduling', 'round robin', 'starvation'])) {
      return 'Scheduling: FCFS is simple but can wait long, Round Robin is fair using time slices, '
          'Priority can starve low jobs, and Aging reduces starvation by raising waiting jobs’ priority.';
    }
    if (_has(p, ['4ps', 'marketing', 'stp'])) {
      return 'The 4Ps are Product, Price, Place and Promotion. STP means Segmentation, Targeting and Positioning.';
    }
    return null;
  }

  String _summaryAr(Map<String, String> context) {
    final buffer = StringBuffer('لمحة سريعة عن المعهد الآن:\n');
    var count = 0;
    for (final entry in context.entries) {
      if (entry.key == 'الاسم' || entry.key == 'الدور' || entry.key == 'الفرع') continue;
      buffer.writeln('• ${entry.key}: ${entry.value}');
      count++;
      if (count == 5) break;
    }
    buffer.writeln('\nده ملخص من البيانات المتاحة داخل التطبيق. تحب أفصل لك جزء معين؟');
    return buffer.toString();
  }

  String _summaryEn(Map<String, String> context) {
    final buffer = StringBuffer('Here’s a quick snapshot of the institute:\n');
    var count = 0;
    for (final entry in context.entries) {
      if (entry.key == 'الاسم' || entry.key == 'الدور' || entry.key == 'الفرع') continue;
      buffer.writeln('• ${entry.key}: ${entry.value}');
      count++;
      if (count == 5) break;
    }
    buffer.writeln('\nWant me to go deeper into any part?');
    return buffer.toString();
  }

  String _draftAr(String prompt, Map<String, String> context, AppRole role) {
    final name = context['الاسم'] ?? 'الطالب';
    if (_has(prompt.toLowerCase(), ['ايميل', 'إيمال', 'ايميل', 'email', 'رسالة', 'تذكير', 'reminder'])) {
      return 'موضوع: تذكير مهذب بالمدفوعات\n\n'
          'عزيزي $name،\n'
          'نود تذكيرك بمراجعة الفواتير المستحقة في أقرب وقت. '
          'يمكنك الاطلاع على التفاصيل من شاشة «المدفوعات» داخل التطبيق، '
          'وفي حالة أي استفسار نحن هنا للمساعدة.\n\n'
          'مع خالص التحيات،\nفريق المعهد الكندي';
    }
    return 'إعلان جديد\n\n'
        'يسر المعهد الكندي دعوتكم للاطلاع على آخر المستجدات عبر شاشة «الأخبار». '
        'تجدون التفاصيل والمواعيد المحدثة للفرعين زايد والتجمع.\n\n'
        'تحب أضيف عنوان ووقت محدد للإعلان؟';
  }

  String _draftEn(String prompt, Map<String, String> context, AppRole role) {
    final name = context['الاسم'] ?? 'student';
    if (_has(prompt.toLowerCase(), ['email', 'reminder', 'message', 'رسالة', 'ايميل'])) {
      return 'Subject: Friendly payment reminder\n\n'
          'Dear $name,\n'
          'This is a gentle reminder to review any outstanding invoices in the Payments page. '
          'All details are available inside the app, and our team is happy to help with any questions.\n\n'
          'Kind regards,\nCanadian Institute Team';
    }
    return 'Announcement\n\n'
        'The Canadian Institute invites you to check the latest updates in the News page, '
        'including dates and details for both Zayed and Tagamo branches.\n\n'
        'Would you like me to add a specific title and time?';
  }

  String _humanize(String base, AppRole role, Map<String, String> context, String language) {
    final name = context['الاسم'] ?? context['Name'];
    final en = language == 'en';
    final greet = en
        ? (name == null || name.isEmpty ? 'Hi! ' : 'Hi $name, ')
        : (name == null || name.isEmpty ? 'أهلاً! ' : 'أهلاً $name، ');
    final follow = en
        ? switch (role) {
            AppRole.student => 'Want me to build you a quick study plan?',
            AppRole.doctor => 'Want me to draft grading feedback for your students?',
            AppRole.admin => 'Want me to summarize what needs your attention today?',
            AppRole.finance => 'Want me to write a polite reminder for overdue students?',
            AppRole.technical => 'Want me to draft a reply to the latest ticket?',
          }
        : switch (role) {
            AppRole.student => 'تحب أرتب لك خطة مذاكرة سريعة؟',
            AppRole.doctor => 'تحب أكتب لك ملاحظة تصحيح جاهزة؟',
            AppRole.admin => 'تحب ألخص لك أهم حاجة محتاج انتباهك النهاردة؟',
            AppRole.finance => 'تحب أكتب تذكير مهذب للطلاب المتأخرين؟',
            AppRole.technical => 'تحب أصيغ رد على أحدث تذكرة؟',
          };
    return '$greet$base\n\n$follow';
  }

  bool _has(String text, List<String> words) => words.any(text.contains);
}
