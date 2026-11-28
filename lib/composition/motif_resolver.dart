/// Semantic motif enumeration and multi-tier resolution across observations.
enum ObservationMotif {
  antsTrail,
  umbrella,
  teaCup,
  rainDrops,
  leaf,
  openBook,
  window,
  door,
  key,
  lamp,
  moonStars,
  road,
  busWindow,
  boat,
  clock,
  bird,
  penNib,
  shoes,
  fan,
  chair,
  sunHorizon,
  waves,
  clouds,
  cookingPot,
  phone,
  radio,
  threadSpool,
  mirror,
  camera,
  bag,
  pillow,
  pottery,
  cairn,
  paperNote,
}

/// Tier 1: Specific foreground object tags that identify the scene unambiguously.
const List<(Set<String>, ObservationMotif)> _specificTagMatchers = [
  ({'ants'}, ObservationMotif.antsTrail),
  ({'umbrella'}, ObservationMotif.umbrella),
  ({'shoes', 'footsteps'}, ObservationMotif.shoes),
  ({'fan'}, ObservationMotif.fan),
  ({'key', 'keys', 'lock'}, ObservationMotif.key),
  ({'pen', 'ink', 'pencil', 'eraser', 'handwriting'}, ObservationMotif.penNib),
  ({'clock', 'alarm', 'watch', 'pendulum', 'schedule', 'delay'}, ObservationMotif.clock),
  ({'tea', 'coffee', 'steam', 'glass', 'cup', 'ginger'}, ObservationMotif.teaCup),
  ({'ferry', 'boat', 'oar'}, ObservationMotif.boat),
  ({'bus', 'train', 'auto', 'bicycle', 'cycling', 'station', 'ticket', 'commute', 'railway'}, ObservationMotif.busWindow),
  ({'birds', 'crow', 'sparrow', 'dragonflies'}, ObservationMotif.bird),
  ({'lamp', 'oil_lamp', 'candle', 'power_cut', 'lamps', 'streetlight', 'fire'}, ObservationMotif.lamp),
  ({'moon', 'stars'}, ObservationMotif.moonStars),
  ({'books', 'pages', 'reading', 'diary', 'margin', 'notebook', 'stories'}, ObservationMotif.openBook),
  ({'window', 'windows', 'curtain', 'mist', 'fog'}, ObservationMotif.window),
  ({'door', 'gate', 'threshold', 'veranda', 'doorstep', 'cupboard', 'fridge'}, ObservationMotif.door),
  ({'chair', 'bench', 'desk', 'table'}, ObservationMotif.chair),
  ({'phone', 'call', 'messages'}, ObservationMotif.phone),
  ({'radio', 'song', 'songs', 'music', 'rhythm', 'bell', 'crickets'}, ObservationMotif.radio),
  ({'thread', 'threads', 'needle', 'stitch', 'knots', 'weaving', 'button', 'laundry', 'repair'}, ObservationMotif.threadSpool),
  ({'mirror', 'comb', 'spectacles', 'faces', 'reflection'}, ObservationMotif.mirror),
  ({'camera', 'photo', 'photos', 'album'}, ObservationMotif.camera),
  ({'bag', 'wallet', 'coin', 'shop', 'receipts'}, ObservationMotif.bag),
  ({'pillow', 'bed', 'winter'}, ObservationMotif.pillow),
  ({'pottery', 'craft', 'carpentry', 'brick', 'wood', 'wall', 'mat'}, ObservationMotif.pottery),
  ({'kitchen', 'cooking', 'milk', 'salt', 'pickle', 'jar', 'plate', 'fermentation', 'vessels', 'food', 'mother'}, ObservationMotif.cookingPot),
  ({'paper', 'writing', 'drawing', 'sketch', 'chalk', 'calendar', 'keyboard'}, ObservationMotif.paperNote),
  ({'rain', 'puddles', 'stream', 'moss'}, ObservationMotif.rainDrops),
  ({'sea', 'river', 'rivers', 'water', 'shells', 'well', 'thirst'}, ObservationMotif.waves),
  ({'clouds', 'sky', 'wind', 'breeze', 'terrace'}, ObservationMotif.clouds),
  ({'trees', 'leaves', 'shade', 'roots', 'plant', 'seed', 'seedling', 'bamboo', 'coconut', 'flowers', 'konnapoo', 'lotus', 'grass', 'paddy', 'broom', 'vegetables'}, ObservationMotif.leaf),
  ({'roads', 'walking', 'steps', 'footpath', 'street', 'streets', 'bridge', 'hills', 'mountains', 'journey', 'milestone', 'crossroads', 'neighborhood', 'places', 'distance', 'travel', 'stumble'}, ObservationMotif.road),
];

/// Tier 2: Concrete Malayalam word-start stems inside observation text.
const List<(String, ObservationMotif)> _contentStems = [
  ('ഉറുമ്പ', ObservationMotif.antsTrail),
  ('ചെരിപ്പ', ObservationMotif.shoes),
  ('കുടയ', ObservationMotif.umbrella),
  ('കുട', ObservationMotif.umbrella),
  ('ഫാൻ', ObservationMotif.fan),
  ('ഫാനി', ObservationMotif.fan),
  ('താക്കോൽ', ObservationMotif.key),
  ('ചായ', ObservationMotif.teaCup),
  ('കാപ്പി', ObservationMotif.teaCup),
  ('കപ്പ്', ObservationMotif.teaCup),
  ('പേന', ObservationMotif.penNib),
  ('മഷി', ObservationMotif.penNib),
  ('കടത്തുവള്ള', ObservationMotif.boat),
  ('വള്ളം', ObservationMotif.boat),
  ('സൈക്കിൾ', ObservationMotif.busWindow),
  ('ബസ്', ObservationMotif.busWindow),
  ('ട്രെയിൻ', ObservationMotif.busWindow),
  ('റെയിൽ', ObservationMotif.busWindow),
  ('പക്ഷി', ObservationMotif.bird),
  ('കാക്ക', ObservationMotif.bird),
  ('വിളക്ക്', ObservationMotif.lamp),
  ('നക്ഷത്ര', ObservationMotif.moonStars),
  ('അമ്പിളി', ObservationMotif.moonStars),
  ('പുസ്തക', ObservationMotif.openBook),
  ('ജനാല', ObservationMotif.window),
  ('വാതിൽ', ObservationMotif.door),
  ('അലമാര', ObservationMotif.door),
  ('കസേര', ObservationMotif.chair),
  ('മേശ', ObservationMotif.chair),
  ('ഫോൺ', ObservationMotif.phone),
  ('റേഡിയോ', ObservationMotif.radio),
  ('പാട്ട്', ObservationMotif.radio),
  ('രാഗം', ObservationMotif.radio),
  ('നൂൽ', ObservationMotif.threadSpool),
  ('നൂല', ObservationMotif.threadSpool),
  ('സൂചി', ObservationMotif.threadSpool),
  ('കുരുക്ക', ObservationMotif.threadSpool),
  ('കണ്ണാടി', ObservationMotif.mirror),
  ('കണ്ണട', ObservationMotif.mirror),
  ('ചീപ്പ്', ObservationMotif.mirror),
  ('ഫോട്ടോ', ObservationMotif.camera),
  ('ചിത്ര', ObservationMotif.camera),
  ('സഞ്ചി', ObservationMotif.bag),
  ('ബാഗ്', ObservationMotif.bag),
  ('പോക്കറ്റ്', ObservationMotif.bag),
  ('തലയിണ', ObservationMotif.pillow),
  ('കിടക്ക', ObservationMotif.pillow),
  ('പുതപ്പ', ObservationMotif.pillow),
  ('കുശവ', ObservationMotif.pottery),
  ('മൺകുട', ObservationMotif.pottery),
  ('അടുക്കള', ObservationMotif.cookingPot),
  ('അടുപ്പ', ObservationMotif.cookingPot),
  ('പാത്രം', ObservationMotif.cookingPot),
  ('മഴ', ObservationMotif.rainDrops),
  ('കടൽ', ObservationMotif.waves),
  ('തിരമാല', ObservationMotif.waves),
  ('തിരകൾ', ObservationMotif.waves),
  ('ആറ്', ObservationMotif.waves),
  ('അരുവി', ObservationMotif.waves),
  ('കിണർ', ObservationMotif.waves),
  ('വെള്ളം', ObservationMotif.waves),
  ('മേഘം', ObservationMotif.clouds),
  ('കാറ്റ്', ObservationMotif.clouds),
  ('കാറ്റി', ObservationMotif.clouds),
  ('മരം', ObservationMotif.leaf),
  ('ഇല', ObservationMotif.leaf),
  ('പുല്ല്', ObservationMotif.leaf),
  ('മുള', ObservationMotif.leaf),
  ('വഴി', ObservationMotif.road),
  ('നടപ്പാത', ObservationMotif.road),
  ('കല്ല്', ObservationMotif.cairn),
  ('പാറ', ObservationMotif.cairn),
];

/// Tier 3: Evocative visual metaphors for reflective/mood tags.
const List<(Set<String>, ObservationMotif)> _metaphorTagMatchers = [
  ({'morning', 'dawn', 'sun', 'sunset', 'afternoon', 'dusk', 'sunday', 'tomorrow', 'openness', 'beginning', 'light'}, ObservationMotif.sunHorizon),
  ({'night', 'sleep', 'rest', 'body', 'tiredness', 'cat', 'dog', 'yawn', 'breathing'}, ObservationMotif.pillow),
  ({'evening', 'weather', 'mood', 'passing', 'relief', 'ease', 'guilt', 'change'}, ObservationMotif.clouds),
  ({'patience', 'waiting', 'steadiness', 'effort', 'balance', 'scale', 'weight', 'presence', 'trust', 'habit', 'routine', 'daily', 'ordinary', 'days', 'continuity'}, ObservationMotif.cairn),
  ({'friends', 'friendship', 'family', 'home', 'houses', 'care', 'love', 'warmth', 'empathy', 'greeting', 'laughter', 'smile', 'social', 'conversation'}, ObservationMotif.teaCup),
  ({'listening', 'voice', 'sound'}, ObservationMotif.radio),
  ({'words', 'speech', 'language', 'questions', 'learning', 'experiment', 'failure', 'mistakes', 'notes', 'unfinished', 'memory', 'mind', 'thoughts'}, ObservationMotif.openBook),
  ({'silence', 'quiet', 'solitude', 'unseen', 'wonder'}, ObservationMotif.moonStars),
  ({'perspective', 'reframe', 'clarity', 'intent', 'comparison', 'others'}, ObservationMotif.window),
  ({'growth', 'variety', 'market'}, ObservationMotif.leaf),
  ({'crowd', 'strangers', 'distance', 'step', 'progress', 'action', 'doubt'}, ObservationMotif.road),
];

const Map<String, ObservationMotif> _categoryFallback = {
  'notice': ObservationMotif.window,
  'pause': ObservationMotif.cairn,
  'continue': ObservationMotif.road,
  'perspective': ObservationMotif.sunHorizon,
  'relief': ObservationMotif.clouds,
  'care': ObservationMotif.lamp,
  'wonder': ObservationMotif.moonStars,
  'smile': ObservationMotif.teaCup,
};

final RegExp _tokenSplit = RegExp(r'[\s,."“”‘’!?()\-—\n]+');

/// Resolves an editorial line-drawing motif from an explicit override, concrete
/// [tags], optional Malayalam [content] cues, or [category] metaphor fallback.
/// Returns `null` when completely untagged (`tags.isEmpty` without [explicitMotif]).
ObservationMotif? resolveMotifFor({
  required List<String> tags,
  String? content,
  String? category,
  String? explicitMotif,
}) {
  if (explicitMotif != null && explicitMotif.isNotEmpty) {
    for (final motif in ObservationMotif.values) {
      if (motif.name == explicitMotif) return motif;
    }
  }
  if (tags.isEmpty) return null;

  final tagSet = tags.map((t) => t.trim().toLowerCase()).toSet();
  for (final (keywords, motif) in _specificTagMatchers) {
    if (tagSet.intersection(keywords).isNotEmpty) {
      return motif;
    }
  }

  if (content != null && content.isNotEmpty) {
    final words = content
        .split(_tokenSplit)
        .where((w) => w.isNotEmpty)
        .toList(growable: false);
    for (final (stem, motif) in _contentStems) {
      final exactOnly = stem == 'കുട' || stem == 'ആറ്';
      final hit = exactOnly
          ? words.any((w) => w == stem)
          : words.any((w) => w.startsWith(stem));
      if (hit) return motif;
    }
  }

  for (final (keywords, motif) in _metaphorTagMatchers) {
    if (tagSet.intersection(keywords).isNotEmpty) {
      return motif;
    }
  }

  if (category != null) {
    final mapped = _categoryFallback[category.trim().toLowerCase()];
    if (mapped != null) return mapped;
  }
  return ObservationMotif.cairn;
}
