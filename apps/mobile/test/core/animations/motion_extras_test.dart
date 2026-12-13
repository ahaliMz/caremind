import 'package:caremind/core/animations/count_up_text.dart';
import 'package:caremind/core/animations/staggered_reveal.dart';
import 'package:caremind/core/animations/state_switcher.dart';
import 'package:caremind/core/theme/app_motion.dart';
import 'package:flutter/material.dart';
import 'package:caremind/core/widgets/app_skeleton.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skeletonizer/skeletonizer.dart';

class _Probe extends StatefulWidget {
  const _Probe(this.label);

  final String label;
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
  Widget build(BuildContext context) => Text(widget.label);
}

Widget _app(Widget child, {bool reduceMotion = false}) => MaterialApp(
  home: MediaQuery(
    data: MediaQueryData(disableAnimations: reduceMotion),
    child: Scaffold(body: child),
  ),
);

String _shown(WidgetTester tester) =>
    tester.widget<Text>(find.byType(Text)).data ?? '';

void main() {
  setUp(() => _Probe.created = 0);

  group('CountUpText', () {
    test('numbers keep their prefix, suffix, decimals and digits', () {
      final money = CountUpParts.parse(r'$1,250.50 due');
      expect(money?.format(1250.5), r'$1,250.50 due');
      expect(money?.format(0), r'$0.00 due');
      final bn = CountUpParts.parse('৮৬%');
      expect(bn?.value, 86);
      expect(bn?.format(43), '৪৩%');
      expect(CountUpParts.parse('12 jobs')?.format(3), '3 jobs');
      expect(CountUpParts.parse('no number'), isNull);
    });

    testWidgets('reduced motion shows the final number at once', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(const CountUpText('86%'), reduceMotion: true),
      );
      expect(_shown(tester), '86%');
    });

    testWidgets('counts up once, then from the old value', (tester) async {
      await tester.pumpWidget(_app(const CountUpText('100')));
      await tester.pump(AppMotion.countUp ~/ 4);
      final early = int.parse(_shown(tester));
      expect(early, inExclusiveRange(0, 100));
      await tester.pumpAndSettle();
      expect(_shown(tester), '100');

      await tester.pumpWidget(_app(const CountUpText('200')));
      await tester.pump(AppMotion.countUp ~/ 4);
      expect(int.parse(_shown(tester)), greaterThanOrEqualTo(100));
      await tester.pumpAndSettle();
      expect(_shown(tester), '200');
    });

    testWidgets('text without a number is shown as it is', (tester) async {
      await tester.pumpWidget(_app(const CountUpText('none')));
      expect(_shown(tester), 'none');
    });
  });

  group('AppStateSwitcher', () {
    testWidgets('a rebuild in the same state keeps the child', (tester) async {
      await tester.pumpWidget(
        _app(const AppStateSwitcher(state: 'content', child: _Probe('a'))),
      );
      await tester.pumpAndSettle();
      await tester.pumpWidget(
        _app(const AppStateSwitcher(state: 'content', child: _Probe('b'))),
      );
      await tester.pumpAndSettle();
      expect(_Probe.created, 1);
      expect(find.text('b'), findsOneWidget);
    });

    testWidgets('a new state cross-fades, at once with reduced motion', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          const AppStateSwitcher(state: 'loading', child: Text('skeleton')),
          reduceMotion: true,
        ),
      );
      await tester.pumpWidget(
        _app(
          const AppStateSwitcher(state: 'content', child: Text('content')),
          reduceMotion: true,
        ),
      );
      await tester.pump();
      expect(find.text('skeleton'), findsNothing);
      expect(find.text('content'), findsOneWidget);
    });
  });

  group('StaggeredReveal in a RevealScope', () {
    testWidgets('rows mounted after the first frame appear at once', (
      tester,
    ) async {
      var rows = 1;
      late StateSetter grow;
      await tester.pumpWidget(
        _app(
          RevealScope(
            child: StatefulBuilder(
              builder: (context, setState) {
                grow = setState;
                return Column(
                  children: [
                    for (var i = 0; i < rows; i++)
                      StaggeredReveal(child: Text('row $i')),
                  ],
                );
              },
            ),
          ),
        ),
      );
      double opacity(String text) => tester
          .widget<Opacity>(
            find
                .ancestor(of: find.text(text), matching: find.byType(Opacity))
                .first,
          )
          .opacity;
      expect(opacity('row 0'), lessThan(1));
      await tester.pumpAndSettle();
      grow(() => rows = 2);
      await tester.pump();
      expect(opacity('row 1'), 1);
    });

    test('wrapAll leaves spacing and flex children alone', () {
      final wrapped = StaggeredReveal.wrapAll(const [
        Text('a'),
        SizedBox(height: 8),
        Expanded(child: Text('b')),
        Divider(),
      ]);
      expect(wrapped[0], isA<StaggeredReveal>());
      expect(wrapped[1], isA<SizedBox>());
      expect(wrapped[2], isA<Expanded>());
      expect(wrapped[3], isA<Divider>());
    });
  });

  testWidgets('AppSizeReveal does not animate with reduced motion', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(const AppSizeReveal(child: Text('x')), reduceMotion: true),
    );
    expect(
      tester.widget<AnimatedSize>(find.byType(AnimatedSize)).duration,
      Duration.zero,
    );
  });

  testWidgets('skeletons stand still and stay hidden from screen readers '
      'when animations are off', (tester) async {
    for (final skeleton in const [
      AppSkeleton(child: Text('xxxx')),
      AppFormSkeleton(),
      AppBoxSkeleton(aspectRatio: 1),
    ]) {
      await tester.pumpWidget(_app(skeleton, reduceMotion: true));
      final s = tester.widget<Skeletonizer>(
        find.byWidgetPredicate((w) => w is Skeletonizer),
      );
      expect(s.effect, isA<SolidColorEffect>());
      expect(find.bySemanticsLabel('xxxx'), findsNothing);
    }
  });
}
