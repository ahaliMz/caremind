import 'package:caremind/core/widgets/app_bar_title.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

void main() {
  const title = 'Emergency Alerts Center for the whole family';

  Widget app(double scale, {String? subtitle, Widget? trailing}) => MaterialApp(
    // No global clamp on purpose: the title must survive 2.0 itself.
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: TextScaler.linear(scale)),
      child: child!,
    ),
    home: Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: AppBarTitle(title, subtitle: subtitle, trailing: trailing),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.refresh)),
          IconButton(onPressed: () {}, icon: const Icon(Icons.person)),
        ],
      ),
    ),
  );

  testWidgets('a long title is never cut and stays inside the bar', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    for (final size in testSizes) {
      for (final scale in testScales) {
        for (final extras in [false, true]) {
          useTestWindow(tester, size);
          await tester.pumpWidget(
            app(
              scale,
              subtitle: extras ? 'Welcome, Nira' : null,
              trailing: extras ? const Icon(Icons.circle, size: 8) : null,
            ),
          );
          await tester.pumpAndSettle();
          final reason = '$size x$scale extras: $extras';
          expect(tester.takeException(), isNull, reason: reason);

          final paragraph = tester.renderObject<RenderParagraph>(
            find.text(title),
          );
          expect(paragraph.didExceedMaxLines, isFalse, reason: reason);
          expect(paragraph.maxLines, isNull, reason: reason);
          expect(paragraph.softWrap, isTrue, reason: reason);

          final bar = tester.getRect(find.byType(AppBar));
          final shown = tester.getRect(find.text(title));
          expect(
            bar.contains(shown.topLeft),
            isTrue,
            reason: "$reason bar $bar shown $shown",
          );
          expect(shown.bottom, lessThanOrEqualTo(bar.bottom), reason: reason);
        }
      }
    }
  });

  testWidgets('a short title keeps its normal size', (tester) async {
    addTearDown(tester.view.reset);
    useTestWindow(tester, testSizes[1]);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(appBar: AppBar(title: const AppBarTitle('Memory'))),
      ),
    );
    final box = find.byType(FittedBox);
    final scale = tester
        .renderObject<RenderBox>(find.text('Memory'))
        .localToGlobal(Offset.zero);
    expect(box, findsOneWidget);
    expect(scale.dx, greaterThan(0));
    final shown = tester.getSize(find.text('Memory'));
    final laidOut = tester.renderObject<RenderBox>(find.text('Memory')).size;
    expect(shown, laidOut, reason: 'not scaled down');
  });
}
