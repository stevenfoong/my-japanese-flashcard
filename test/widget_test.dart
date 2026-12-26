import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kana_cards/badges.dart';
import 'package:kana_cards/heroes.dart';
import 'package:kana_cards/models.dart';

void main() {
  test('highlights the card kana inside an example word', () {
    expect(splitHighlight('おかね', 'ね'), ('おか', 'ね', ''));
    expect(splitHighlight('でんしゃ', 'しゃ'), ('でん', 'しゃ', ''));
    expect(splitHighlight('ねこ', 'x'), ('ねこ', '', ''));
  });

  for (final deck in ['hiragana', 'katakana']) {
    test('$deck deck loads with unique ids', () {
      final data = jsonDecode(File('assets/decks/$deck.json').readAsStringSync()) as Map;
      final cards = (data['cards'] as List)
          .map((e) => KanaCard.fromJson(deck, Map<String, dynamic>.from(e as Map)))
          .toList();
      expect(cards.length, 104);
      expect(cards.map((c) => c.id).toSet().length, cards.length);
      for (final c in cards) {
        for (final e in c.examples) {
          expect(e.word.contains(c.front), isTrue, reason: '${c.front} missing from ${e.word}');
        }
      }
    });
  }

  for (final deck in ['katakana_words', 'food_menu', 'menu_photos']) {
    test('$deck deck loads as word cards', () {
      final data = jsonDecode(File('assets/decks/$deck.json').readAsStringSync()) as Map;
      final cards = (data['cards'] as List)
          .map((e) => KanaCard.fromJson(deck, Map<String, dynamic>.from(e as Map)))
          .toList();
      expect(cards.length, greaterThan(deck == 'menu_photos' ? 0 : 40));
      expect(cards.map((c) => c.id).toSet().length, cards.length);
      for (final c in cards) {
        expect(c.isWord, isTrue);
        expect(c.meaning, isNotEmpty);
        expect(c.reading, isNotEmpty);
        if (c.photo.isNotEmpty) {
          expect(File('assets/${c.photo}').existsSync(), isTrue, reason: c.photo);
        }
      }
    });
  }

  test('every hero expression and badge item has an image', () {
    for (final h in HeroInfo.all) {
      for (final m in Mood.values) {
        expect(File(h.portrait(m)).existsSync(), isTrue, reason: h.portrait(m));
      }
    }
    final ids = <String>{};
    for (final b in TravelBadge.all) {
      expect(File(b.image).existsSync(), isTrue, reason: b.image);
      expect(ids.add(b.id), isTrue, reason: 'duplicate badge id ${b.id}');
    }
  });
}
