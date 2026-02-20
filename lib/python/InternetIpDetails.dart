// ignore_for_file: use_key_in_widget_constructors

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:network_info_plus/network_info_plus.dart';
import 'package:http/http.dart' as http;
import 'package:permission_handler/permission_handler.dart';

const String baseUrl = "http://10.0.2.2:8000/api";

  // const  String baseUrl = "http://172.17.0.62/api";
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
  String subnetStatus = "Checking...";
   bool isLoading = false;
   final ipController = TextEditingController();
    String SavedIp = "";


  Map<String, dynamic> apiData = {};

    Map<String, dynamic> saveIpData = {};

  @override
  void initState() {
    super.initState();
    init();
    _getIps();
  }


    Future<void> _getIps() async {
    try {

      setState(() => isLoading = true);

      // ✅ If face valid → send to backend
      var uri = Uri.parse("$baseUrl/get-ip");
      var request = http.MultipartRequest("GET", uri);

      request.headers.addAll({"Accept": "application/json"});

      

      var streamedResponse = await request.send().timeout(
        const Duration(seconds: 20),
      );

      var response = await http.Response.fromStream(streamedResponse);

     if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        if (data['ipdetails'] != null && data['ipdetails'].isNotEmpty) {
          setState(() {
            saveIpData = data['ipdetails'][0]; 
            SavedIp =saveIpData['ip'];
            
          });
          await init();
          print("IP Address: ${saveIpData['ip']}");
        }
    } else {
        _showError("Server Error (${response.statusCode}): ${response.body}");
      }
    } catch (e) {
      _showError("Error: $e");
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

    void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent,
        duration: const Duration(seconds: 5),
      ),
    );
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


  int ipToInt(String ip) {
    return ip
        .split('.')
        .map(int.parse)
        .fold(0, (prev, element) => (prev << 8) + element);
  }


  bool isIpInSubnet(String storedIp, int cidr, String checkIp) {
    try {
      int stored = ipToInt(storedIp);
      int target = ipToInt(checkIp);

      int mask = (0xFFFFFFFF << (32 - cidr)) & 0xFFFFFFFF;

      return (stored & mask) == (target & mask);
    } catch (e) {
      return false;
    }
  }


 
  Future<void> getNetworkDetails() async {
    final connectivity = await Connectivity().checkConnectivity();
    final info = NetworkInfo();

    if (connectivity.contains(ConnectivityResult.wifi)) {
      connectionType = "WiFi";
    } else if (connectivity.contains(ConnectivityResult.mobile)) {
      connectionType = "Mobile Data";
    } else {
      connectionType = "No Internet";
    }

    try {
      String? name = await info.getWifiName();
      wifiName = name?.replaceAll('"', '') ?? "N/A";
      localIP = await info.getWifiIP() ?? "N/A";
      gatewayIP = await info.getWifiGatewayIP() ?? "N/A";

      // ✅ Subnet Validation
      if (localIP != "N/A") {
        bool isValid = isIpInSubnet(SavedIp, 22, localIP);

        subnetStatus = isValid
            ? "✅ Allowed Network"
            : "❌ Not Allowed Network";
      } else {
        subnetStatus = "❌ Unable to detect IP";
      }

    } catch (e) {
      print("WiFi Error: $e");
      subnetStatus = "❌ Error";
    }

    setState(() {});
  }

  // 🌍 Public IP API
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

  // 🔄 Refresh
  Future<void> refreshData() async {
    setState(() {
      subnetStatus = "Checking...";
      apiData.clear();
    });
    await init();
    await _getIps();
  }

  //save ip

    Future<void> addIP() async {
    if (ipController.text.isEmpty) {
      _showSnackBar(
        "Please fill IP fields",
        Colors.orange,
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      var uri = Uri.parse("$baseUrl/add-ip");
      var request = http.MultipartRequest("POST", uri);

      request.headers.addAll({
        "Accept": "application/json",
        "Content-Type": "multipart/form-data",
      });

      request.fields.addAll({
        "ip": ipController.text.trim(),
      });


      var streamedResponse = await request.send().timeout(
        const Duration(seconds: 15),
      );
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200 || response.statusCode == 201) {
        var data = jsonDecode(response.body);
        refreshData();
        _showSnackBar(
          data['message'] ?? "IP Added Successfully!",
          Colors.green,
        );
        setState(() {
          ipController.clear();
        });
      } else {
        _showSnackBar("Error: ${response.statusCode}", Colors.red);
      }
    } catch (e) {
      _showSnackBar("Connection Error", Colors.red);
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

    void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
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

                //add ip address
                  _buildTextField(
                        controller: ipController,
                        label: "Enter Ip Address",
                        icon: Icons.shield,
                        keyboardType: TextInputType.emailAddress,
                      ),

                      SizedBox(height: 10,),

                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : addIP,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      elevation: 2,
                    ),
                    child: const Text(
                      "Save IP Address",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
            SizedBox(height: 10,),

            isLoading ?Container():  Card(
              elevation: 5,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 10),
                    Text("Saevd IP: $SavedIp",style: TextStyle(fontSize: 18),),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
            ),


            // 📡 Basic Info
            Card(
              elevation: 5,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Connection: $connectionType"),
                    Text("WiFi Name: $wifiName"),
                    Text("Local IP: $localIP"),
                    Text("Gateway IP: $gatewayIP"),

                    const SizedBox(height: 10),

                    // ✅ Subnet Status
                    Text(
                      "Subnet Status: $subnetStatus",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: subnetStatus.contains("Allowed")
                            ? Colors.green
                            : Colors.red,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 10),

            // 🌍 Public Data
            // const Text(
            //   "Public Network Details",
            //   style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
            // ),

            // const SizedBox(height: 5),

            // Expanded(
            //   child: apiData.isEmpty
            //       ? const Center(child: CircularProgressIndicator())
            //       : ListView(
            //           children: apiData.entries.map((entry) {
            //             return Card(
            //               elevation: 5,
            //               child: ListTile(
            //                 title: Text(
            //                   entry.key,
            //                   style: const TextStyle(fontSize: 18),
            //                 ),
            //                 subtitle: Text(
            //                   entry.value.toString(),
            //                   style: TextStyle(
            //                     fontSize: 16,
            //                     color: Colors.red[400],
            //                   ),
            //                 ),
            //               ),
            //             );
            //           }).toList(),
            //         ),
            // ),
          
          
          ],
        ),
      ),
    );
  }

   Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 22),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        filled: true,
        fillColor: Colors.grey[100],
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
    );
  }

}