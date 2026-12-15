import 'package:material_ui/material_ui.dart';
import 'package:timezone/data/latest.dart' as tzdata;

import 'src/app.dart';
import 'src/notifications.dart';
import 'src/store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  tzdata.initializeTimeZones();
  final notifications = NotificationService();
  await notifications.init();
  final store = AppStore();
  await store.load();
  if (store.onboarded) {
    await notifications.scheduleAll(store);
  }
  runApp(HilalWakeApp(store: store, notifications: notifications));
}
