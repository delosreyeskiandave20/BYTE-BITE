import 'package:http/http.dart' as http;

/// Android / desktop: asks Google's connectivity-check address, the same one
/// Android itself uses. It answers "204 No Content" only when the internet is
/// really reachable (not just connected to a Wi-Fi without internet).
Future<bool> hasInternet() async {
  try {
    final response = await http
        .get(Uri.parse('https://www.gstatic.com/generate_204'))
        .timeout(const Duration(seconds: 6));
    return response.statusCode == 204;
  } catch (_) {
    return false;
  }
}
