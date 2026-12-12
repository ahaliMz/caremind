import 'package:caremind/core/animations/slide_fade_page_transitions_builder.dart';
import 'package:caremind/core/animations/staggered_reveal.dart';
import 'package:caremind/core/theme/app_motion.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Counts how often its state is created (a remount would create it again).
class _Probe extends StatefulWidget {
  const _Probe();

  static int created = 0;

  @override
  State<_Probe> createState() => _ProbeState();
}

class _ProbeState extends State<_Probe> {
  @override
  void initState() {
    super.initState();
    _Probe.created++;
  }

  @override
  Widget build(BuildContext context) =>
      const Text('probe', textDirection: TextDirection.ltr);
}

double _opacityOf(WidgetTester tester) => tester
    .widget<Opacity>(
      find
          .ancestor(of: find.text('probe'), matching: find.byType(Opacity))
          .first,
    )
    .opacity;

void main() {
  setUp(() => _Probe.created = 0);

  testWidgets(
    'StaggeredReveal shows the final state at once with reduced motion',
    (tester) async {
      await tester.pumpWidget(
        const MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: StaggeredReveal(child: _Probe()),
        ),
      );
      expect(_opacityOf(tester), 1);
    },
  );

  testWidgets(
    'StaggeredReveal animates once and keeps its child state when it ends',
    (tester) async {
      await tester.pumpWidget(
        const MediaQuery(
          data: MediaQueryData(),
          child: StaggeredReveal(child: _Probe()),
        ),
      );
      expect(_opacityOf(tester), lessThan(1));
      // First the stagger wait, then the reveal itself.
      await tester.pump(AppMotion.revealStagger * AppMotion.revealMaxSteps);
      await tester.pump(AppMotion.reveal);
      await tester.pump(AppMotion.reveal);
      expect(_opacityOf(tester), 1);
      expect(_Probe.created, 1);
    },
  );

  testWidgets('StaggeredReveal with animate: false appears at once', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(),
        child: StaggeredReveal(animate: false, child: _Probe()),
      ),
    );
    expect(_opacityOf(tester), 1);
  });

  test('back is shorter than opening', () {
    const builder = SlideFadePageTransitionsBuilder();
    expect(builder.transitionDuration, AppMotion.pageTransition);
    expect(builder.reverseTransitionDuration, AppMotion.pageTransitionReverse);
    expect(
      builder.reverseTransitionDuration < builder.transitionDuration,
      isTrue,
    );
  });
}
