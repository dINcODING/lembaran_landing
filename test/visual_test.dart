import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lembaran_landing/app.dart';

void main() {
  Future<void> capture(WidgetTester tester, Size size, String filename) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    const boundaryKey = ValueKey('visual-boundary');
    await tester.pumpWidget(
      const RepaintBoundary(key: boundaryKey, child: LembaranApp()),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byKey(boundaryKey),
      matchesGoldenFile('goldens/$filename'),
    );
  }

  testWidgets('desktop first screen', (tester) async {
    await capture(tester, const Size(1440, 900), 'home-1440x900.png');
  });

  testWidgets('tablet first screen', (tester) async {
    await capture(tester, const Size(768, 900), 'home-768x900.png');
  });

  testWidgets('mobile first screen', (tester) async {
    await capture(tester, const Size(390, 844), 'home-390x844.png');
  });
}
