import 'package:characters/characters.dart';

/// Truncate by user-perceived characters (grapheme clusters), not UTF-16 code
/// units. Safe for Malayalam, which uses combining marks that would otherwise
/// be sliced mid-cluster by `String.substring`.
String truncateGraphemes(String input, int maxGraphemes,
    {String ellipsis = '…'}) {
  final chars = input.characters;
  if (chars.length <= maxGraphemes) return input;
  return '${chars.take(maxGraphemes).toString()}$ellipsis';
}
