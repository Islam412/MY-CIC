import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:canadian_institute_app/core/config.dart';
import 'package:canadian_institute_app/core/enums.dart';
import 'package:canadian_institute_app/core/system_tables.dart';
import 'package:canadian_institute_app/data/models.dart';
import 'package:canadian_institute_app/services/ai_service.dart';
import 'package:canadian_institute_app/services/auth_service.dart';
import 'package:canadian_institute_app/state/app_controller.dart';
import 'package:canadian_institute_app/ui/common/table_selector.dart';
import 'package:canadian_institute_app/ui/features/admin_pages.dart';

void main() {
  test('system table catalog has unique routes and covers every role', () {
    final routes = SystemTable.values.map((t) => t.route).toList();
    expect(routes.toSet().length, routes.length);
    for (final table in SystemTable.values) {
      expect(Tables.forPath(table.route), table);
      expect(Tables.parse(table.name), table);
      expect(table.storageTables, isNotEmpty);
      expect(table.label, isNotEmpty);
    }
    expect(Tables.grouped(SystemTableSection.administration), isNotEmpty);
    expect(Tables.defaultsForRole(AppRole.student), contains(SystemTable.grades));
    expect(Tables.defaultsForRole(AppRole.doctor), contains(SystemTable.generator));
    expect(Tables.defaultsForRole(AppRole.admin), containsAll(SystemTable.values));
    expect(Tables.normalizeIds(['grades', 'bogus', 'schedule', 'grades']), ['grades', 'schedule']);
  });

  test('user and permission group persist selected tables through json', () {
    final user = AppUser(
      id: 'u_tables',
      name: 'جدول',
      email: 'tables@ci.edu.eg',
      phone: '',
      role: AppRole.student,
      branch: Branch.zayed,
      department: 'CS',
      joinedAt: DateTime(2026),
      tableIds: const ['schedule', 'grades'],
      tables: const ['grades', 'schedule'],
    );
    final restoredUser = AppUser.fromJson(user.toJson());
    expect(restoredUser.tableIds, ['schedule', 'grades']);
    expect(restoredUser.tables, ['grades', 'schedule']);

    final group = PermissionGroup(
      id: 'pg_tables',
      name: 'جداول',
      permissions: const ['manageTickets'],
      tableIds: const ['emails', 'tickets'],
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
    );
    final restoredGroup = PermissionGroup.fromJson(group.toJson());
    expect(restoredGroup.tableIds, ['emails', 'tickets']);
    expect(PermissionGroup.fromJson(group.toJson()).copyWith(name: 'جديد').tableIds, ['emails', 'tickets']);
  });

  test('admin accounts unlock every table and page', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final ctrl = container.read(appProvider.notifier);
    expect(ctrl.login('admin@ci.edu.eg', AppConfig.demoPasswords[AppRole.admin]!), isNull);
    ctrl.addUser(AppUser(
      id: 'u_admin_tables',
      name: 'إدارة اختبار',
      email: 'admin.tables@ci.edu.eg',
      phone: '',
      role: AppRole.admin,
      branch: Branch.zayed,
      department: 'الإدارة',
      joinedAt: DateTime.now(),
    ));
    final admin = container.read(appProvider).users.firstWhere((u) => u.id == 'u_admin_tables');
    expect(admin.tables.length, SystemTable.values.length);
    for (final table in SystemTable.values) {
      expect(Tables.canOpen(admin, table.route), isTrue, reason: table.route);
    }
    final owner = container.read(appProvider).users.firstWhere((u) => u.email == 'owner@ci.edu.eg');
    expect(Tables.canOpen(owner, '/people'), isTrue);
    expect(Tables.canOpen(owner, '/permissions'), isTrue);
    expect(Tables.canOpen(owner, '/payments'), isTrue);
  });

  test('explicit selected tables limit a role and grant extra modules', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final ctrl = container.read(appProvider.notifier);
    expect(ctrl.login('admin@ci.edu.eg', AppConfig.demoPasswords[AppRole.admin]!), isNull);
    ctrl.addUser(AppUser(
      id: 'u_limited',
      name: 'طالب محدد',
      email: 'limited@ci.edu.eg',
      phone: '',
      role: AppRole.student,
      branch: Branch.zayed,
      department: 'CS',
      joinedAt: DateTime.now(),
      tableIds: const ['dashboard', 'grades', 'tickets'],
    ));
    final limited = container.read(appProvider).users.firstWhere((u) => u.id == 'u_limited');
    expect(limited.tableIds, ['dashboard', 'grades', 'tickets']);
    expect(limited.tables, ['dashboard', 'grades', 'tickets']);
    expect(Tables.canOpen(limited, '/dashboard'), isTrue);
    expect(Tables.canOpen(limited, '/grades'), isTrue);
    expect(Tables.canOpen(limited, '/tickets'), isTrue);
    expect(Tables.canOpen(limited, '/payments'), isFalse);
    expect(Tables.canOpen(limited, '/schedule'), isFalse);
    expect(Tables.canOpen(limited, '/emails'), isFalse);

    expect(
      ctrl.setUserPermissions(
        limited.id,
        groupIds: const [],
        directPermissions: const [],
        deniedPermissions: const [],
        tableIds: const ['schedule', 'grades'],
      ),
      isTrue,
    );
    final edited = container.read(appProvider).users.firstWhere((u) => u.id == 'u_limited');
    expect(edited.tables, ['grades', 'schedule']);
    expect(Tables.canOpen(edited, '/tickets'), isFalse);
    expect(Tables.canOpen(edited, '/schedule'), isTrue);
  });

  test('permission group tables apply to members and user selection extends them', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final ctrl = container.read(appProvider.notifier);
    expect(ctrl.login('admin@ci.edu.eg', AppConfig.demoPasswords[AppRole.admin]!), isNull);
    expect(
      ctrl.savePermissionGroup(PermissionGroup(
        id: 'pg_support',
        name: 'دعم فني',
        description: 'تذاكر وإيميلات',
        permissions: const ['manageTickets', 'sendEmails'],
        tableIds: const ['tickets', 'emails', 'unknown_table'],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      )),
      isTrue,
    );
    final savedGroup = container.read(appProvider).permissionGroups.firstWhere((g) => g.id == 'pg_support');
    expect(savedGroup.tableIds, ['emails', 'tickets']);

    ctrl.addUser(AppUser(
      id: 'u_support',
      name: 'موظف دعم',
      email: 'support@ci.edu.eg',
      phone: '',
      role: AppRole.student,
      branch: Branch.zayed,
      department: 'الدعم',
      joinedAt: DateTime.now(),
      permissionGroupIds: const ['pg_support'],
    ));
    final member = container.read(appProvider).users.firstWhere((u) => u.id == 'u_support');
    expect(member.permissions, containsAll(['manageTickets', 'sendEmails']));
    expect(member.tableIds, isEmpty);
    expect(member.tables, ['emails', 'tickets']);
    expect(Tables.canOpen(member, '/tickets'), isTrue);
    expect(Tables.canOpen(member, '/emails'), isTrue);
    expect(Tables.canOpen(member, '/grades'), isFalse);

    expect(
      ctrl.setUserPermissions(
        member.id,
        groupIds: const ['pg_support'],
        directPermissions: const [],
        deniedPermissions: const [],
        tableIds: const ['grades'],
      ),
      isTrue,
    );
    final extended = container.read(appProvider).users.firstWhere((u) => u.id == 'u_support');
    expect(extended.tables, ['emails', 'grades', 'tickets']);
    expect(Tables.canOpen(extended, '/grades'), isTrue);

    final admin = container.read(appProvider).currentUser!;
    expect(Tables.groupTableIds(admin, container.read(appProvider).permissionGroups), isEmpty);
  });

  test('AI defaults to free provider and falls back locally when key missing', () async {
    expect(AppConfig.defaultAiProvider, 'free');
    expect(AppConfig.aiProviders.keys, containsAll(['free', 'local', 'gemini', 'groq', 'openrouter', 'huggingface', 'custom']));
    expect(AppConfig.freeAiEndpoints, isNotEmpty);
    expect(AppConfig.freeAiEndpoints.first['baseUrl'], startsWith('https://'));

    final missingKey = await AiService.instance.ask('مرحبا', AppRole.student, provider: 'gemini', apiKey: '');
    expect(missingKey.fallback, isTrue);
    expect(missingKey.mode, AiMode.local);
    expect(missingKey.provider, 'gemini');
    expect(missingKey.error, isNotNull);
    expect(missingKey.text, isNotEmpty);

    final localProbe = await AiService.instance.testConnection(provider: 'local', apiKey: '', baseUrl: '', model: '');
    expect(localProbe, isNull);
    final missingProbe = await AiService.instance.testConnection(provider: 'gemini', apiKey: '', baseUrl: '', model: '');
    expect(missingProbe, isNotNull);
  });

  testWidgets('system table selector toggles chips and bulk actions', (tester) async {
    final selected = <String>{'grades'};
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: StatefulBuilder(
          builder: (context, setState) => SingleChildScrollView(
            child: SystemTableSelector(
              selected: selected,
              onChanged: (next) => setState(() {
                selected
                  ..clear()
                  ..addAll(next);
              }),
            ),
          ),
        ),
      ),
    ));
    expect(find.byType(FilterChip), findsWidgets);
    expect(selected, {'grades'});

    final gradesChip = find.widgetWithText(FilterChip, 'الدرجات');
    await tester.ensureVisible(gradesChip);
    await tester.tap(gradesChip);
    await tester.pump();
    expect(selected.contains('grades'), isFalse);

    await tester.tap(gradesChip);
    await tester.pump();
    expect(selected.contains('grades'), isTrue);

    final scheduleChip = find.widgetWithText(FilterChip, 'الجدول الأسبوعي');
    await tester.ensureVisible(scheduleChip);
    await tester.tap(scheduleChip);
    await tester.pump();
    expect(selected.containsAll(['grades', 'schedule']), isTrue);
  });

  testWidgets('admin creates an account with a custom password from PeoplePage', (tester) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(container.read(appProvider.notifier).login('admin@ci.edu.eg', AppConfig.demoPasswords[AppRole.admin]!), isNull);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(home: Scaffold(body: PeoplePage())),
    ));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byIcon(Icons.person_add_alt));
    await tester.pumpAndSettle();
    expect(find.textContaining('إضافة مستخدم جديد'), findsOneWidget);
    expect(find.textContaining('كلمة المرور'), findsWidgets);
    expect(find.textContaining('مجموعات الصلاحيات'), findsWidgets);
    expect(find.textContaining('الجداول والوحدات المسموحة'), findsWidgets);

    final fields = find.byType(TextFormField);
    expect(fields, findsAtLeastNWidgets(6));
    await tester.enterText(fields.at(0), 'طالب واجهة');
    await tester.enterText(fields.at(2), 'ui.created@ci.edu.eg');
    await tester.enterText(fields.at(5), 'UiPass@2026');
    await tester.pump();
    await tester.tap(find.text('إنشاء الحساب'));
    await tester.pumpAndSettle();

    final created = container.read(appProvider).users.firstWhere((u) => u.email == 'ui.created@ci.edu.eg');
    expect(created.name, 'طالب واجهة');
    expect(created.passwordHash, isNotNull);
    expect(created.passwordHash, isNot(contains('UiPass@2026')));
    expect(AuthService.verify(created, 'UiPass@2026'), isTrue);
    expect(created.academicNumber, isNotEmpty);
    expect(created.tables, isNotEmpty);
  });
}
