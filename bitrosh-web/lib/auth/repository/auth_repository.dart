import 'dart:convert';

import 'package:bitrosh/exceptions/auth_exceptions.dart';
import 'package:bitrosh/model/user_info.dart';
import 'package:http/http.dart' as http;

import '../../utils/constants.dart';

class AuthRepository {
  Future<(String, UserInfo)> signIn(String username, String password) async {
    final response = await http.post(
      Uri.parse('$url/api/v1/auth/sign-in'),
      headers: {
        'Content-Type': 'application/json'
      },
      body: jsonEncode({
        'username': username,
        'password': password,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      return (data['accessToken'] as String, UserInfo.fromJson(data));
    } else if (response.statusCode == 400) {
      try {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        final message = data['message'] as String? ?? 'Неверный логин или пароль';
        throw AuthException(message);
      } catch (e) {
        if (e is AuthException) rethrow;
        throw AuthException('Неверный логин или пароль');
      }
    } else if (response.statusCode == 401) {
      try {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        final message = data['message'] as String? ?? 'Неверный логин или пароль';
        throw AuthException(message);
      } catch (e) {
        if (e is AuthException) rethrow;
        throw AuthException('Неверный логин или пароль');
      }
    } else {
      try {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        final message = data['message'] as String? ?? 'Ошибка при входе в систему';
        throw ServerException(message);
      } catch (e) {
        if (e is ServerException) rethrow;
        throw ServerException('Ошибка при входе в систему (${response.statusCode})');
      }
    }
  }

  Future<(String, UserInfo)> signUp(String username, String password) async {
    final response = await http.post(
      Uri.parse('$url/api/v1/auth/sign-up'),
      headers: {
        'Content-Type': 'application/json'
      },
      body: jsonEncode({
        'username': username,
        'password': password,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      return (data['accessToken'] as String, UserInfo.fromJson(data));
    } else if (response.statusCode == 400) {
      try {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        final message = data['message'] as String? ?? 'Ошибка регистрации';
        throw AuthException(message);
      } catch (e) {
        if (e is AuthException) rethrow;
        throw AuthException('Ошибка регистрации');
      }
    } else if (response.statusCode == 401) {
      try {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        final message = data['message'] as String? ?? 'Ошибка авторизации';
        throw AuthException(message);
      } catch (e) {
        if (e is AuthException) rethrow;
        throw AuthException('Ошибка авторизации');
      }
    } else {
      try {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        final message = data['message'] as String? ?? 'Ошибка при регистрации';
        throw ServerException(message);
      } catch (e) {
        if (e is ServerException) rethrow;
        throw ServerException('Ошибка при регистрации (${response.statusCode})');
      }
    }
  }
}
