import 'package:ecoon_web/Pages/LoginAdmin.dart';
import 'package:ecoon_web/Pages/Principal.dart';
import 'package:ecoon_web/Services/Config.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Eco-on Admin',
      theme: ThemeData(
        primaryColor: verdeWhats,
        accentColor: Colors.green,
        fontFamily: 'Raleway'
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => LoginAdmin(),
        '/Principal': (context) => Principal(),
      },
    );
  }
}
