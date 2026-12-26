import 'package:flutter/widgets.dart';

import 'services/app_state.dart';
import 'strings.dart';

/// Text in both interface languages: (English, 繁體中文).
typedef Bilingual = (String, String);

extension BilingualText on Bilingual {
  String of(BuildContext context) => context.tr($1, $2);
}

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
  final Bilingual group;
  final Bilingual short;
  final Bilingual name;
  final Bilingual how;
  final String item;
  final int target;
  final int Function(AppState s) value;

  String get image => 'assets/items/$item.webp';

  int current(AppState s) => value(s).clamp(0, target);
  bool reached(AppState s) => value(s) >= target;
  bool earned(AppState s) => s.earned.containsKey(id);

  static int _flips(AppState s, String deck) => s.totalFlips(deck);

  static final all = <TravelBadge>[
    TravelBadge(id: 'hira100', group: ('HIRAGANA', '平假名'), short: ('100', '100'),
        name: ('Bronze Ring of Kana', '青銅假名戒指'), how: ('Flip 100 hiragana', '翻 100 張平假名'),
        item: 'bronze_ring', target: 100, value: (s) => _flips(s, 'hiragana')),
    TravelBadge(id: 'hira500', group: ('HIRAGANA', '平假名'), short: ('500', '500'),
        name: ('Silver Ring of Kana', '白銀假名戒指'), how: ('Flip 500 hiragana', '翻 500 張平假名'),
        item: 'silver_ring', target: 500, value: (s) => _flips(s, 'hiragana')),
    TravelBadge(id: 'hira1000', group: ('HIRAGANA', '平假名'), short: ('1,000', '1,000'),
        name: ('Gold Ring of Kana', '黃金假名戒指'), how: ('Flip 1,000 hiragana', '翻 1,000 張平假名'),
        item: 'gold_ring', target: 1000, value: (s) => _flips(s, 'hiragana')),
    TravelBadge(id: 'hiraMaster', group: ('HIRAGANA', '平假名'), short: ('Master', '精通'),
        name: ('Circlet of Focus', '專注頭環'), how: ('Master 46 hiragana cards', '精通 46 張平假名'),
        item: 'circlet_of_focus', target: 46, value: (s) => s.masteredCount('hira-')),
    TravelBadge(id: 'kata100', group: ('KATAKANA', '片假名'), short: ('100', '100'),
        name: ('Bronze Shield', '青銅盾牌'), how: ('Flip 100 katakana', '翻 100 張片假名'),
        item: 'bronze_shield', target: 100, value: (s) => _flips(s, 'katakana')),
    TravelBadge(id: 'kata500', group: ('KATAKANA', '片假名'), short: ('500', '500'),
        name: ('Silver Shield', '白銀盾牌'), how: ('Flip 500 katakana', '翻 500 張片假名'),
        item: 'silver_shield', target: 500, value: (s) => _flips(s, 'katakana')),
    TravelBadge(id: 'kata1000', group: ('KATAKANA', '片假名'), short: ('1,000', '1,000'),
        name: ('Gold Shield', '黃金盾牌'), how: ('Flip 1,000 katakana', '翻 1,000 張片假名'),
        item: 'gold_shield', target: 1000, value: (s) => _flips(s, 'katakana')),
    TravelBadge(id: 'kataMaster', group: ('KATAKANA', '片假名'), short: ('Master', '精通'),
        name: ('Scholar\u2019s Scroll', '學者卷軸'), how: ('Master 46 katakana cards', '精通 46 張片假名'),
        item: 'scroll', target: 46, value: (s) => s.masteredCount('kata-')),
    TravelBadge(id: 'food100', group: ('READING THE REALM', '讀懂異境'), short: ('Menus', '菜單'),
        name: ('Honey Cake', '蜂蜜蛋糕'), how: ('Flip 100 food menu cards', '翻 100 張食物菜單卡'),
        item: 'honey_cake', target: 100, value: (s) => _flips(s, 'food_menu') + _flips(s, 'katakana_words')),
    TravelBadge(id: 'real50', group: ('READING THE REALM', '讀懂異境'), short: ('Real', '實物'),
        name: ('Adventurer\u2019s Letter', '冒險者的信'), how: ('Read 50 real menu photos', '讀 50 張真實菜單照片'),
        item: 'adventurers_letter', target: 50, value: (s) => _flips(s, 'menu_photos')),
    TravelBadge(id: 'quick10', group: ('READING THE REALM', '讀懂異境'), short: ('Quick', '快速'),
        name: ('Time Potion', '時間凍結藥水'), how: ('Finish 10 Quick 5 sessions', '完成 10 次快速 5 張'),
        item: 'time_potion', target: 10, value: (s) => s.quickSessions),
    TravelBadge(id: 'streak7', group: ('ON THE ROAD', '旅途中'), short: ('7 days', '7 天'),
        name: ('Torch', '火把'), how: ('Keep a 7-day streak', '連續練習 7 天'),
        item: 'torch', target: 7, value: (s) => s.streak),
    TravelBadge(id: 'streak30', group: ('ON THE ROAD', '旅途中'), short: ('30 days', '30 天'),
        name: ('Amulet of Vigor', '活力護身符'), how: ('Keep a 30-day streak', '連續練習 30 天'),
        item: 'amulet_of_vigor', target: 30, value: (s) => s.streak),
    TravelBadge(id: 'month25', group: ('ON THE ROAD', '旅途中'), short: ('Month', '全月'),
        name: ('Pilgrim\u2019s Pendant', '朝聖者墜飾'), how: ('Practise on 25 days in one month', '一個月內練習 25 天'),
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
