import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:canadian_institute_app/core/enums.dart';
import 'package:canadian_institute_app/services/auth_service.dart';
import 'package:canadian_institute_app/state/app_controller.dart';

void main() {
  test('owner account exists with hashed credentials and can sign in', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final state = container.read(appProvider);
    final owner = state.users.singleWhere((u) => u.email == 'owner@ci.edu.eg');

    expect(owner.role, AppRole.admin);
    expect(owner.passwordSalt, isNotEmpty);
    expect(owner.passwordHash, isNotNull);
    expect(owner.passwordHash, isNot('CIC-Admin@2026'));
    expect(owner.passwordHash!.length, 64);
    expect(AuthService.verify(owner, 'CIC-Admin@2026'), isTrue);
    expect(AuthService.verify(owner, 'wrong-password'), isFalse);

    final controller = container.read(appProvider.notifier);
    expect(controller.login('owner@ci.edu.eg', 'wrong-password'), isNotNull);
    expect(controller.login('owner@ci.edu.eg', 'CIC-Admin@2026'), isNull);
    expect(container.read(appProvider).currentUser?.id, owner.id);
  });
}
