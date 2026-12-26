import 'services/app_state.dart';

/// An achievement shown as a Mergelore item in the Travel pack.
class TravelBadge {
  const TravelBadge({
    required this.id,
    required this.group,
    required this.short,
    required this.name,
    required this.how,
    required this.item,
    required this.target,
    required this.value,
  });

  final String id;
  final String group;
  final String short;
  final String name;
  final String how;
  final String item;
  final int target;
  final int Function(AppState s) value;

  String get image => 'assets/items/$item.webp';

  int current(AppState s) => value(s).clamp(0, target);
  bool reached(AppState s) => value(s) >= target;
  bool earned(AppState s) => s.earned.containsKey(id);

  static int _flips(AppState s, String deck) => s.totalFlips(deck);

  static final all = <TravelBadge>[
    TravelBadge(id: 'hira100', group: 'HIRAGANA', short: '100', name: 'Bronze Ring of Kana', how: 'Flip 100 hiragana',
        item: 'bronze_ring', target: 100, value: (s) => _flips(s, 'hiragana')),
    TravelBadge(id: 'hira500', group: 'HIRAGANA', short: '500', name: 'Silver Ring of Kana', how: 'Flip 500 hiragana',
        item: 'silver_ring', target: 500, value: (s) => _flips(s, 'hiragana')),
    TravelBadge(id: 'hira1000', group: 'HIRAGANA', short: '1,000', name: 'Gold Ring of Kana', how: 'Flip 1,000 hiragana',
        item: 'gold_ring', target: 1000, value: (s) => _flips(s, 'hiragana')),
    TravelBadge(id: 'hiraMaster', group: 'HIRAGANA', short: 'Master', name: 'Circlet of Focus', how: 'Master 46 hiragana cards',
        item: 'circlet_of_focus', target: 46, value: (s) => s.masteredCount('hira-')),
    TravelBadge(id: 'kata100', group: 'KATAKANA', short: '100', name: 'Bronze Shield', how: 'Flip 100 katakana',
        item: 'bronze_shield', target: 100, value: (s) => _flips(s, 'katakana')),
    TravelBadge(id: 'kata500', group: 'KATAKANA', short: '500', name: 'Silver Shield', how: 'Flip 500 katakana',
        item: 'silver_shield', target: 500, value: (s) => _flips(s, 'katakana')),
    TravelBadge(id: 'kata1000', group: 'KATAKANA', short: '1,000', name: 'Gold Shield', how: 'Flip 1,000 katakana',
        item: 'gold_shield', target: 1000, value: (s) => _flips(s, 'katakana')),
    TravelBadge(id: 'kataMaster', group: 'KATAKANA', short: 'Master', name: 'Scholar\u2019s Scroll', how: 'Master 46 katakana cards',
        item: 'scroll', target: 46, value: (s) => s.masteredCount('kata-')),
    TravelBadge(id: 'food100', group: 'READING THE REALM', short: 'Menus', name: 'Honey Cake', how: 'Flip 100 food menu cards',
        item: 'honey_cake', target: 100, value: (s) => _flips(s, 'food_menu') + _flips(s, 'katakana_words')),
    TravelBadge(id: 'real50', group: 'READING THE REALM', short: 'Real', name: 'Adventurer\u2019s Letter', how: 'Read 50 real menu photos',
        item: 'adventurers_letter', target: 50, value: (s) => _flips(s, 'menu_photos')),
    TravelBadge(id: 'quick10', group: 'READING THE REALM', short: 'Quick', name: 'Time Potion', how: 'Finish 10 Quick 5 sessions',
        item: 'time_potion', target: 10, value: (s) => s.quickSessions),
    TravelBadge(id: 'streak7', group: 'ON THE ROAD', short: '7 days', name: 'Torch', how: 'Keep a 7-day streak',
        item: 'torch', target: 7, value: (s) => s.streak),
    TravelBadge(id: 'streak30', group: 'ON THE ROAD', short: '30 days', name: 'Amulet of Vigor', how: 'Keep a 30-day streak',
        item: 'amulet_of_vigor', target: 30, value: (s) => s.streak),
    TravelBadge(id: 'month25', group: 'ON THE ROAD', short: 'Month', name: 'Pilgrim\u2019s Pendant', how: 'Practise on 25 days in one month',
        item: 'pilgrims_pendant', target: 25, value: (s) => s.daysPractisedThisMonth),
  ];

  /// Badges reached but not yet awarded. Marks them earned and returns them.
  static Future<List<TravelBadge>> collectNew() async {
    final s = AppState.instance;
    final fresh = all.where((b) => !b.earned(s) && b.reached(s)).toList();
    if (fresh.isNotEmpty) await s.markEarned(fresh.map((b) => b.id));
    return fresh;
  }
}
