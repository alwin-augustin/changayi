import 'package:characters/characters.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:changayi/utils/text.dart';

void main() {
  group('truncateGraphemes', () {
    test('returns input unchanged when under limit', () {
      expect(truncateGraphemes('hello', 28), 'hello');
    });

    test('adds ellipsis when over limit', () {
      final input = 'a' * 40;
      final out = truncateGraphemes(input, 28);
      expect(out.endsWith('…'), isTrue);
      expect(out.characters.length, 29); // 28 + the ellipsis grapheme
    });

    test('never slices a Malayalam grapheme cluster', () {
      // Each Malayalam syllable here combines a consonant with vowel marks.
      // UTF-16 substring at byte 4 would slice into the middle of a cluster.
      const input = 'അളിയാ ജനാല കാണുന്നു';
      final out = truncateGraphemes(input, 5);
      // The first 5 graphemes from this string ought to be: അ ളി യാ space ജ
      // (exact decomposition depends on the renderer's clustering — we just
      // assert that what we return parses cleanly back into N graphemes).
      expect(out.endsWith('…'), isTrue);
      // Strip ellipsis and count graphemes — must be exactly 5.
      final stripped = out.substring(0, out.length - 1);
      expect(stripped.characters.length, 5);
    });

    test('respects zero limit', () {
      final out = truncateGraphemes('hello', 0);
      expect(out, '…');
    });
  });
}
