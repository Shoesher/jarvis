import 'dart:io';

import 'package:flutter/material.dart';
import 'pages/MicManager.dart';
import 'package:window_manager/window_manager.dart';
import 'package:launch_at_startup/launch_at_startup.dart';
import 'package:package_info_plus/package_info_plus.dart';


void main() async{
  final packageInfo = await PackageInfo.fromPlatform();
  launchAtStartup.setup(
    appName: packageInfo.appName,
    appPath: Platform.resolvedExecutable,
  );
  await launchAtStartup.enable(); 
  
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});
                                      

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      //run mic widget
      home: micManager.new()
    );
  }
}
