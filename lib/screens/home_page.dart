import 'package:flutter/material.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:provider/provider.dart';
import '../providers/mqtt_provider.dart';

class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    // เริ่มเชื่อมต่อ MQTT เมื่อหน้านี้ถูกสร้าง
    Provider.of<MqttProvider>(context, listen: false).connect();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("ห้อง 7-220"),
        actions: [
          // Widget แสดงสถานะการเชื่อมต่อ
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: _buildConnectionStatusIcon(),
          ),
        ],
      ),
      body: Center(
        // Widget แสดง Log ล่าสุด
        child: _buildRealtimeLogDisplay(),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // ไปยังหน้า Log ทั้งหมด
          Navigator.pushNamed(context, '/logs');
        },
        child: Icon(Icons.history), // ไอคอนรูปนาฬิกาหรือประวัติ
        tooltip: 'ดู Log ทั้งหมด',
      ),
    );
  }

  // Widget สำหรับแสดงสถานะ MQTT (มุมบนขวา)
  Widget _buildConnectionStatusIcon() {
    // ใช้ Consumer เพื่อ rebuild แค่ส่วนนี้เมื่อ state เปลี่ยน
    return Consumer<MqttProvider>(
      builder: (context, mqttProvider, child) {
        String statusText;
        Color statusColor;

        switch (mqttProvider.connectionState) {
          case MqttConnectionState.connected:
            statusText = "เชื่อมต่อแล้ว";
            statusColor = Colors.green;
            break;
          case MqttConnectionState.connecting:
            statusText = "กำลังเชื่อมต่อ";
            statusColor = Colors.orange;
            break;
          default:
            statusText = "ไม่ได้เชื่อมต่อ";
            statusColor = Colors.red;
        }

        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.circle, color: statusColor, size: 12),
            SizedBox(width: 8),
            Text(statusText),
          ],
        );
      },
    );
  }

  // Widget สำหรับแสดง Log ล่าสุด (กลางจอ)
  Widget _buildRealtimeLogDisplay() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      // ใช้ Consumer เพื่อ rebuild แค่ส่วนนี้เมื่อ log เปลี่ยน
      child: Consumer<MqttProvider>(
        builder: (context, mqttProvider, child) {
          return Text(
            mqttProvider.latestLogMessage,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium,
          );
        },
      ),
    );
  }
}