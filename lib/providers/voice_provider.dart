import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';

// L'assistant vocal : il écoute (speech_to_text) et répond à voix haute (flutter_tts).
// Deux langues : français ('fr') et anglais ('en').
class VoiceAssistant extends ChangeNotifier {
  final SpeechToText _speech = SpeechToText();
  final FlutterTts _tts = FlutterTts();
  bool _ready = false;

  String _lang = 'fr';
  bool _listening = false;
  String _heard = ''; // les mots entendus
  String? _reply; // la réponse de l'assistant
  String? _error;

  String get lang => _lang;
  bool get isFrench => _lang == 'fr';
  bool get listening => _listening;
  String get locale => isFrench ? 'fr-FR' : 'en-US';

  // Le texte affiché dans la bulle de l'assistant (null = pas de bulle)
  String? get message {
    if (_listening) {
      if (_heard.isNotEmpty) return '« $_heard »';
      return isFrench
          ? 'Je t’écoute… Dis par exemple « cherche un café » ou « ouvre le panier ».'
          : 'Listening… Try “find a laptop” or “open my cart”.';
    }
    return _error ?? _reply;
  }

  void setLang(String lang) {
    _lang = lang;
    notifyListeners();
  }

  void dismiss() {
    _reply = null;
    _error = null;
    _heard = '';
    notifyListeners();
  }

  // Écoute une phrase, puis appelle onFinal avec le texte entendu
  Future<void> start(void Function(String text) onFinal) async {
    _reply = null;
    _error = null;
    _heard = '';
    try {
      if (!_ready) {
        _ready = await _speech.initialize(
          onStatus: (status) {
            if (status == 'done' || status == 'notListening') {
              if (_listening) {
                _listening = false;
                notifyListeners();
              }
            }
          },
          onError: (e) {
            _listening = false;
            _error = isFrench
                ? 'Je n’ai rien entendu. Appuie sur le micro et réessaie.'
                : 'I didn’t hear anything. Tap the mic and try again.';
            notifyListeners();
          },
        );
      }
    } catch (e) {
      _ready = false;
    }
    if (!_ready) {
      _error = isFrench
          ? 'Micro indisponible : autorise le micro dans ton navigateur.'
          : 'Microphone unavailable: allow the mic in your browser.';
      notifyListeners();
      return;
    }

    _listening = true;
    notifyListeners();
    await _speech.listen(
      localeId: locale,
      listenOptions: SpeechListenOptions(
        partialResults: true,
        listenMode: ListenMode.search,
        cancelOnError: true,
      ),
      onResult: (result) {
        _heard = result.recognizedWords;
        if (result.finalResult) {
          _listening = false;
          notifyListeners();
          if (_heard.trim().isNotEmpty) onFinal(_heard);
        } else {
          notifyListeners();
        }
      },
    );
  }

  Future<void> stop() async {
    await _speech.stop();
    _listening = false;
    notifyListeners();
  }

  // Affiche la réponse et la lit à voix haute
  Future<void> say(String text) async {
    _reply = text;
    notifyListeners();
    try {
      await _tts.setLanguage(locale);
      await _tts.speak(text);
    } catch (e) {
      debugPrint('Synthèse vocale impossible : $e');
    }
  }

  @override
  void dispose() {
    _speech.cancel();
    _tts.stop();
    super.dispose();
  }
}
