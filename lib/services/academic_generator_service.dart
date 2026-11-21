import '../data/models.dart';
import '../state/app_controller.dart';

class AcademicGeneratorService {
  static String materialOutline(String topic, int sections, String language) {
    final buffer = StringBuffer();
    if (language == 'en') {
      buffer.writeln('Course handout: $topic');
      buffer.writeln('Generated automatically for quick instructor review.');
      for (var i = 1; i <= sections; i++) {
        buffer.writeln('$i. Section ${i.toString().padLeft(2, '0')}: ${_sectionTitle(topic, i, en: true)}');
        buffer.writeln('   • Key concepts and definitions');
        buffer.writeln('   • Practical examples and common mistakes');
        buffer.writeln('   • Short exercise + model answer');
      }
      buffer.writeln('Review note: edit any section before publishing to students.');
    } else {
      buffer.writeln('ملزمة دراسية: $topic');
      buffer.writeln('تم توليدها تلقائياً لمراجعة الدكتور قبل النشر.');
      for (var i = 1; i <= sections; i++) {
        buffer.writeln('$i. الوحدة ${i.toString().padLeft(2, '0')}: ${_sectionTitle(topic, i)}');
        buffer.writeln('   • المفاهيم الأساسية والتعريفات');
        buffer.writeln('   • أمثلة تطبيقية والأخطاء الشائعة');
        buffer.writeln('   • تمرين قصير مع الإجابة النموذجية');
      }
      buffer.writeln('ملاحظة: راجع المحتوى وعدّله قبل نشره للطلاب.');
    }
    return buffer.toString();
  }

  static String _sectionTitle(String topic, int index, {bool en = false}) {
    final topics = en
        ? ['Introduction & foundations', 'Core principles', 'Worked examples', 'Practice & revision', 'Assessment tips']
        : ['المقدمة والأساسيات', 'المبادئ الأساسية', 'أمثلة تطبيقية', 'تمرين ومراجعة', 'نصائح للامتحان'];
    final base = topics[(index - 1) % topics.length];
    return '$base — $topic';
  }

  static List<ExamQuestion> examQuestions(String topic, int count, String level, String language) {
    final questions = <ExamQuestion>[];
    final marks = count <= 0 ? 1.0 : (100 / count).roundToDouble();
    for (var i = 0; i < count; i++) {
      if (i % 3 == 0) {
        questions.add(ExamQuestion(
          id: newId(),
          text: language == 'en'
              ? 'Which statement best describes $topic?'
              : 'أي عبارة تصف $topic بشكل صحيح؟',
          type: 'mcq',
          options: language == 'en'
              ? ['A core concept with practical use', 'An unrelated idea', 'Only memorization', 'None of the above']
              : ['مفهوم أساسي له استخدام عملي', 'فكرة غير مرتبطة', 'حفظ فقط بدون فهم', 'لا شيء مما سبق'],
          correctAnswer: language == 'en' ? 'A core concept with practical use' : 'مفهوم أساسي له استخدام عملي',
          marks: marks,
        ));
      } else if (i % 3 == 1) {
        questions.add(ExamQuestion(
          id: newId(),
          text: language == 'en'
              ? 'True or false: understanding $topic helps solve practical problems.'
              : 'صح أم خطأ: فهم $topic يساعد على حل المسائل التطبيقية.',
          type: 'true_false',
          options: language == 'en' ? ['True', 'False'] : ['صح', 'خطأ'],
          correctAnswer: language == 'en' ? 'True' : 'صح',
          marks: marks,
        ));
      } else {
        questions.add(ExamQuestion(
          id: newId(),
          text: language == 'en'
              ? 'Explain briefly how $topic is applied, and give one example.'
              : 'اشرح باختصار كيف يُطبّق $topic، واذكر مثالاً واحداً.',
          type: 'text',
          options: const [],
          correctAnswer: language == 'en' ? 'Model answer: definition + one practical example.' : 'الإجابة النموذجية: تعريف + مثال عملي.',
          marks: marks,
        ));
      }
    }
    return questions;
  }

  static String feedback(String studentName, double grade, String language) {
    if (language == 'en') {
      final tone = grade >= 85 ? 'Excellent work' : grade >= 60 ? 'Good progress' : 'Keep going';
      return '$tone, $studentName! You scored ${grade.toStringAsFixed(0)}/100. Review the marked questions, then try one similar exercise and send it back for a quick check.';
    }
    final tone = grade >= 85 ? 'أداء ممتاز' : grade >= 60 ? 'تقدم جيد' : 'واصل المحاولة';
    return '$tone يا $studentName! درجتك ${grade.toStringAsFixed(0)}/100. راجع الأسئلة المظللة، ثم جرّب تمريناً مشابهاً وأرسله لمراجعة سريعة.';
  }

  static String announcement(String topic, String language) {
    return language == 'en'
        ? 'Reminder: our next session covers $topic. Please review the handout before class and bring your questions. See you there!'
        : 'تذكير: المحاضرة القادمة عن $topic. راجع الملزمة قبل الحضور واحضر أسئلتك. نراك في الموعد!';
  }
}
