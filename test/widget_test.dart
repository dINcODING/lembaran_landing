import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lembaran_landing/app.dart';
import 'package:lembaran_landing/pages/arinah_hafiy_page.dart';
import 'package:url_launcher/link.dart';

void main() {
  testWidgets('client invitation can reverse a transition in flight', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: ArinahHafiyPage()));
    await _openClientInvitation(tester);
    await tester.tap(find.byTooltip('Kalendar'));
    await tester.tap(find.byTooltip('Kalendar'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 575));
    final date = find.byKey(const ValueKey('traveling-date'));
    final before = tester.getCenter(date);
    await tester.tap(find.byTooltip('Jemputan'));
    await tester.pump();
    expect(tester.getCenter(date), before);
    await tester.pumpAndSettle();
    expect(find.text('Sarong Cincin'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('client invitation switches immediately with reduced motion', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(800, 600),
            disableAnimations: true,
          ),
          child: const ArinahHafiyPage(),
        ),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('arinah-open-invitation')));
    await tester.pump();
    expect(find.text('Sarong Cincin'), findsOneWidget);
    expect(find.byKey(const ValueKey('arinah-open-invitation')), findsNothing);
    expect(find.byTooltip('Kalendar').hitTestable(), findsOneWidget);
    await tester.tap(find.byTooltip('Kalendar'));
    await tester.pump();
    expect(find.text('Januari 2027'), findsOneWidget);
    expect(find.byKey(const ValueKey('traveling-date')), findsNothing);
    await tester.tap(find.byTooltip('Jemputan'));
    await tester.pump();
    expect(find.text('Sarong Cincin'), findsOneWidget);
    expect(find.byKey(const ValueKey('arinah-open-invitation')), findsNothing);
    expect(find.byKey(const ValueKey('traveling-date')), findsNothing);
  });

  testWidgets('desktop homepage is artwork-led and pricing-free', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const LembaranApp());
    await tester.pumpAndSettle();

    expect(find.text('Jemputan yang terasa seperti anda.'), findsOneWidget);
    expect(find.text('Buka Jemputan'), findsOneWidget);
    expect(find.text('Mekar Berani'), findsOneWidget);
    expect(find.text('Riang Moden'), findsOneWidget);
    expect(find.text('Malam Perak'), findsOneWidget);
    expect(find.textContaining('Harga'), findsNothing);
    expect(find.textContaining('Sebutharga'), findsNothing);
  });

  testWidgets('mobile menu and invitation demo work', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const LembaranApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Buka menu'));
    await tester.pumpAndSettle();
    for (final label in ['Rekaan', 'Cara Tempahan', 'Soalan']) {
      expect(find.text(label), findsOneWidget);
    }
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Buka Jemputan').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Buka Jemputan').first);
    await tester.pumpAndSettle();
    expect(find.text('Buka sesuatu yang indah.'), findsOneWidget);
    expect(find.text('Buka Jemputan'), findsOneWidget);

    await tester.ensureVisible(find.text('Buka Jemputan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Buka Jemputan'));
    await tester.pumpAndSettle();
    expect(find.text('Atur cara'), findsWidgets);
    expect(find.text('Buka skrin penuh'), findsOneWidget);
  });

  testWidgets('tablet composition renders without overflow', (tester) async {
    tester.view.physicalSize = const Size(768, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const LembaranApp());
    await tester.pumpAndSettle();

    expect(find.text('Jemputan yang terasa seperti anda.'), findsOneWidget);
    expect(find.text('Buka Jemputan'), findsOneWidget);
  });

  testWidgets('client invitation brings details into view on a narrow screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: ArinahHafiyPage()));
    await tester.pumpAndSettle();

    final open = find
        .byKey(const ValueKey('arinah-open-invitation'))
        .hitTestable();
    expect(open, findsOneWidget);
    const tabLabels = ['Kalendar', 'Jemputan', 'Lokasi'];
    for (final label in tabLabels) {
      expect(find.byTooltip(label).hitTestable(), findsNothing);
    }
    await tester.tap(open);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 2799));
    for (final label in tabLabels) {
      expect(find.byTooltip(label), findsOneWidget);
      expect(find.byTooltip(label).hitTestable(), findsNothing);
    }
    // The controller reports completion on the first frame past 2800 ms.
    await tester.pump(const Duration(milliseconds: 18));
    for (final label in tabLabels) {
      expect(find.byTooltip(label).hitTestable(), findsOneWidget);
    }
    await tester.pumpAndSettle();

    expect(find.text('Sarong Cincin'), findsOneWidget);
    expect(find.byKey(const ValueKey('arinah-open-invitation')), findsNothing);
    await tester.tap(find.byTooltip('Kalendar'));
    await tester.pumpAndSettle();

    expect(find.text('Januari 2027').hitTestable(), findsOneWidget);
    expect(find.text('23').hitTestable(), findsOneWidget);
    expect(find.text('Buka Google Maps'), findsNothing);
    expect(find.text('Kembali ke muka depan'), findsNothing);
    expect(
      find.byKey(const ValueKey('arinah-add-to-calendar')).hitTestable(),
      findsOneWidget,
    );
    expect(find.byType(Scrollable), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Sarong Cincin'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final viewport in [const Size(320, 720), const Size(1440, 900)]) {
    testWidgets('client invitation shortcuts at ${viewport.width}px', (
      tester,
    ) async {
      tester.view.physicalSize = viewport;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const MaterialApp(home: ArinahHafiyPage()));
      await _openClientInvitation(tester);

      expect(find.byTooltip('Lokasi').hitTestable(), findsOneWidget);
      expect(find.byTooltip('Kalendar').hitTestable(), findsOneWidget);
      await tester.tap(find.byTooltip('Lokasi'));
      await tester.pumpAndSettle();
      expect(find.text('Pilih Aplikasi Peta').hitTestable(), findsOneWidget);
      for (final entry in {
        'Waze': 'www.waze.com',
        'Google Maps': 'maps.app.goo.gl',
      }.entries) {
        final label = find.text(entry.key).hitTestable();
        expect(label, findsOneWidget);
        final link = tester.widget<Link>(
          find.ancestor(of: label, matching: find.byType(Link)),
        );
        expect(link.uri?.host, entry.value);
      }

      Navigator.of(tester.element(find.text('Pilih Aplikasi Peta'))).pop();
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Kalendar'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
      expect(find.byKey(const ValueKey('traveling-date')), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text('Januari 2027').hitTestable(), findsOneWidget);
      expect(find.text('23').hitTestable(), findsOneWidget);
      expect(find.byTooltip('Lokasi').hitTestable(), findsOneWidget);
      await tester.tap(find.byTooltip('Jemputan'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
      expect(find.byKey(const ValueKey('traveling-date')), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text('Sarong Cincin').hitTestable(), findsOneWidget);
      expect(find.text('Januari 2027'), findsNothing);
      expect(
        find.byKey(const ValueKey('arinah-open-invitation')),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    });
  }
}

Future<void> _openClientInvitation(WidgetTester tester) async {
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const ValueKey('arinah-open-invitation')));
  await tester.pumpAndSettle();
}
