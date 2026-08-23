/// The fixed output canvases a share card can be composed onto.
///
/// Layouts are always recomputed for the chosen format — never scaled — so
/// every value a style expresses as a fraction of the canvas resolves
/// against these dimensions.
enum ShareCardFormat {
  /// 1080 × 1350 — the canonical feed share.
  portrait4x5(1080, 1350),

  /// 1080 × 1920 — stories and statuses. The extra height goes into the
  /// composition's breathing room, not into bigger type.
  story9x16(1080, 1920);

  const ShareCardFormat(this.width, this.height);

  final double width;
  final double height;

  int get pixelWidth => width.round();
  int get pixelHeight => height.round();
}

extension NormalizedLength on double {
  /// Resolves a normalized fraction (0–1) against a canvas dimension.
  double pxOf(double total) => this * total;
}
