import 'package:flutter/material.dart';

import 'app.dart';
import 'core/di/injection_container.dart';
import 'features/home/data/driver_location_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initDependencies();
  // The bus position streams for the whole time the app is open, whatever the
  // driver is doing: it is started here, at app start, and nothing on a screen
  // or in a cubit owns its lifetime.
  sl<DriverLocationService>().attach();
  runApp(const App());
}
