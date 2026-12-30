import 'package:url_launcher/url_launcher.dart';

class ContactService {
  ContactService._();

  static Future<bool> openWhatsApp({
    required String phoneNumber,
    required String itemTitle,
  }) async {
    final cleaned = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');
    final digitsOnly = cleaned.replaceAll('+', '');
    final message = Uri.encodeComponent(
      'Habari! Nimeona tangazo lako la "$itemTitle" kwenye ZanziSoko.',
    );
    final uri = Uri.parse('https://wa.me/$digitsOnly?text=$message');
    if (await canLaunchUrl(uri)) {
      return launchUrl(uri, mode: LaunchMode.externalApplication);
    }
    return false;
  }

  static Future<bool> callSeller(String phoneNumber) async {
    final cleaned = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');
    final uri = Uri(scheme: 'tel', path: cleaned);
    if (await canLaunchUrl(uri)) {
      return launchUrl(uri);
    }
    return false;
  }
}
