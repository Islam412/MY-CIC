import '../data/models.dart';

class GradeResult {
  final double autoScore;
  final bool needsReview;
  final String feedback;

  const GradeResult({required this.autoScore, required this.needsReview, required this.feedback});
}

class GradingService {
  static GradeResult grade(Exam exam, Map<String, String> answers) {
    double score = 0;
    int objective = 0;
    int correct = 0;
    int essays = 0;

    for (final question in exam.questions) {
      final answer = (answers[question.id] ?? '').trim();
      if (question.type == 'text') {
        essays++;
        continue;
      }
      objective++;
      if (answer.isNotEmpty && _normalize(answer) == _normalize(question.correctAnswer)) {
        correct++;
        score += question.marks;
      }
    }

    final needsReview = essays > 0;
    final buffer = StringBuffer('تصحيح آلي: $correct/$objective سؤال موضوعي صحيح');
    if (essays > 0) {
      buffer.write(' · $essays سؤال مقالي بانتظار مراجعة الدكتور');
    }
    buffer.write(' · الدرجة الآلية ${score.toStringAsFixed(0)}/${exam.totalMarks.toStringAsFixed(0)}');

    return GradeResult(autoScore: score, needsReview: needsReview, feedback: buffer.toString());
  }

  static String _normalize(String value) => value.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
}
