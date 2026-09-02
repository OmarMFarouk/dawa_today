import 'package:dawa_today/src/app_presets.dart';
import 'package:dawa_today/src/app_root.dart';
import 'package:flutter/material.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppPresets.init();
  runApp(const AppRoot());
}
