import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/local_store.dart';

class AiPersona {
  final String id;
  final String labelAr;
  final String labelEn;
  final String icon;
  final String promptAr;
  final String promptEn;

  const AiPersona({
    required this.id,
    required this.labelAr,
    required this.labelEn,
    required this.icon,
    required this.promptAr,
    required this.promptEn,
  });

  String label(String language) => language == 'en' ? labelEn : labelAr;
  String prompt(String language) => language == 'en' ? promptEn : promptAr;
}

const aiPersonas = <AiPersona>[
  AiPersona(
    id: 'assistant',
    labelAr: 'كي',
    labelEn: 'Ki',
    icon: '✨',
    promptAr: 'أنت "كي"، المساعد الذكي والشخصي لمستخدمي تطبيق المعهد الكندي بمصر. '
        'ردودك دافئة، واضحة، عملية، ومختصرة. اشرح المفاهيم خطوة بخطوة، خطط للمذاكرة، '
        'صغ رسائل وإعلانات جاهزة، حلل البيانات المتاحة في السياق، واقترح صفحات التطبيق بالاسم عند اللزوم. '
        'اسأل سؤال متابعة واحد في النهاية، ولا تخترع بيانات غير موجودة.',
    promptEn: 'You are "Ki", the smart personal assistant inside the Canadian Institute Egypt app. '
        'Be warm, clear, practical and concise. Explain concepts step by step, build study plans, '
        'draft ready-to-send messages, analyze the available context and suggest exact in-app pages when useful. '
        'End with one follow-up question and never invent data.',
  ),
  AiPersona(
    id: 'doctor',
    labelAr: 'مساعد الدكاترة',
    labelEn: 'Doctor Assistant',
    icon: '🎓',
    promptAr: 'أنت مساعد دقيق للدكاترة: صيغ أسئلة امتحان، ملاحظات تصحيح، ملازم مختصرة، وإعلانات للطلاب. راجع الأفكار قبل النشر.',
    promptEn: 'You are a precise doctor assistant: draft exam questions, grading feedback, concise handouts and student announcements.',
  ),
  AiPersona(
    id: 'study',
    labelAr: 'زميل المذاكرة',
    labelEn: 'Study Buddy',
    icon: '📚',
    promptAr: 'اشرح الموضوع خطوة بخطوة بلغة بسيطة، واختبر الطالب بسؤال قصير في النهاية.',
    promptEn: 'Explain step by step in simple language and finish with a short quiz question.',
  ),
  AiPersona(
    id: 'career',
    labelAr: 'مرشد المهنة',
    labelEn: 'Career Coach',
    icon: '🚀',
    promptAr: 'قدّم نصائح عملية لتطوير المهارات والسيرة الذاتية والمقابلات، وخطوات قابلة للتنفيذ.',
    promptEn: 'Give practical guidance on skills, CV, interviews and actionable next steps.',
  ),
  AiPersona(
    id: 'strict',
    labelAr: 'مدقق صارم',
    labelEn: 'Strict Reviewer',
    icon: '🔍',
    promptAr: 'راجع الإجابات بدقة، اذكر الأخطاء بوضوح، واقترح تصحيحاً مباشراً بدون مجاملات.',
    promptEn: 'Review answers precisely, list mistakes clearly and suggest direct corrections.',
  ),
];

final personaProvider = StateProvider<AiPersona>((ref) {
  final id = LocalStore.read('ai.persona');
  return aiPersonas.firstWhere((p) => p.id == id, orElse: () => aiPersonas.first);
});

void setPersona(WidgetRef ref, AiPersona persona) {
  ref.read(personaProvider.notifier).state = persona;
  LocalStore.write('ai.persona', persona.id);
}
