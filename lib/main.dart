import 'dart:async';

import 'package:material_ui/material_ui.dart';
// latest_10y: poori tareekh walay latest (1.1 MB) ke bajaye
// aglay 10 saal ka data (0.3 MB) — startup par parse tez hota hai,
// namaz/azan ke liye yehi kaafi hai.
import 'package:timezone/data/latest_10y.dart' as tzdata;

import 'src/app.dart';
import 'src/design.dart';
import 'src/notifications.dart';
import 'src/store.dart';

/// Fast start: show the branded splash immediately, load settings in
/// the background, and never block the first frame on notification
/// init or 7-day alarm scheduling (that was the ~10 s dark screen).
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const _BootApp());
}

class _BootApp extends StatefulWidget {
  const _BootApp();

  @override
  State<_BootApp> createState() => _BootAppState();
}

class _BootAppState extends State<_BootApp> {
  AppStore? _store;
  final _notifications = NotificationService();

  @override
  void initState() {
    super.initState();
    unawaited(_boot());
  }

  Future<void> _boot() async {
    tzdata.initializeTimeZones();
    final store = AppStore();
    await store.load();
    if (!mounted) return;
    setState(() => _store = store);
    // Sirf notification init yahan: alarm scheduling app khud
    // pehli screen ke baad aik hi dafa karti hai. Pehle yahan bhi
    // scheduleAll chalta tha aur app mein bhi — dono aik sath
    // ~270 alarm do dafa lagate thay, yehi susti ki bari wajah thi.
    unawaited(_notifications.init());
  }

  @override
  Widget build(BuildContext context) {
    final store = _store;
    if (store != null) {
      return HilalWakeApp(store: store, notifications: _notifications);
    }
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: HW.background,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: const Image(
                  image: AssetImage('assets/logo.png'),
                  width: 120,
                  height: 120,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'HilalWake',
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                  color: HW.ink,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Quran, Azan & Ramadan',
                style: TextStyle(color: HW.muted, fontSize: 15),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
