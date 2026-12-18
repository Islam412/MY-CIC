import '../core/enums.dart';
import '../data/models.dart';

class StudentAttendanceSummary {
  final int total;
  final int present;
  final int late;
  final int absent;
  final int leave;

  const StudentAttendanceSummary({
    required this.total,
    required this.present,
    required this.late,
    required this.absent,
    required this.leave,
  });

  /// Attended sessions include both on-time and late arrivals.
  double get attendanceRate => total == 0 ? 0 : ((present + late) / total * 100).clamp(0, 100);

  /// Unexcused absence percentage.
  double get absenceRate => total == 0 ? 0 : (absent / total * 100).clamp(0, 100);

  int get attended => present + late;
}

class StudentAttendanceAnalytics {
  const StudentAttendanceAnalytics._();

  static StudentAttendanceSummary summarize(Iterable<StudentAttendance> records) {
    var total = 0;
    var present = 0;
    var late = 0;
    var absent = 0;
    var leave = 0;
    for (final record in records) {
      total++;
      switch (record.status) {
        case AttendanceStatus.present:
          present++;
        case AttendanceStatus.late:
          late++;
        case AttendanceStatus.absent:
          absent++;
        case AttendanceStatus.leave:
          leave++;
      }
    }
    return StudentAttendanceSummary(
      total: total,
      present: present,
      late: late,
      absent: absent,
      leave: leave,
    );
  }
}
