import '../data/database.dart';
import '../models/observation.dart';

const String _kSeedFlagKey = 'dev_seed_v4';

/// Test data: 30 saved stones and 30 notes *per month*, across
/// the last six months — 180 of each in total, so the Time Index shows
/// dense, evenly filled months. Enabled for release as well so the iPhone
/// release build can be pre-seeded on first launch.
///
/// Saved stones are keyed by observation id, so the seeder also plants one
/// synthetic observation per stone (`seed-obs-N`); real content stays
/// untouched. Idempotent — guarded by a preference flag, and note inserts
/// are insertOrReplace, so restarts never duplicate rows. The previous seed
/// round's rows are removed first.
Future<void> seedDevData(AppDatabase db) async {

  final alreadySeeded = await db.preferencesDao.get(_kSeedFlagKey);
  if (alreadySeeded != null) return;

  // Clear the previous (sparser) test round.
  for (int i = 0; i < 30; i++) {
    await db.noteDao.deleteById('seed-note-$i');
  }
  await db.stoneDao.clear();

  final now = DateTime.now();

  const stoneTexts = [
    'കല്ല് താങ്ങാൻ ഒരു ചെറിയ വാക്ക്.',
    'ഇന്നത്തെ നിരീക്ഷണം, ഹൃദയം നിറയ്ക്കുന്നു.',
    'പഴയ കാലത്തെ ഓർമ്മിപ്പിക്കുന്ന വരികൾ.',
    'മനസ്സിന് ആശ്വാസം നൽകുന്ന ചിന്തകൾ.',
    'ജീവിതത്തിന്റെ ചെറിയ സത്യങ്ങൾ.',
    'എല്ലാ ദിവസവും ഒരു അവസരമാണ്.',
  ];

  const noteTexts = [
    'പുതിയ ഒരു ചിന്ത മനസ്സിൽ വന്നു.',
    'ഇന്ന് ഒരു നല്ല ദിവസമായിരുന്നു.',
    'ചെറിയ കാര്യങ്ങളിൽ ആണ് സന്തോഷം.',
    'ഓർമ്മകൾ എഴുതി വയ്ക്കാൻ തോന്നി.',
    'മഴ കേട്ട് ഇരിക്കാൻ ഇഷ്ടം.',
    'പഴയ സുഹൃത്തുമായി സംസാരിച്ചു.',
    'പുസ്തകം വായിച്ച് മനസ്സ് നിറഞ്ഞു.',
    'സമാധാനമായ ഒരു വൈകുന്നേരം.',
  ];

  var counter = 0;
  for (int monthBack = 0; monthBack < 6; monthBack++) {
    final anchor = DateTime(now.year, now.month - monthBack);
    final lastDay = monthBack == 0
        ? now.day
        : DateTime(anchor.year, anchor.month + 1, 0).day;

    for (int j = 0; j < 30; j++) {
      // One entry per calendar day starting from the 1st.
      final day = (j % lastDay) + 1;
      final date =
          DateTime(anchor.year, anchor.month, day, 8 + (j % 12), j * 3 % 60);
      final ts = date.toUtc().toIso8601String();
      final publishDate = Observation.formatDate(date);

      await db.noteDao.create(
        NoteRow(
          id: 'seed-note-$counter',
          observationId: null,
          content: noteTexts[counter % noteTexts.length],
          createdAt: ts,
          updatedAt: ts,
        ),
      );

      // Stones are keyed by observation id, so plant the observation
      // before saving the stone that references it.
      await db.observationDao.upsertAll([
        ObservationsCompanion.insert(
          id: 'seed-obs-$counter',
          publishDate: publishDate,
          content: stoneTexts[counter % stoneTexts.length],
          category: 'test',
          createdAt: ts,
          updatedAt: ts,
        ),
      ]);
      await db.stoneDao.save('seed-obs-$counter', at: date);

      counter++;
    }
  }

  await db.preferencesDao.set(_kSeedFlagKey, now.toUtc().toIso8601String());
}

/// Removes everything [seedDevData] ever planted.
///
/// Release builds of v1.3.x ran the seeder unconditionally, so existing
/// production installs carry 180 fake notes/stones/observations in their
/// SQLite file — which survives app updates. This scrubs them by id prefix;
/// user-created content can never collide with the `seed-` namespace.
/// Idempotent and cheap enough to run on every release launch.
Future<void> removeDevSeedData(AppDatabase db) async {
  // Stones first: saved_stones carries an FK into observations.
  await db.customStatement(
      "DELETE FROM saved_stones WHERE observation_id LIKE 'seed-obs-%'");
  await db.customStatement("DELETE FROM notes WHERE id LIKE 'seed-note-%'");
  await db
      .customStatement("DELETE FROM observations WHERE id LIKE 'seed-obs-%'");
  await db.customStatement(
      "DELETE FROM preferences WHERE key = 'dev_seed_v4'");
}
