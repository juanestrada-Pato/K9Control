import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class K9Api {
  // Emulador Android: 10.0.2.2. Dispositivo físico: IP local del PC.
  // Laravel debe estar ejecutándose con: php artisan serve --host=0.0.0.0 --port=8000
  static const String baseUrl = 'http://192.168.1.23:8000/api';

  static Future<Map<String, dynamic>> login(String correo, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/login'),
      headers: {'Accept': 'application/json', 'Content-Type': 'application/json'},
      body: jsonEncode({'correo': correo, 'password': password, 'nombre_dispositivo': 'K9 Control Flutter'}),
    ).timeout(const Duration(seconds: 20));

    final body = _decode(response);
    if (response.statusCode != 200) {
      final errors = body['errors'];
      if (errors is Map && errors.isNotEmpty) {
        final first = errors.values.first;
        throw Exception(first is List ? first.first.toString() : first.toString());
      }
      throw Exception(body['message']?.toString() ?? 'No fue posible iniciar sesión.');
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('k9_token', body['token'].toString());
    await prefs.setString('k9_usuario', jsonEncode(body['usuario']));
    return Map<String, dynamic>.from(body['usuario']);
  }

  static Future<Map<String, dynamic>> get(String endpoint) async {
    final response = await http.get(Uri.parse('$baseUrl/$endpoint'), headers: await _headers()).timeout(const Duration(seconds: 20));
    final body = _decode(response);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(_mensajeError(body, 'Error al consultar $endpoint.'));
    }
    return body;
  }

  /// GET que devuelve la lista del campo `data` de la API.
  static Future<List<Map<String, dynamic>>> lista(String endpoint) async {
    final body = await get(endpoint);
    final data = body['data'];
    if (data is! List) return [];
    return data.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  /// Usuario guardado en el dispositivo tras iniciar sesión.
  static Future<Map<String, dynamic>?> usuarioGuardado() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('k9_usuario');
    if (raw == null) return null;
    try {
      return Map<String, dynamic>.from(jsonDecode(raw));
    } catch (_) {
      return null;
    }
  }

  static Future<Map<String, dynamic>> post(String endpoint, Map<String, dynamic> data) async {
    final response = await http.post(Uri.parse('$baseUrl/$endpoint'), headers: await _headers(), body: jsonEncode(data)).timeout(const Duration(seconds: 20));
    final body = _decode(response);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(_mensajeError(body, 'No fue posible guardar la información.'));
    }
    return body;
  }

  static Future<Map<String, dynamic>> put(String endpoint, Map<String, dynamic> data) async {
    final response = await http.put(Uri.parse('$baseUrl/$endpoint'), headers: await _headers(), body: jsonEncode(data)).timeout(const Duration(seconds: 20));
    final body = _decode(response);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(_mensajeError(body, 'No fue posible actualizar la información.'));
    }
    return body;
  }

  static Future<Map<String, dynamic>> patch(String endpoint, Map<String, dynamic> data) async {
    final response = await http.patch(Uri.parse('$baseUrl/$endpoint'), headers: await _headers(), body: jsonEncode(data)).timeout(const Duration(seconds: 20));
    final body = _decode(response);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(_mensajeError(body, 'No fue posible actualizar la información.'));
    }
    return body;
  }

  static Future<Map<String, dynamic>> delete(String endpoint) async {
    final response = await http.delete(Uri.parse('$baseUrl/$endpoint'), headers: await _headers()).timeout(const Duration(seconds: 20));
    final body = _decode(response);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(_mensajeError(body, 'No fue posible completar la acción.'));
    }
    return body;
  }

  static Future<void> logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('k9_token');
      if (token != null) {
        await http.post(Uri.parse('$baseUrl/logout'), headers: await _headers());
      }
      await prefs.remove('k9_token');
      await prefs.remove('k9_usuario');
    } catch (_) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('k9_token');
      await prefs.remove('k9_usuario');
    }
  }

  static Future<Map<String, String>> _headers() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('k9_token');
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  static String _mensajeError(Map<String, dynamic> body, String porDefecto) {
    final errors = body['errors'];
    if (errors is Map && errors.isNotEmpty) {
      final first = errors.values.first;
      return first is List ? first.first.toString() : first.toString();
    }
    return body['message']?.toString() ?? porDefecto;
  }

  static Map<String, dynamic> _decode(http.Response response) {
    if (response.body.isEmpty) return {};
    try {
      return Map<String, dynamic>.from(jsonDecode(response.body));
    } catch (_) {
      throw Exception('El servidor devolvió una respuesta no válida (${response.statusCode}).');
    }
  }
}
