/// The six curated share-card compositions.
///
/// These are not six brands — they are six typographic personalities within
/// one Changayi visual language. Every style shares the same typography,
/// paper system, fitting rules, and footer; they differ only through their
/// [ShareCardSpec] values (margins, rhythm, alignment, tone).
///
/// User-facing names are always Malayalam:
///
/// | Identifier | Display |
/// |---|---|
/// | [shantham] | ശാന്തം — quiet |
/// | [thaal]    | താൾ — page (canonical default) |
/// | [kurippu]  | കുറിപ്പ് — note |
/// | [idavela]  | ഇടവേള — pause |
/// | [ozhukku]  | ഒഴുക്ക് — flow |
/// | [ormma]    | ഓർമ്മ — memory |
enum ShareCardStyle {
  shantham,
  thaal,
  kurippu,
  idavela,
  ozhukku,
  ormma;

  /// The canonical composition, shown first and selected by default.
  static ShareCardStyle get defaultStyle => thaal;

  /// Stable order for pickers and tests: default first, then quietest to
  /// most textured.
  static const List<ShareCardStyle> pickerOrder = [
    thaal,
    shantham,
    kurippu,
    idavela,
    ozhukku,
    ormma,
  ];
}
