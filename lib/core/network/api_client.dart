import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/config/constants.dart';

class ApiClient {
  static Future<Map<String, dynamic>> delete(
    String endpoint, {
    bool withAuth = true,
  }) async {
    final url = Uri.parse('${AppConstants.baseUrl}$endpoint');
    final response = await http.delete(
      url,
      headers: await _getHeaders(withAuth: withAuth),
    );
    return _processResponse(response);
  }

  static Future<Map<String, String>> _getHeaders({
    bool withAuth = true,
    bool isJson = true,
  }) async {
    final headers = <String, String>{'Accept': 'application/json'};
    if (isJson) {
      headers['Content-Type'] = 'application/json';
    }
    if (withAuth) {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  static Future<Map<String, dynamic>> get(
    String endpoint, {
    bool withAuth = true,
  }) async {
    final url = Uri.parse('${AppConstants.baseUrl}$endpoint');
    final response = await http.get(
      url,
      headers: await _getHeaders(withAuth: withAuth),
    );
    return _processResponse(response);
  }

  static Future<Map<String, dynamic>> post(
    String endpoint, {
    Map<String, dynamic>? body,
    bool withAuth = true,
  }) async {
    final url = Uri.parse('${AppConstants.baseUrl}$endpoint');
    final response = await http.post(
      url,
      headers: await _getHeaders(withAuth: withAuth),
      body: body != null ? jsonEncode(body) : null,
    );
    return _processResponse(response);
  }

  static Future<Map<String, dynamic>> put(
    String endpoint, {
    Map<String, dynamic>? body,
    bool withAuth = true,
  }) async {
    final url = Uri.parse('${AppConstants.baseUrl}$endpoint');
    final response = await http.put(
      url,
      headers: await _getHeaders(withAuth: withAuth),
      body: body != null ? jsonEncode(body) : null,
    );
    return _processResponse(response);
  }

  static Future<Map<String, dynamic>> postMultipart(
    String endpoint, {
    required String fieldName,
    required Uint8List bytes,
    required String filename,
    bool withAuth = true,
  }) async {
    final url = Uri.parse('${AppConstants.baseUrl}$endpoint');
    final request = http.MultipartRequest('POST', url);
    request.headers.addAll(
      await _getHeaders(withAuth: withAuth, isJson: false),
    );
    request.files.add(
      http.MultipartFile.fromBytes(fieldName, bytes, filename: filename),
    );

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    return _processResponse(response);
  }

  static Map<String, dynamic> _processResponse(http.Response response) {
    if (response.body.isEmpty) {
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return {};
      }
      throw Exception('Error ${response.statusCode}: Respons server kosong');
    }

    try {
      final decoded = jsonDecode(response.body);
      final data = decoded is Map<String, dynamic>
          ? decoded
          : {'data': decoded};

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return data;
      } else {
        throw Exception(
          data['message'] ??
              'Terjadi kesalahan pada server (${response.statusCode})',
        );
      }
    } on FormatException {
      throw Exception(
        'Server mengembalikan halaman HTML (${response.statusCode}). Pastikan backend aktif dan baseUrl di constants.dart benar.',
      );
    }
  }
}
