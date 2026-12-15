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
}
