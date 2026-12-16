import 'package:flutter/material.dart';

import 'core/app_theme.dart';
import 'core/page_metadata.dart';
import 'pages/arinah_hafiy_page.dart';
import 'pages/home_page.dart';
import 'pages/preview_page.dart';

class LembaranApp extends StatelessWidget {
  const LembaranApp({super.key});

  static const routes = <String>{
    '/',
    '/preview',
    '/perkhidmatan',
    '/hubungi',
    ArinahHafiyPage.route,
  };

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lembaran.my',
      debugShowCheckedModeBanner: false,
      theme: buildLembaranTheme(),
      initialRoute: _normaliseRoute(Uri.base.path),
      onGenerateRoute: (settings) {
        final route = _normaliseRoute(settings.name ?? '/');
        updatePageMetadata(route);
        final requestedSection = settings.arguments is String
            ? settings.arguments! as String
            : switch (route) {
                '/perkhidmatan' => 'cara',
                '/hubungi' => 'hubungi',
                _ => null,
              };
        return PageRouteBuilder<void>(
          settings: RouteSettings(name: route, arguments: settings.arguments),
          transitionDuration: const Duration(milliseconds: 240),
          reverseTransitionDuration: const Duration(milliseconds: 180),
          pageBuilder: (context, animation, secondaryAnimation) =>
              FadeTransition(
                opacity: CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeOut,
                ),
                child: switch (route) {
                  '/preview' => const PreviewPage(),
                  ArinahHafiyPage.route => const ArinahHafiyPage(),
                  _ => HomePage(initialSection: requestedSection),
                },
              ),
        );
      },
    );
  }

  static String _normaliseRoute(String value) {
    final path = Uri.tryParse(value)?.path ?? '/';
    final clean = path.length > 1 && path.endsWith('/')
        ? path.substring(0, path.length - 1)
        : path;
    return routes.contains(clean) ? clean : '/';
  }
}
