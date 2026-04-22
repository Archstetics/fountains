import 'package:flutter/material.dart';
import 'package:fountains_app/pages/home.dart';
import 'controllers/home_controller.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      // Creates a single controller that lives at the top of the app 
      // and can be accessed by any widget below it
      create: (context) => HomeController(),
      child: const MainApp(),
    ),
  );
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: HomePage(),
    );
  }
}
