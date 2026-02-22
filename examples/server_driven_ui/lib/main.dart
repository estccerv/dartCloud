import 'package:flutter/material.dart';
import 'package:server_driven_ui_client/server_driven_ui_client.dart';
import 'server_driven_widget.dart';

void main() {
  celest.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Server Driven UI Example',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const ServerDrivenWidget(),
    );
  }
}
