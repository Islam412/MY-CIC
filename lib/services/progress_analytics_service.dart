import 'dart:convert';

import 'package:flutter/material.dart';

import '../data/models.dart';
import '../core/translations.dart';

class ProgressPoint {
  final DateTime date;
  final String label;
  final double exam;
  final double lecture;
  final double quiz;
  final double overall;

  const ProgressPoint({
    required this.date,
    required this.label,
    required this.exam,
    required this.lecture,
    required this.quiz,
    required this.overall,
  });
}

class CourseProgress {
  final String studentId;
  final String courseId;
  final String courseCode;
  final String courseName;
  final double examScore;
  final double quizScore;
  final double lectureScore;
  final double overall;
  final int examCount;
  final int quizCount;
  final int lecturesCompleted;
  final int lecturesTotal;
  final List<ProgressPoint> points;

  const CourseProgress({
    required this.studentId,
    required this.courseId,
    required this.courseCode,
    required this.courseName,
    required this.examScore,
    required this.quizScore,
    required this.lectureScore,
    required this.overall,
    required this.examCount,
    required this.quizCount,
    required this.lecturesCompleted,
    required this.lecturesTotal,
    required this.points,
  });

  String get achievement => ProgressAnalytics.achievementLabel(overall);

  Color get achievementColor => ProgressAnalytics.achievementColor(overall);

  String get lecturesLabel => '$lecturesCompleted/$lecturesTotal';
}

class ProgressAnalytics {
  static CourseProgress build({
    required String studentId,
    required Course course,
    required List<Grade> grades,
    required List<Exam> exams,
    required List<ExamSubmission> submissions,
    required List<QuizResult> quizResults,
    required List<LectureVideo> videos,
    required List<VideoProgress> videoProgress,
  }) {
    final courseGrades = grades.where((g) => g.studentId == studentId && g.courseId == course.id).toList();
    final courseQuizzes = quizResults.where((q) => q.studentId == studentId && q.courseId == course.id).toList();
    final courseVideos = videos.where((v) => v.courseId == course.id).toList();
    final courseWatch = videoProgress.where((p) => p.studentId == studentId && courseVideos.any((v) => v.id == p.videoId)).toList();

    final examScore = _average(courseGrades.map((g) => g.percent));
    final quizScore = _average(courseQuizzes.map((q) => q.percent));
    final lectureScore = _lecturePercent(courseVideos, courseWatch);
    final overall = _weighted(examScore, quizScore, lectureScore, courseGrades.isNotEmpty, courseQuizzes.isNotEmpty, courseVideos.isNotEmpty);

    final points = _timeline(
      grades: courseGrades,
      exams: exams,
      submissions: submissions,
      quizzes: courseQuizzes,
      videos: courseVideos,
      watch: courseWatch,
      studentId: studentId,
      examScore: examScore,
      quizScore: quizScore,
      lectureScore: lectureScore,
      overall: overall,
      hasExam: courseGrades.isNotEmpty,
      hasQuiz: courseQuizzes.isNotEmpty,
      hasLecture: courseVideos.isNotEmpty,
    );

    return CourseProgress(
      studentId: studentId,
      courseId: course.id,
      courseCode: course.code,
      courseName: course.name,
      examScore: examScore,
      quizScore: quizScore,
      lectureScore: lectureScore,
      overall: overall,
      examCount: courseGrades.length,
      quizCount: courseQuizzes.length,
      lecturesCompleted: courseWatch.where((p) => p.completed).length,
      lecturesTotal: courseVideos.length,
      points: points,
    );
  }

  static String achievementLabel(double value) => tx(switch (value) {
        >= 85 => 'متميز',
        >= 70 => 'جيد جداً',
        >= 50 => 'مقبول',
        _ => 'يحتاج متابعة',
      });

  static Color achievementColor(double value) => switch (value) {
        >= 85 => const Color(0xFF1E9E6A),
        >= 70 => const Color(0xFF1D5FA8),
        >= 50 => const Color(0xFFE08A00),
        _ => const Color(0xFFD64550),
      };

  static String qrPayload({
    required CourseProgress progress,
    required String studentName,
    required String academicNumber,
  }) =>
      jsonEncode({
        'type': 'student_course_progress',
        'student': studentName,
        'academicNumber': academicNumber,
        'course': progress.courseCode,
        'courseName': progress.courseName,
        'exams': progress.examScore.round(),
        'quizzes': progress.quizScore.round(),
        'lectures': progress.lectureScore.round(),
        'overall': progress.overall.round(),
        'achievement': progress.achievement,
        'lecturesCompleted': progress.lecturesLabel,
      });

  static double _average(Iterable<double> values) {
    final list = values.toList();
    if (list.isEmpty) return 0;
    return (list.reduce((a, b) => a + b) / list.length).clamp(0, 100);
  }

  static double _weighted(double exam, double quiz, double lecture, bool hasExam, bool hasQuiz, bool hasLecture) {
    var totalWeight = 0.0;
    var sum = 0.0;
    if (hasExam) {
      totalWeight += 0.4;
      sum += exam * 0.4;
    }
    if (hasQuiz) {
      totalWeight += 0.35;
      sum += quiz * 0.35;
    }
    if (hasLecture) {
      totalWeight += 0.25;
      sum += lecture * 0.25;
    }
    return totalWeight == 0 ? 0 : (sum / totalWeight).clamp(0, 100);
  }

  static double _lecturePercent(List<LectureVideo> videos, List<VideoProgress> watch) {
    final total = videos.fold<int>(0, (sum, v) => sum + v.durationSeconds);
    if (total == 0) return 0;
    final covered = watch.fold<int>(0, (sum, p) {
      final video = videos.where((v) => v.id == p.videoId).cast<LectureVideo?>().firstOrNull;
      return sum + (video == null ? 0 : p.coveredSeconds(video.durationSeconds));
    });
    return (covered / total * 100).clamp(0, 100);
  }

  static double _lecturePercentAt(DateTime date, String studentId, List<LectureVideo> videos, List<VideoProgress> watch) {
    final until = watch.where((p) => !p.updatedAt.isAfter(date)).toList();
    return _lecturePercent(videos, until);
  }

  static DateTime _gradeDate(Grade grade, List<Exam> exams, List<ExamSubmission> submissions) {
    final exam = exams.where((e) => e.id == grade.examId).cast<Exam?>().firstOrNull;
    final submission = submissions.where((s) => s.examId == grade.examId && s.studentId == grade.studentId).cast<ExamSubmission?>().firstOrNull;
    return exam?.date ?? submission?.submittedAt ?? grade.joinedAtFallback;
  }

  static List<ProgressPoint> _timeline({
    required List<Grade> grades,
    required List<Exam> exams,
    required List<ExamSubmission> submissions,
    required List<QuizResult> quizzes,
    required List<LectureVideo> videos,
    required List<VideoProgress> watch,
    required String studentId,
    required double examScore,
    required double quizScore,
    required double lectureScore,
    required double overall,
    required bool hasExam,
    required bool hasQuiz,
    required bool hasLecture,
  }) {
    final dates = <DateTime>{
      ...grades.map((g) => _gradeDate(g, exams, submissions)),
      ...quizzes.map((q) => q.date),
      ...watch.map((p) => p.updatedAt),
    };
    if (dates.isEmpty) dates.add(DateTime.now());

    final sorted = dates.toList()..sort();
    final points = sorted.map((date) {
      final examAvg = _average(grades.where((g) => !_gradeDate(g, exams, submissions).isAfter(date)).map((g) => g.percent));
      final quizAvg = _average(quizzes.where((q) => !q.date.isAfter(date)).map((q) => q.percent));
      final lecture = _lecturePercentAt(date, studentId, videos, watch);
      final total = _weighted(examAvg, quizAvg, lecture, hasExam, hasQuiz, hasLecture);
      return ProgressPoint(
        date: date,
        label: '${date.day}/${date.month}',
        exam: examAvg,
        lecture: lecture,
        quiz: quizAvg,
        overall: total,
      );
    }).toList();

    final last = points.last;
    if (last.exam != examScore || last.quiz != quizScore || last.lecture != lectureScore || last.overall != overall) {
      final now = DateTime.now();
      points.add(ProgressPoint(
        date: now,
        label: '${now.day}/${now.month}',
        exam: examScore,
        lecture: lectureScore,
        quiz: quizScore,
        overall: overall,
      ));
    }
    return points;
  }
}

extension _GradeDateFallback on Grade {
  DateTime get joinedAtFallback => DateTime.now();
}
