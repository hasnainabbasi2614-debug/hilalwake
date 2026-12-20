import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Home-screen widget ka live time TextClock se aata hai — ye test
/// pakka karta hai ke layout mein TextClock (12h + 24h + AM/PM +
/// English date) maujood rahe, chhota layout bhi ho, aur provider
/// size ke hisaab se layout chune + tap par app khole. Agar koi
/// TextClock hata de to widget ka time ruk jayega — test fail hoga.
void main() {
  String read(String path) => File(path).readAsStringSync();

  test('baray widget layout mein live TextClock time + date hai', () {
    final xml = read('android/app/src/main/res/layout/hilalwake_widget.xml');
    expect(xml, contains('<TextClock'));
    expect(xml, contains('android:id="@+id/widget_clock"'));
    expect(xml, contains('android:format12Hour="h:mm"'));
    expect(xml, contains('android:format24Hour="HH:mm"'));
    expect(xml, contains('android:format12Hour="a"')); // AM/PM
    expect(xml, contains('EEE, d MMM yyyy')); // English date, live
    // Hijri / agli namaz / Sehri / Iftar / sheher bhi.
    for (final id in [
      'widget_hijri',
      'widget_next',
      'widget_sehri',
      'widget_iftar',
      'widget_city',
    ]) {
      expect(xml, contains('@+id/$id'), reason: id);
    }
  });

  test('chhotay widget layout mein bhi live time hai', () {
    final xml = read(
      'android/app/src/main/res/layout/hilalwake_widget_small.xml',
    );
    expect(xml, contains('<TextClock'));
    expect(xml, contains('android:format12Hour="h:mm"'));
    expect(xml, contains('@+id/widget_hijri'));
    expect(xml, contains('@+id/widget_next'));
  });

  test('provider size-aware hai, tap par app khulta hai, '
      'TextClock par setText nahi lagata', () {
    final kt = read(
      'android/app/src/main/kotlin/com/hilalwake/hilalwake/'
      'HilalWakeWidgetProvider.kt',
    );
    expect(kt, contains('onAppWidgetOptionsChanged'));
    expect(kt, contains('hilalwake_widget_small'));
    expect(kt, contains('setOnClickPendingIntent'));
    expect(kt, contains('MainActivity::class.java'));
    // Live ticking na ruke: clock ids par text set nahi hona chahiye.
    expect(kt, isNot(contains('setTextViewText(R.id.widget_clock')));
    expect(kt, isNot(contains('setTextViewText(R.id.widget_gregorian')));
  });

  test('widget layouts mein sirf RemoteViews-supported views hain '
      '(View/Space error ki wajah thay)', () {
    for (final path in [
      'android/app/src/main/res/layout/hilalwake_widget.xml',
      'android/app/src/main/res/layout/hilalwake_widget_small.xml',
      'android/app/src/main/res/layout/hilalwake_widget_fallback.xml',
    ]) {
      final xml = read(path);
      expect(xml, isNot(contains('<View')), reason: path);
      expect(xml, isNot(contains('<Space')), reason: path);
      expect(xml, isNot(contains('letterSpacing')), reason: path);
    }
    final kt = read(
      'android/app/src/main/kotlin/com/hilalwake/hilalwake/'
      'HilalWakeWidgetProvider.kt',
    );
    expect(kt, contains('hilalwake_widget_fallback'));
  });

  test('widget info: resize allowed, preview image maujood', () {
    final xml = read('android/app/src/main/res/xml/hilalwake_widget_info.xml');
    expect(xml, contains('android:resizeMode="horizontal|vertical"'));
    expect(xml, contains('@drawable/widget_preview'));
    expect(
      File('android/app/src/main/res/drawable-nodpi/widget_preview.png')
          .existsSync(),
      isTrue,
    );
  });
}
