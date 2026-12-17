import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';

// Petites fonctions pour traduire un texte :
//   context.tr('Bonjour', 'Hello')   -> dans build() (l'écran se met à jour)
//   context.trNow('Bonjour', 'Hello') -> dans un onPressed, un callback...
extension Tr on BuildContext {
  bool get isFr => watch<LanguageProvider>().isFrench;

  String tr(String fr, String en) => isFr ? fr : en;

  bool get isFrNow => read<LanguageProvider>().isFrench;

  String trNow(String fr, String en) => isFrNow ? fr : en;
}
