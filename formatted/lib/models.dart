/// One example word on the back of a card, e.g. ねこ / neko / cat.
class Example {
  const Example({required this.word, required this.romaji, required this.meaning, this.meaningZh = ''});

  final String word;
  final String romaji;
  final String meaning;
  final String meaningZh;

  /// Falls back to English until a word has its Chinese meaning.
  String meaningIn(bool zh) => zh && meaningZh.isNotEmpty ? meaningZh : meaning;

  factory Example.fromJson(Map<String, dynamic> j) => Example(
        word: j['word'] as String,
        romaji: j['romaji'] as String,
        meaning: j['meaning'] as String,
        meaningZh: (j['meaning_zh'] as String?) ?? '',
      );
}

/// One flash card, loaded from a deck file in assets/decks/.
class KanaCard {
  const KanaCard({
    required this.id,
    required this.deck,
    required this.front,
    required this.romaji,
    required this.group,
    required this.partner,
    required this.lookAlike,
    required this.note,
    required this.audio,
    required this.examples,
    this.kana = '',
    this.meaning = '',
    this.meaningZh = '',
    this.noteZh = '',
    this.photo = '',
  });

  final String id;
  final String deck;
  final String front;
  final String romaji;
  final String group;
  final String partner;
  final List<String> lookAlike;
  final String note;
  final String? audio;
  final List<Example> examples;

  /// Reading in kana (word decks). Empty for single-kana cards.
  final String kana;

  /// English meaning (word decks). Empty for single-kana cards.
  final String meaning;

  /// Traditional Chinese meaning and note; empty until written.
  final String meaningZh;
  final String noteZh;

  String meaningIn(bool zh) => zh && meaningZh.isNotEmpty ? meaningZh : meaning;
  String noteIn(bool zh) => zh && noteZh.isNotEmpty ? noteZh : note;

  /// Photo of the real writing (assets path), or empty.
  final String photo;

  /// A word or phrase card rather than a single kana.
  bool get isWord => group == 'word';

  /// What the voice should read: the kana reading when there is one.
  String get reading => kana.isNotEmpty ? kana : front;

  factory KanaCard.fromJson(String deck, Map<String, dynamic> j) => KanaCard(
        id: j['id'] as String,
        deck: deck,
        front: j['front'] as String,
        romaji: j['romaji'] as String,
        group: (j['group'] as String?) ?? 'basic',
        partner: (j['partner'] as String?) ?? '',
        lookAlike: ((j['look_alike'] as List?) ?? const []).map((e) => e.toString()).toList(),
        note: (j['note'] as String?) ?? '',
        audio: j['audio'] as String?,
        examples: ((j['examples'] as List?) ?? const [])
            .map((e) => Example.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        kana: (j['kana'] as String?) ?? '',
        meaning: (j['meaning'] as String?) ?? '',
        meaningZh: (j['meaning_zh'] as String?) ?? '',
        noteZh: (j['note_zh'] as String?) ?? '',
        photo: (j['photo'] as String?) ?? '',
      );
}

/// A choice on the home screen: which decks go into the practice session.
class PracticeSet {
  const PracticeSet(this.key, this.titleEn, this.titleZh, this.decks);

  final String key;
  final String titleEn;
  final String titleZh;
  final List<String> decks;

  static const hiragana = PracticeSet('hiragana', 'Hiragana', '平假名', ['hiragana']);
  static const katakana = PracticeSet('katakana', 'Katakana', '片假名', ['katakana']);
  static const both = PracticeSet('hiragana+katakana', 'Hiragana + Katakana', '平假名＋片假名', ['hiragana', 'katakana']);
  static const katakanaWords = PracticeSet('katakana_words', 'Katakana words', '片假名單字', ['katakana_words']);
  static const foodMenu = PracticeSet('food_menu', 'Food menu', '食物菜單', ['food_menu', 'menu_photos']);
  static const realMenus = PracticeSet('menu_photos', 'Real menus', '真實菜單', ['menu_photos']);

  static const all = [hiragana, katakana, both, katakanaWords, foodMenu, realMenus];

  String title(bool zh) => zh ? titleZh : titleEn;

  static PracticeSet? byKey(String? key) {
    for (final s in all) {
      if (s.key == key) return s;
    }
    return null;
  }
}

/// Splits [word] around the first [part] so the card's kana can be highlighted.
/// Returns (before, match, after); match is empty when [part] is not found.
(String, String, String) splitHighlight(String word, String part) {
  final i = part.isEmpty ? -1 : word.indexOf(part);
  if (i < 0) return (word, '', '');
  return (word.substring(0, i), part, word.substring(i + part.length));
}
