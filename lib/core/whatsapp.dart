import 'package:url_launcher/url_launcher.dart';

// Add the verified Lembaran.my business number before publication.
const _businessWhatsApp = '';

Future<bool> openWhatsApp({String? designName}) {
  final designLine = designName == null
      ? ''
      : ' Saya tertarik dengan rekaan $designName.';
  final message =
      'Assalamualaikum Lembaran.my.$designLine Tarikh majlis saya ialah: ____. Tema atau gaya yang saya bayangkan: ____.';
  final encoded = Uri.encodeComponent(message);
  final target = _businessWhatsApp.isEmpty
      ? 'https://wa.me/?text=$encoded'
      : 'https://wa.me/$_businessWhatsApp?text=$encoded';
  return launchUrl(Uri.parse(target), webOnlyWindowName: '_blank');
}
