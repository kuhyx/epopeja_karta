import 'dart:io';

import 'package:epopeja_karta/main.dart' as app;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

/// Fake path_provider backend so [app.main] can boot inside a widget test.
class FakePathProvider extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  @override
  Future<String?> getApplicationSupportPath() async =>
      Directory.systemTemp.createTempSync('epopeja_main_').path;
}

/// Test for the real [app.main] entry point, kept in its own file: calling
/// `runApp` directly (rather than `tester.pumpWidget`) leaves a persistent
/// root binding that isn't torn down between tests, so it must not share a
/// process with any other test group.
void main() {
  testWidgets('main() boots the app without throwing', (tester) async {
    PathProviderPlatform.instance = FakePathProvider();
    await app.main();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(FloatingActionButton), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
