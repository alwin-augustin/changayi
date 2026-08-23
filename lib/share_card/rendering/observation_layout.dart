/// The observation parsed into its editorial structure.
///
/// Malayalam line breaks are editorial data: a `\n` is how the writer broke
/// a line, and a blank line (`\n\n`) is a deliberate pause. This model keeps
/// both intact — groups are atomic layout units, never reflowed together,
/// never merged, never dropped.
class EditorialGroup {
  /// Lines exactly as written (whitespace-trimmed). Rendered one per line,
  /// wrapping only when a single line exceeds the column width.
  final List<String> lines;

  const EditorialGroup(this.lines);

  int get lineCount => lines.length;

  /// Full text with original intra-group breaks preserved — what gets
  /// measured and painted.
  String get text => lines.join('\n');

  bool get isEmpty => lines.isEmpty;
}

class EditorialLayout {
  final List<EditorialGroup> groups;

  /// True when the first group is the letter's salutation ("ചങ്ങായി,"), so
  /// the composition can give it its breathing without turning it into a
  /// heading. Observations that open differently are rendered as-is; the
  /// renderer never invents a greeting.
  final bool opensWithGreeting;

  const EditorialLayout({
    required this.groups,
    required this.opensWithGreeting,
  });

  /// Parses [content] preserving every editorial break.
  ///
  /// Two or more consecutive newlines form group boundaries; single newlines
  /// stay inside their group. Blank lines collapse into the boundary itself
  /// (two boundaries never stack), but no boundary is ever lost.
  factory EditorialLayout.parse(String content) {
    final rawGroups = content.split(RegExp(r'\n[ \t]*\n+'));

    final groups = <EditorialGroup>[];
    for (final raw in rawGroups) {
      final lines = raw
          .split('\n')
          .map((l) => l.trim())
          .where((l) => l.isNotEmpty)
          .toList(growable: false);
      if (lines.isEmpty) continue;
      groups.add(EditorialGroup(lines));
    }

    final greetingPrefix = 'ചങ്ങായി';
    final opensWithGreeting = groups.isNotEmpty &&
        groups.first.lineCount == 1 &&
        (groups.first.lines.first == '$greetingPrefix,' ||
            groups.first.lines.first == greetingPrefix);

    return EditorialLayout(
      groups: groups,
      opensWithGreeting: opensWithGreeting,
    );
  }

  bool get isEmpty => groups.isEmpty;

  /// Total written characters excluding whitespace — the content-length
  /// signal the fitter classifies bands against.
  int get writtenLength {
    var count = 0;
    for (final g in groups) {
      for (final line in g.lines) {
        count += line.replaceAll(RegExp(r'\s'), '').length;
      }
    }
    return count;
  }
}
