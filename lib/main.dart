import 'package:flutter/material.dart';
import 'package:go_router_modular/go_router_modular.dart';
import 'package:amoray/app_module.dart';
import 'package:amoray/app_widget.dart';
import 'package:amoray/src/core/routing/app_routes.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Modular.configure(
    appModule: AppModule(),
    initialRoute: AppRoutes.galleryPath,
    debugLogDiagnostics: false,
    debugLogDiagnosticsGoRouter: false,
    debugLogEventBus: false,
  );

  runApp(const AppWidget());
}
