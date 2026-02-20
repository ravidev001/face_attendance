import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class ImageMatchApi {
  static const String baseUrl = 'http://10.0.2.2:8000/api/image-match';

  static Future<Map<String, dynamic>> matchImage(File imageFile) async {
    var request = http.MultipartRequest('POST', Uri.parse(baseUrl));

    request.files.add(
      await http.MultipartFile.fromPath('image', imageFile.path),
    );

    var response = await request.send();
    var responseBody = await response.stream.bytesToString();
    if (response.statusCode == 200) {
      return json.decode(responseBody);
    } else {
      throw Exception('Image match failed');
    }
  }
}
