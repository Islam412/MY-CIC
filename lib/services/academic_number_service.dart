import '../core/enums.dart';
import '../data/models.dart';

class AcademicNumberService {
  const AcademicNumberService._();

  static AppUser lock(AppUser user, Set<String> used) {
    final desired = user.role == AppRole.student
        ? (user.studentCode?.trim().isNotEmpty ?? false ? user.studentCode!.trim() : _nextStudentNumber(used))
        : (user.academicNumber?.trim().isNotEmpty ?? false ? user.academicNumber!.trim() : 'CI-${user.role.code}-${user.id}');
    final number = _unique(desired, used);
    final code = user.role == AppRole.student ? number : user.studentCode;
    return user.copyWith(
      studentCode: code,
      academicNumber: number,
      academicNumberSeal: AppUser.academicSeal(user.id, number),
    );
  }

  static List<AppUser> lockAll(Iterable<AppUser> users) {
    final used = <String>{};
    return users.map((user) {
      final locked = lock(user, used);
      used.add(locked.academicNumber!);
      return locked;
    }).toList();
  }

  static Set<String> numbers(Iterable<AppUser> users) =>
      users.map((user) => user.academicNumber?.trim()).whereType<String>().where((value) => value.isNotEmpty).toSet();

  static String _nextStudentNumber(Set<String> used) {
    final year = DateTime.now().year;
    var index = 1;
    while (true) {
      final candidate = 'CI-$year-${index.toString().padLeft(4, '0')}';
      if (!used.contains(candidate)) return candidate;
      index++;
    }
  }

  static String _unique(String desired, Set<String> used) {
    if (!used.contains(desired)) return desired;
    final match = RegExp(r'^CI-(\d{4})-(\d{4})$').firstMatch(desired);
    if (match != null) {
      final year = match.group(1)!;
      var index = int.parse(match.group(2)!) + 1;
      while (true) {
        final candidate = 'CI-$year-${index.toString().padLeft(4, '0')}';
        if (!used.contains(candidate)) return candidate;
        index++;
      }
    }
    var suffix = 2;
    while (used.contains('$desired-$suffix')) {
      suffix++;
    }
    return '$desired-$suffix';
  }
}
