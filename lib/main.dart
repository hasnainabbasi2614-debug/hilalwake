import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:timezone/data/latest.dart' as tzdata;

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
    // Notification init + alarm scheduling after the UI is up.
    unawaited(
      Future<void>.delayed(const Duration(milliseconds: 800), () async {
        await _notifications.init();
        if (store.onboarded) {
          await _notifications.scheduleAll(store);
        }
      }),
    );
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
        backgroundColor: HW.deepTeal,
        body: SkyBackground(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: HW.gold.withValues(alpha: 0.85),
                      width: 1.6,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: HW.gold.withValues(alpha: 0.35),
                        blurRadius: 34,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                  child: const ClipOval(
                    child: Image(
                      image: AssetImage('assets/logo.png'),
                      width: 128,
                      height: 128,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'HilalWake',
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                    color: HW.cream,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Quran, Azan & Ramadan',
                  style: TextStyle(color: HW.gold, fontSize: 15),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
