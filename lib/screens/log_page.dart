import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';

// !! 2. แก้ไข URL นี้ !!
const String logApiUrl = 'http://YOUR_SERVER_IP/api/get_log.php'; // <-- 🚨 แก้ไขเป็น URL ของคุณ
// --------------------

class LogPage extends StatefulWidget {
  @override
  _LogPageState createState() => _LogPageState();
}

class _LogPageState extends State<LogPage> {
  late Future<List<dynamic>> _logsFuture;

  @override
  void initState() {
    super.initState();
    _logsFuture = fetchLogs();
  }

  Future<List<dynamic>> fetchLogs() async {
    try {
      final response = await http.get(Uri.parse(logApiUrl));

      if (response.statusCode == 200) {
        // สำเร็จ
        return json.decode(response.body) as List<dynamic>;
      } else {
        // ล้มเหลว
        throw Exception('Failed to load logs (Status code: ${response.statusCode})');
      }
    } catch (e) {
      // Error ตอนเชื่อมต่อ
      throw Exception('Failed to fetch logs: $e');
    }
  }

  //ฟังก์ชันสำหรับ Refresh ข้อมูล
  Future<void> _refreshLogs() async {
    setState(() {
      _logsFuture = fetchLogs();
    });
  }

  // ฟังก์ชันจัดรูปแบบเวลา
  String _formatDateTime(String? dateTimeString) {
    if (dateTimeString == null) return "N/A";
    try {
      // PHP: 2025-10-26 09:30:00
      final dateTime = DateTime.parse(dateTimeString);
      return DateFormat('d MMM y, HH:mm:ss', 'th_TH').format(dateTime); // 26 ต.ค. 2025, 09:30:00
    } catch (e) {
      return dateTimeString; // ถ้า Format ไม่ตรง ก็แสดงแบบเดิม
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Log การเข้า-ออกทั้งหมด"),
      ),
      body: RefreshIndicator(
        onRefresh: _refreshLogs, // ดึงเพื่อ refresh
        child: FutureBuilder<List<dynamic>>(
          future: _logsFuture,
          builder: (context, snapshot) {
            // 1. ระหว่างโหลด
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: CircularProgressIndicator());
            }

            // 2. ถ้ามี Error
            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    "เกิดข้อผิดพลาดในการโหลด Log:\n${snapshot.error}",
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            }

            // 3. ถ้าสำเร็จ แต่ไม่มีข้อมูล
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return Center(child: Text("ไม่มีข้อมูล Log"));
            }

            // 4. ถ้าสำเร็จ และมีข้อมูล
            final logs = snapshot.data!;
            return ListView.builder(
              itemCount: logs.length,
              itemBuilder: (context, index) {
                final log = logs[index];
                final bool isEntry = log['action'] == 'entry';

                return ListTile(
                  leading: Icon(
                    isEntry ? Icons.login : Icons.logout,
                    color: isEntry ? Colors.green : Colors.red,
                  ),
                  title: Text(log['name'] ?? 'ไม่พบชื่อ'),
                  subtitle: Text(_formatDateTime(log['scan_time'])),
                  trailing: Text(
                    isEntry ? "เข้า" : "ออก",
                    style: TextStyle(
                      color: isEntry ? Colors.green : Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}