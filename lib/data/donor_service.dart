import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import 'models.dart';

abstract interface class DonorService {
  Future<bool> hasSession();
  Future<void> authenticate(Json fields, {required bool register});
  Future<Dashboard> load();
  Future<void> respond(int id, String decision);
  Future<void> saveProfile(Json fields);
  Future<void> signOut();
}

class ApiError implements Exception {
  const ApiError(this.message, [this.status = 0]);
  final String message;
  final int status;
}

class HospitalApi implements DonorService {
  HospitalApi(this.client, this.storage);
  final http.Client client;
  final FlutterSecureStorage storage;
  static const base = String.fromEnvironment(
    'NABD_API',
    defaultValue: 'http://10.0.2.2:8765/api',
  );
  String? _token;

  @override
  Future<bool> hasSession() async {
    _token = await storage.read(key: 'session');
    return _token != null;
  }

  Future<Json> _request(String method, String path, [Json? fields]) async {
    final request = http.Request(method, Uri.parse('$base/$path'))
      ..headers['Accept'] = 'application/json';
    if (_token != null) request.headers['Authorization'] = 'Bearer $_token';
    if (fields != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(fields);
    }
    try {
      final response = await client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(const Duration(seconds: 8));
      if (response.statusCode == 204) return {};
      final body = jsonDecode(utf8.decode(response.bodyBytes)) as Json;
      if (response.statusCode >= 400) {
        throw ApiError(
          body['message'] as String? ?? 'The request could not be completed.',
          response.statusCode,
        );
      }
      return body;
    } on TimeoutException {
      throw const ApiError('The server took too long. Try again.');
    } on SocketException {
      throw const ApiError(
        'Cannot reach the hospital server. Start it on your Mac and retry.',
      );
    } on http.ClientException {
      throw const ApiError(
        'Cannot reach the hospital server. Start it on your Mac and retry.',
      );
    } on FormatException {
      throw const ApiError(
        'The hospital server sent an unexpected reply. Try again.',
      );
    }
  }

  @override
  Future<void> authenticate(Json fields, {required bool register}) async {
    final result = await _request(
      'POST',
      register ? 'register' : 'login',
      fields,
    );
    _token = result['token'] as String;
    await storage.write(key: 'session', value: _token);
  }

  @override
  Future<Dashboard> load() async =>
      Dashboard.fromJson(await _request('GET', 'home'));
  @override
  Future<void> respond(int id, String decision) async {
    await _request('POST', 'requests/$id/response', {'decision': decision});
  }

  @override
  Future<void> saveProfile(Json fields) async {
    await _request('PUT', 'profile', fields);
  }

  @override
  Future<void> signOut() async {
    try {
      if (_token != null) await _request('DELETE', 'session');
    } finally {
      _token = null;
      await storage.delete(key: 'session');
    }
  }
}
