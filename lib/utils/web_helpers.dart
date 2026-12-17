import 'package:url_launcher/url_launcher.dart';

// Ouvre une recherche Google dans le navigateur.
// shopping: true ajoute "prix Tunisie" pour comparer les prix.
Future<bool> openWebSearch(String query, {bool shopping = false}) async {
  final q = shopping ? '$query prix Tunisie' : query;
  final uri = Uri.https('www.google.com', '/search', {'q': q});
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    return false;
  }
}
