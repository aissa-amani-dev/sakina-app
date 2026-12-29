import 'package:flutter/material.dart';
import 'app.dart';
import 'ui/core/app_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = AppController();
  runApp(SakinaApp(controller: controller));
  await controller.bootstrap();
}
