import 'package:caremind/core/navigation/app_route.dart';
import 'package:caremind/core/navigation/navigator_keys.dart';
import 'package:caremind/core/widgets/app_sheet_content.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/test_app.dart';

void main() {
  const field = Key('field');

  GoRouter router() => GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/sheet',
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const Scaffold(body: SizedBox.expand()),
        routes: [
          appSheetRoute(
            path: 'sheet',
            builder: (_, _) => const AppSheetContent(
              title: 'Form',
              children: [
                // Tall content, so the field is low in the sheet.
                SizedBox(height: 420),
                TextField(key: field),
              ],
            ),
          ),
        ],
      ),
    ],
  );

  testWidgets('a focused field low in a sheet scrolls above the keyboard', (
    tester,
  ) async {
    useTestWindow(tester, const Size(360, 640));
    addTearDown(tester.view.reset);
    await tester.pumpWidget(routerTestApp(router: router()));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(field));
    await tester.pump();
    // The keyboard opens after the field is focused: 300 logical pixels.
    tester.view.viewInsets = const FakeViewPadding(bottom: 900);
    await tester.pumpAndSettle();

    final keyboardTop = 640.0 - 300;
    expect(
      tester.getRect(find.byKey(field)).bottom,
      lessThanOrEqualTo(keyboardTop),
    );
    expect(tester.takeException(), isNull);
  });
}
