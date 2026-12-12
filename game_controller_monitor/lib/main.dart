import 'package:flutter/widgets.dart';

import 'app/app_services.dart';
import 'app/background_start.dart';
import 'app/controller_monitor_app.dart';
import 'app/launch_options.dart';

Future<void> main(List<String> arguments) async {
  WidgetsFlutterBinding.ensureInitialized();
  final options = LaunchOptions.parse(arguments);
  final services = await AppServices.create();

  if (options.startInBackground) {
    BackgroundStart.apply(window: services.window, tray: services.tray);
  }
  runApp(
    ControllerMonitorApp(
      services: services,
      startsVisible: !options.startInBackground,
    ),
  );
}
