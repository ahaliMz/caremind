const BENGALI_DIGITS = '০১২৩৪৫৬৭৮৯';

/**
 * A Bangla sentence with its numbers in Bangla digits, so one sentence never mixes
 * two kinds. Text that is not Bangla is returned as is; numbers inside something
 * written in English ("500mg", "Test 2") and phone numbers stay. The app has the
 * same rule in core/utils/local_digits.dart.
 */
function withLocalDigits(text) {
  if (typeof text !== 'string' || !/[অ-হৎড়-য়]/.test(text) || !/[0-9]/.test(text)) return text;
  let afterEnglish = false;
  return text.replace(/\S+/g, (token) => {
    const english = /[A-Za-z]/.test(token);
    const isPhone = (token.match(/[0-9]/g) || []).length >= 9 && !/[/:]/.test(token);
    const keep = english || isPhone || (afterEnglish && !token.includes(':'));
    afterEnglish = english && /[A-Za-z]$/.test(token);
    return keep ? token : token.replace(/[0-9]/g, (d) => BENGALI_DIGITS[Number(d)]);
  });
}

module.exports = { withLocalDigits };
