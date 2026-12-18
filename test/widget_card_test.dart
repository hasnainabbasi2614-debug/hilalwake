import 'package:flutter_test/flutter_test.dart';
import 'package:hilalwake/src/design.dart';
import 'package:hilalwake/src/ramadan_page.dart';
import 'package:material_ui/material_ui.dart';

/// Regression test for the 18 Dec bug: the home-screen WidgetInviteCard
/// used a ListTile whose trailing FilledButton ("Add widget to home
/// screen") squeezed the title/subtitle into a one-letter-wide column
/// and stretched the card over the whole screen.
///
/// The card must render cleanly at 320dp width with a 1.3 text scale:
/// no overflow error, title/subtitle/button all visible, and a normal
/// (not screen-filling) height.
void main() {
  const strings = <String, String>{
    'widgetTitle': 'Home screen widget',
    'widgetSub': 'Hijri date, next prayer, Sehri & Iftar on your home screen',
    'widgetAdd': 'Add widget to home screen',
    'widgetSteps': 'Long-press the home screen, tap Widgets, add HilalWake.',
    'close': 'Close',
  };
  String t(String key) => strings[key] ?? key;

  Future<void> pumpCard(WidgetTester tester, {required double width}) async {
    tester.view.physicalSize = Size(width, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
          child: Scaffold(
            backgroundColor: HW.indigo,
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: WidgetInviteCard(t: t, onChanged: () async {}),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('320dp + textScale 1.3: no overflow, sab nazar aaye', (
    tester,
  ) async {
    await pumpCard(tester, width: 320);

    expect(tester.takeException(), isNull);
    expect(find.text('Home screen widget'), findsOneWidget);
    expect(
      find.text('Hijri date, next prayer, Sehri & Iftar on your home screen'),
      findsOneWidget,
    );
    expect(find.text('Add widget to home screen'), findsOneWidget);
    expect(find.byType(FilledButton), findsOneWidget);

    // Card ki height normal ho — poori screen par phaila hua na ho.
    // (Test font asal Roboto se kahin chaura hai, is liye height
    // asal phone se zyada aati hai; bug mein title harf-ba-harf
    // girta tha aur card is se kai guna lamba ho jata tha. Asal
    // hifazat neeche title ki chauraai wali assertion hai.)
    final cardSize = tester.getSize(find.byType(WidgetInviteCard));
    expect(cardSize.height, lessThan(460));
    expect(cardSize.width, lessThanOrEqualTo(320));

    // Title ek tang column mein na gira ho: usay munasib chauraai mile.
    final titleSize = tester.getSize(find.text('Home screen widget'));
    expect(titleSize.width, greaterThan(120));
  });

  testWidgets('Roman Urdu lamba button text bhi squeeze na kare', (
    tester,
  ) async {
    const ur = <String, String>{
      'widgetTitle': 'Home screen widget',
      'widgetSub': 'Hijri tareekh, agli namaz, Sehri aur Iftar home screen par',
      'widgetAdd': 'Widget home screen par lagao',
      'widgetSteps': 'Steps',
      'close': 'Band karein',
    };
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
          child: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: WidgetInviteCard(
                t: (key) => ur[key] ?? key,
                onChanged: () async {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('Widget home screen par lagao'), findsOneWidget);
    expect(tester.getSize(find.byType(WidgetInviteCard)).height, lessThan(480));
  });
}
