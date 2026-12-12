import 'package:flutter/material.dart';

import '../presentation/window_visibility_binding.dart';
import '../widgets/dashboard_page.dart';
import 'app_services.dart';
import 'app_theme.dart';

class ControllerMonitorApp extends StatefulWidget {
  const ControllerMonitorApp({
    super.key,
    required this.services,
    this.startsVisible = true,
  });

  final AppServices services;
  final bool startsVisible;

  @override
  State<ControllerMonitorApp> createState() => _ControllerMonitorAppState();
}

class _ControllerMonitorAppState extends State<ControllerMonitorApp> {
  late final WindowVisibilityBinding _windowVisibility;

  @override
  void initState() {
    super.initState();
    _windowVisibility = WindowVisibilityBinding(
      widget.services.demand,
      initiallyVisible: widget.startsVisible,
    );
  }

  @override
  void dispose() {
    _windowVisibility.dispose();
    widget.services.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Game Controller Monitor',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      home: DashboardPage(
        viewModel: widget.services.controllers,
        settings: widget.services.settings,
      ),
    );
  }
}
