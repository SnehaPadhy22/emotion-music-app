import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class ApiService {

  // ⚠️ ALWAYS UPDATE THIS WHEN NETWORK CHANGES
  static const String baseUrl = 'http://10.127.0.175:8000';

  static Future<String?> detectEmotion(File imageFile) async {

    final String url = '$baseUrl/detect-emotion';
    print("🌐 USING URL: $url");

    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse(url),
      );

      request.files.add(
        await http.MultipartFile.fromPath(
          'file',
          imageFile.path,
        ),
      );

      print("📤 Sending image to backend...");

      final response = await request.send().timeout(
        const Duration(seconds: 20),
      );

      print("📥 Status Code: ${response.statusCode}");

      final responseBody = await response.stream.bytesToString();
      print("📥 Response Body: $responseBody");

      if (response.statusCode != 200) {
        print("❌ Server returned non-200 status");
        return null;
      }

      final Map<String, dynamic> data =
          jsonDecode(responseBody) as Map<String, dynamic>;

      if (!data.containsKey('emotion')) {
        print("❌ No 'emotion' field in response");
        return null;
      }

      final String emotion = data['emotion'].toString();
      final confidence = data['confidence'];

      print("✅ Emotion from server: $emotion (confidence: $confidence)");

      return emotion;

    } on SocketException catch (e) {
      print("❌ SOCKET ERROR");
      print("   Cannot connect to backend at $baseUrl");
      print("   Details: $e");
      return null;
    } on TimeoutException {
      print("❌ TIMEOUT ERROR");
      print("   Backend not responding");
      return null;
    } catch (e) {
      print("❌ UNKNOWN API ERROR: $e");
      return null;
    }
  }
}
