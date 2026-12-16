const _bengaliDigits = '০১২৩৪৫৬৭৮৯';
final _bengaliLetter = RegExp(r'[অ-হৎড়-য়]');
final _latinLetter = RegExp('[A-Za-z]');
final _digit = RegExp('[0-9]');
final _token = RegExp(r'\S+');

/// Bangla sentences from the server or the phone's own assistant with their
/// numbers in Bangla digits ("রাত 1:29" becomes "রাত ১:২৯"), so one sentence never
/// mixes two kinds. Text that is not Bangla is returned as is.
///
/// Numbers that are part of something written in English stay ("500mg",
/// "Test 2"), and so do phone numbers, which people copy and dial.
String withLocalDigits(String text) {
  if (!_bengaliLetter.hasMatch(text) || !_digit.hasMatch(text)) return text;
  var afterEnglish = false;
  return text.replaceAllMapped(_token, (match) {
    final token = match[0] ?? '';
    final english = _latinLetter.hasMatch(token);
    final isPhone =
        _digit.allMatches(token).length >= 9 && !token.contains(RegExp('[/:]'));
    final keep = english || isPhone || (afterEnglish && !token.contains(':'));
    // "Test 2": the number belongs to the English word right before it, unless
    // punctuation ends that word.
    afterEnglish = english && _latinLetter.hasMatch(token[token.length - 1]);
    return keep
        ? token
        : token.replaceAllMapped(
            _digit,
            (d) => _bengaliDigits[int.parse(d[0] ?? '0')],
          );
  });
}
