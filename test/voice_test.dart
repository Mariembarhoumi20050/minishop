import 'package:flutter_test/flutter_test.dart';
import 'package:minishop/utils/text_utils.dart';
import 'package:minishop/utils/voice_commands.dart';

void main() {
  test('normalize enlève accents et majuscules', () {
    expect(normalize('Café Écouteurs'), 'cafe ecouteurs');
  });

  group('Commandes vocales (FR)', () {
    test('recherche', () {
      final c = parseVoiceCommand('Je cherche un café');
      expect(c.action, VoiceAction.search);
      expect(c.query, 'cafe');
    });
    test('panier', () {
      expect(parseVoiceCommand('Ouvre mon panier').action, VoiceAction.openCart);
    });
    test('tri', () {
      expect(parseVoiceCommand('Le moins cher').action, VoiceAction.sortAsc);
    });
    test('mode sombre', () {
      expect(parseVoiceCommand('Mode sombre').action, VoiceAction.darkMode);
    });
  });

  group('Recherche web', () {
    test('FR : cherche sur internet', () {
      final c = parseVoiceCommand('Cherche sur internet des AirPods');
      expect(c.action, VoiceAction.webSearch);
      expect(c.query, 'airpods');
    });
    test('EN : search the web for', () {
      final c = parseVoiceCommand('Search the web for a MacBook');
      expect(c.action, VoiceAction.webSearch);
      expect(c.query, 'macbook');
    });
  });

  group('Voice commands (EN)', () {
    test('search', () {
      final c = parseVoiceCommand('Find me a laptop');
      expect(c.action, VoiceAction.search);
      expect(c.query, 'laptop');
    });
    test('favorites', () {
      expect(parseVoiceCommand('Show my favorites').action,
          VoiceAction.openFavorites);
    });
    test('sort', () {
      expect(parseVoiceCommand('Best rated products').action,
          VoiceAction.sortRating);
    });
  });
}
