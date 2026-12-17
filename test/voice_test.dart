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
