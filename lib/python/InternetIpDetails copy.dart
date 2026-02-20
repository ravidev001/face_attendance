// ignore_for_file: use_key_in_widget_constructors

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:network_info_plus/network_info_plus.dart';
import 'package:http/http.dart' as http;
import 'package:permission_handler/permission_handler.dart';


class NetworkDetailsScreen extends StatefulWidget {
  @override
  State<NetworkDetailsScreen> createState() =>
      _NetworkDetailsScreenState();
}

class _NetworkDetailsScreenState extends State<NetworkDetailsScreen> {
  String connectionType = "Checking...";
  String wifiName = "N/A";
  String localIP = "N/A";
  String gatewayIP = "N/A";

  Map<String, dynamic> apiData = {};

  @override
  void initState() {
    super.initState();
    init();
  }

  Future<void> init() async {
    await requestPermission();
    await getNetworkDetails();
    await getPublicIPDetails();
  }

  // 🔐 Request Location Permission
  Future<void> requestPermission() async {
    var status = await Permission.location.request();

    if (!status.isGranted) {
      print("Location permission denied");
    }
  }

  // 🌐 Get Network Info
  Future<void> getNetworkDetails() async {
    final connectivity = await Connectivity().checkConnectivity();
    final info = NetworkInfo();

    // Connection type
    if (connectivity.contains(ConnectivityResult.wifi)) {
      connectionType = "WiFi";
    } else if (connectivity.contains(ConnectivityResult.mobile)) {
      connectionType = "Mobile Data";
    } else {
      connectionType = "No Internet";
    }

    // WiFi details
    try {
      String? name = await info.getWifiName();
      wifiName = name?.replaceAll('"', '') ?? "N/A";
      localIP = await info.getWifiIP() ?? "N/A";
      gatewayIP = await info.getWifiGatewayIP() ?? "N/A";
    } catch (e) {
      print("WiFi Error: $e");
    }

    setState(() {});
  }

  // 🌍 Get Public IP + ISP + Location
  Future<void> getPublicIPDetails() async {
    try {
      final response =
          await http.get(Uri.parse("http://ip-api.com/json"));

      if (response.statusCode == 200) {
        apiData = json.decode(response.body);
        setState(() {});
      }
    } catch (e) {
      print("API Error: $e");
    }
  }

  // 🔄 Refresh Button
  Future<void> refreshData() async {
    await init();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Network Details"),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: refreshData,
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 📡 Basic Info
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Connection: $connectionType"),
                    Text("WiFi Name: $wifiName"),
                    Text("Local IP: $localIP"),
                    Text("Gateway IP: $gatewayIP"),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 10),

            // 🌍 API Data (ALL)
            const Text(
              "Public Network Details",
              style: TextStyle(fontWeight: FontWeight.bold,fontSize: 20),
            ),

            const SizedBox(height: 5),

            Expanded(
              child: apiData.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : ListView(
                      children: apiData.entries.map((entry) {
                        return Card(
                          elevation: 5,
                          child: ListTile(
                            title: Text(entry.key,style: TextStyle(fontSize: 18),),
                            subtitle: Text(entry.value.toString(),style: TextStyle(fontSize: 16,color: Colors.red[400]),),
                          ),
                        );
                      }).toList(),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}