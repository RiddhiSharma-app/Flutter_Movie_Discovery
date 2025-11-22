import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'app/modules/home/home_binding.dart';
import 'app/modules/home/home_view.dart';

void main() {
  runApp(const MovieApp());
}

class MovieApp extends StatelessWidget {
  const MovieApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Movie Discovery',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.deepPurple,
        brightness: Brightness.light,
      ),
      initialBinding: HomeBinding(),
      home: const HomeView(),
    );
  }
}
