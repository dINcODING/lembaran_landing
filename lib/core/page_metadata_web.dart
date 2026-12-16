import 'package:web/web.dart' as web;

const _pages = <String, (String, String)>{
  '/': (
    'Lembaran.my — Jemputan yang terasa seperti anda',
    'Rekaan jemputan digital khas untuk hari yang ingin dikenang.',
  ),
  '/preview': (
    'Buka Jemputan | Lembaran.my',
    'Cuba demo jemputan dengan atur cara, lokasi, RSVP dan ucapan tetamu.',
  ),
  '/perkhidmatan': (
    'Perkhidmatan | Lembaran.my',
    'Lihat cara tempahan jemputan digital khas Lembaran.my.',
  ),
  '/hubungi': (
    'Hubungi | Lembaran.my',
    'Kongsi tarikh majlis dan gaya jemputan yang anda bayangkan.',
  ),
  '/arinah_hafiy': (
    'Majlis Pertunangan Arinah & Hafiy | Lembaran.my',
    '23 Januari 2027 di Impiana Hotel Senai, Johor.',
  ),
};

void updatePageMetadata(String route) {
  final value = _pages[route] ?? _pages['/']!;
  web.document.title = value.$1;
  _setMeta('meta[name="description"]', value.$2);
  _setMeta('meta[property="og:title"]', value.$1);
  _setMeta('meta[property="og:description"]', value.$2);
}

void _setMeta(String selector, String content) {
  web.document.querySelector(selector)?.setAttribute('content', content);
}
