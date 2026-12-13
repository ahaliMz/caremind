import 'package:flutter/material.dart';

import '../theme/app_motion.dart';

/// A summary figure that counts up (CLAUDE.md 9D-B.5): the first number in
/// [text] counts from 0 on first appearance, and from the old value when it
/// changes. Prefix, suffix, decimals, thousands separators and Bangla digits
/// are kept ("৮৬%", "1,250.50", "12 jobs"). Text without a number shows as is.
class CountUpText extends StatefulWidget {
  const CountUpText(
    this.text, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
  });

  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;

  @override
  State<CountUpText> createState() => _CountUpTextState();
}

/// The parts of a text around its first number (also used by tests).
class CountUpParts {
  const CountUpParts({
    required this.prefix,
    required this.value,
    required this.suffix,
    required this.decimals,
    required this.grouped,
    required this.bangla,
  });

  final String prefix;
  final double value;
  final String suffix;
  final int decimals;
  final bool grouped;
  final bool bangla;

  static const _bnDigits = '০১২৩৪৫৬৭৮৯';
  static final _number = RegExp(r'[0-9০-৯][0-9০-৯,]*(?:\.[0-9০-৯]+)?');

  static String _toLatin(String s) => s.replaceAllMapped(
    RegExp('[০-৯]'),
    (m) => '${_bnDigits.indexOf(m[0] ?? '')}',
  );

  static String _toBangla(String s) => s.replaceAllMapped(
    RegExp('[0-9]'),
    (m) => _bnDigits[int.parse(m[0] ?? '0')],
  );

  /// Null when [text] has no number.
  static CountUpParts? parse(String text) {
    final match = _number.firstMatch(text);
    if (match == null) return null;
    final raw = match[0] ?? '';
    final latin = _toLatin(raw);
    final value = double.tryParse(latin.replaceAll(',', ''));
    if (value == null) return null;
    final dot = latin.indexOf('.');
    return CountUpParts(
      prefix: text.substring(0, match.start),
      value: value,
      suffix: text.substring(match.end),
      decimals: dot < 0 ? 0 : latin.length - dot - 1,
      grouped: latin.contains(','),
      bangla: latin != raw,
    );
  }

  /// [at] written the way the original number was written.
  String format(double at) {
    final fixed = at.toStringAsFixed(decimals);
    final parts = fixed.split('.');
    var whole = parts.first;
    if (grouped) {
      whole = whole.replaceAllMapped(
        RegExp(r'\B(?=(\d{3})+(?!\d))'),
        (_) => ',',
      );
    }
    final number = parts.length > 1 ? '$whole.${parts[1]}' : whole;
    return '$prefix${bangla ? _toBangla(number) : number}$suffix';
  }
}

class _CountUpTextState extends State<CountUpText>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.countUp,
  );
  late final CurvedAnimation _curved = CurvedAnimation(
    parent: _controller,
    curve: AppMotion.curve,
  );
  CountUpParts? _parts;
  double _from = 0;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _parts = CountUpParts.parse(widget.text);
  }

  bool get _reduceMotion =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (_reduceMotion || _parts == null) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(CountUpText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text == widget.text) return;
    final old = _parts;
    final next = CountUpParts.parse(widget.text);
    // Count on from what is on screen now.
    _from = old == null ? 0 : _from + (old.value - _from) * _curved.value;
    _parts = next;
    if (next == null || _reduceMotion || next.value == _from) {
      _controller.value = 1;
    } else {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _curved.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Same tree at every value (9D-C.2); screen readers hear the final text.
    return Semantics(
      label: widget.text,
      excludeSemantics: true,
      child: AnimatedBuilder(
        animation: _curved,
        builder: (context, _) {
          final parts = _parts;
          final shown = parts == null
              ? widget.text
              : parts.format(_from + (parts.value - _from) * _curved.value);
          return Text(
            shown,
            style: widget.style,
            textAlign: widget.textAlign,
            maxLines: widget.maxLines,
          );
        },
      ),
    );
  }
}
