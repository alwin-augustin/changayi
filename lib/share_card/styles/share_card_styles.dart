import '../domain/share_card_style.dart';
import '../domain/share_card_spec.dart';
import 'idavela_style.dart';
import 'kurippu_style.dart';
import 'ormma_style.dart';
import 'ozhukku_style.dart';
import 'shantham_style.dart';
import 'thaal_style.dart';

export '../domain/share_card_spec.dart';

/// The registry of curated compositions. One spec per style; no style may
/// invent its own paper system or footer behavior — personalities differ
/// only through spec values.
ShareCardSpec specFor(ShareCardStyle style) => switch (style) {
      ShareCardStyle.shantham => shanthamSpec,
      ShareCardStyle.thaal => thaalSpec,
      ShareCardStyle.kurippu => kurippuSpec,
      ShareCardStyle.idavela => idavelaSpec,
      ShareCardStyle.ozhukku => ozhukkuSpec,
      ShareCardStyle.ormma => ormmaSpec,
    };
