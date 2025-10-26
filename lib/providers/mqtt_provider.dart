import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';
import 'package:intl/intl.dart';

// !! 1. แก้ไขค่าเหล่านี้ !!
const String mqttBroker = 'test.mosquitto.org'; // <-- 🚨 แก้ไขเป็น Broker ของคุณ
const String mqttTopic = 'smartlocker/log';    // <-- 🚨 แก้ไขเป็น Topic ที่ ESP32 publish มา
// -------------------------

class MqttProvider with ChangeNotifier {
  MqttServerClient? _client;
  MqttConnectionState _connectionState = MqttConnectionState.disconnected;
  String _latestLogMessage = "รอการสแกน...";

  MqttConnectionState get connectionState => _connectionState;
  String get latestLogMessage => _latestLogMessage;

  void connect() async {
    _client = MqttServerClient(mqttBroker, 'flutter_client_${DateTime.now().millisecondsSinceEpoch}');
    _client!.port = 1883; // หรือ 8883 ถ้าใช้ SSL
    _client!.logging(on: true);
    _client!.keepAlivePeriod = 60;
    _client!.onDisconnected = _onDisconnected;
    _client!.onConnected = _onConnected;
    _client!.onSubscribed = _onSubscribed;

    final connMessage = MqttConnectMessage()
        .withClientIdentifier(_client!.clientIdentifier)
        .startClean()
        .withWillQos(MqttQos.atLeastOnce);

    _client!.connectionMessage = connMessage;

    try {
      _updateConnectionState(MqttConnectionState.connecting);
      await _client!.connect();
    } catch (e) {
      print('EXCEPTION::client connection failed - $e');
      _client!.disconnect();
      _updateConnectionState(MqttConnectionState.faulted);
    }
  }

  void _onConnected() {
    _updateConnectionState(MqttConnectionState.connected);
    print('MQTT Connected');
    _client!.subscribe(mqttTopic, MqttQos.atLeastOnce);

    _client!.updates!.listen((List<MqttReceivedMessage<MqttMessage>> c) {
      final MqttPublishMessage recMess = c[0].payload as MqttPublishMessage;
      final String payload = MqttPublishPayload.bytesToStringAsString(recMess.payload.message);

      print('Received message: $payload from topic: ${c[0].topic}>');

      try {
        // เราคาดหวัง JSON ที่ส่งมาจาก backend (หลังจาก ESP32 เรียก save_rfid.php)
        // เช่น: {"status": "success", "name": "John Doe", "action": "entry"}
        final Map<String, dynamic> data = json.decode(payload);

        if (data['status'] == 'success') {
          String name = data['name'] ?? 'Unknown';
          String action = (data['action'] == 'entry') ? 'เข้า' : 'ออก';
          String time = DateFormat('HH:mm:ss').format(DateTime.now());

          _latestLogMessage = "$time: $name ($action)";
        } else {
          _latestLogMessage = "สแกนล้มเหลว: ${data['message']}";
        }
      } catch (e) {
        print('Error parsing MQTT message: $e');
        _latestLogMessage = "ได้รับข้อมูลไม่ถูกต้อง";
      }
      notifyListeners(); // แจ้งเตือน UI ให้อัปเดต
    });
  }

  void _onDisconnected() {
    _updateConnectionState(MqttConnectionState.disconnected);
    print('MQTT Disconnected');
  }

  void _onSubscribed(String topic) {
    print('Subscribed to topic: $topic');
  }

  void _updateConnectionState(MqttConnectionState state) {
    _connectionState = state;
    notifyListeners();
  }

  void disconnect() {
    _client?.disconnect();
  }
}