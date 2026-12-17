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
  bool _speaking = false;
  String _heard = ''; // les mots entendus pendant l'écoute
  String? _youSaid; // la dernière phrase de l'utilisateur
  String? _reply; // la réponse de l'assistant
  String? _error;
  String? _webQuery; // ce qu'on peut chercher sur le web

  VoiceAssistant() {
    // On sait quand la voix s'arrête (pour changer l'icône du bouton 🔊)
    _tts.setCompletionHandler(() {
      _speaking = false;
      notifyListeners();
    });
    _tts.setCancelHandler(() {
      _speaking = false;
      notifyListeners();
    });
  }

  String get lang => _lang;
  bool get isFrench => _lang == 'fr';
  bool get listening => _listening;
  bool get speaking => _speaking;
  String? get youSaid => _youSaid;
  String? get webQuery => _webQuery;
  bool get hasReply => _reply != null;
  String get locale => isFrench ? 'fr-FR' : 'en-US';

  // Le texte de la bulle (null = pas de bulle)
  String? get message {
    if (_listening) {
      if (_heard.isNotEmpty) return '« $_heard »';
      return isFrench
          ? 'Je t’écoute… Dis par exemple « cherche un iPhone », « ouvre le panier » ou « cherche sur internet des AirPods ».'
          : 'Listening… Try “find a laptop”, “open my cart” or “search the web for AirPods”.';
    }
    return _error ?? _reply;
  }

  // Appelé par main.dart quand la langue de l'app change
  void syncLang(String lang) {
    _lang = lang;
  }

  void setWebQuery(String? q) {
    _webQuery = (q == null || q.trim().isEmpty) ? null : q.trim();
    notifyListeners();
  }

  void dismiss() {
    _reply = null;
    _error = null;
    _heard = '';
    _youSaid = null;
    _webQuery = null;
    stopSpeaking();
    notifyListeners();
  }

  // Écoute une phrase, puis appelle onFinal avec le texte entendu
  Future<void> start(void Function(String text) onFinal) async {
    await stopSpeaking();
    _reply = null;
    _error = null;
    _heard = '';
    _youSaid = null;
    _webQuery = null;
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
          if (_heard.trim().isNotEmpty) _youSaid = _heard;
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

  // Affiche la réponse dans la bulle et la lit à voix haute
  Future<void> say(String text) async {
    _reply = text;
    notifyListeners();
    await readAloud(text);
  }

  // Bouton 🔊 : relire la dernière réponse
  Future<void> speakAgain() async {
    final r = _reply;
    if (r != null) await readAloud(r);
  }

  // Lit un texte à voix haute (french: null = langue de l'assistant)
  Future<void> readAloud(String text, {bool? french}) async {
    try {
      await _tts.stop();
      final fr = french ?? isFrench;
      await _tts.setLanguage(fr ? 'fr-FR' : 'en-US');
      _speaking = true;
      notifyListeners();
      await _tts.speak(text);
    } catch (e) {
      _speaking = false;
      notifyListeners();
      debugPrint('Synthèse vocale impossible : $e');
    }
  }

  Future<void> stopSpeaking() async {
    try {
      await _tts.stop();
    } catch (_) {}
    if (_speaking) {
      _speaking = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _speech.cancel();
    _tts.stop();
    super.dispose();
  }
}
