import 'package:flutter/widgets.dart';

import 'app/app_services.dart';
import 'app/controller_monitor_app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(ControllerMonitorApp(services: AppServices.create()));
}
