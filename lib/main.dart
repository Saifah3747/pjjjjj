import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/mqtt_provider.dart';
import 'screens/home_page.dart';
import 'screens/log_page.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // ใช้ ChangeNotifierProvider เพื่อให้ MqttProvider ทำงานได้ทั่วทั้งแอป
    return ChangeNotifierProvider(
      create: (context) => MqttProvider(),
      child: MaterialApp(
        title: 'Smart Locker',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          brightness: Brightness.light, // ใช้ Theme สว่าง
        ),
        darkTheme: ThemeData(
          primarySwatch: Colors.blue,
          brightness: Brightness.dark, // ใช้ Theme มืด
        ),
        themeMode: ThemeMode.system, // ให้แอปเลือก Theme ตามเครื่อง
        debugShowCheckedModeBanner: false,
        initialRoute: '/',
        routes: {
          '/': (context) => HomePage(),
          '/logs': (context) => LogPage(),
        },
      ),
    );
  }
}