import 'package:flutter_test/flutter_test.dart';
import 'package:hilalwake/src/design.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('crescent arc renders prayers and countdown', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: CrescentArc(
            prayers: [
              ArcPrayer(
                name: 'Fajr',
                timeLabel: '5:30 AM',
                fraction: 0,
                state: 0,
              ),
              ArcPrayer(
                name: 'Maghrib',
                timeLabel: '5:45 PM',
                fraction: 0.8,
                state: 1,
              ),
              ArcPrayer(
                name: 'Isha',
                timeLabel: '7:15 PM',
                fraction: 1,
                state: 2,
              ),
            ],
            centerTop: 'Next prayer',
            centerTitle: 'Maghrib',
            centerBottom: '5:45 PM • 1h 5m',
          ),
        ),
      ),
    );
    expect(find.text('Maghrib'), findsNWidgets(2));
    expect(find.text('Fajr'), findsOneWidget);
    expect(find.text('5:45 PM • 1h 5m'), findsOneWidget);
  });

  testWidgets('mihrab header and star badge render', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              MihrabHeader(
                arabicName: 'الفاتحة',
                englishName: '1. Al-Fatiha',
                subtitle: '7 ayahs • Meccan',
              ),
              StarBadge(label: '2'),
            ],
          ),
        ),
      ),
    );
    expect(find.text('الفاتحة'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
  });

  testWidgets('v3 components: ScreenTitle, IconBadge, progress, DuaCard '
      '320dp + 1.3 scale par overflow-free', (tester) async {
    tester.view.physicalSize = const Size(320, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(1.3)),
          child: Scaffold(
            body: SingleChildScrollView(
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FadeSlideIn(
                    child: ScreenTitle(
                      title: 'Quran Pak',
                      icon: Icons.menu_book,
                      subtitle: '604 pages • 30 juzz',
                    ),
                  ),
                  SizedBox(height: 16),
                  GoldProgressBar(value: 0.6),
                  SizedBox(height: 16),
                  DuaCard(
                    accent: HW.sunset,
                    child: Text(
                      'اللَّهُمَّ إِنِّي لَكَ صُمْتُ',
                      textAlign: TextAlign.right,
                      style: HW.arabicDua,
                    ),
                  ),
                  SizedBox(height: 16),
                  SectionHeader('Ramadan status', icon: Icons.nightlight_round),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 700));
    expect(tester.takeException(), isNull);
    expect(find.text('Quran Pak'), findsOneWidget);
    expect(find.byType(GoldProgressBar), findsOneWidget);
    expect(find.byType(DuaCard), findsOneWidget);
  });

  testWidgets('crescent arc progress + pulse ke sath render ho', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: CrescentArc(
            progress: 0.72,
            prayers: [
              ArcPrayer(
                name: 'Fajr',
                timeLabel: '5:30 AM',
                fraction: 0,
                state: 0,
              ),
              ArcPrayer(
                name: 'Maghrib',
                timeLabel: '5:45 PM',
                fraction: 0.8,
                state: 1,
              ),
              ArcPrayer(
                name: 'Isha',
                timeLabel: '7:15 PM',
                fraction: 1,
                state: 2,
              ),
            ],
            centerTop: 'Next prayer',
            centerTitle: 'Maghrib',
            centerBottom: '5:45 PM • 1h 5m',
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.takeException(), isNull);
    expect(find.text('5:45 PM • 1h 5m'), findsOneWidget);
  });

  testWidgets('glass card tap par ripple/press feedback + onTap chale', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GlassCard(onTap: () => taps++, child: const Text('Tap me')),
        ),
      ),
    );
    await tester.tap(find.text('Tap me'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(taps, 1);
    expect(tester.takeException(), isNull);
  });
}
