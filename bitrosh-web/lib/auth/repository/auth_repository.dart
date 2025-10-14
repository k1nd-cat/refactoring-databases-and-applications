import 'dart:convert';

import 'package:bitrosh/exceptions/auth_exceptions.dart';
import 'package:bitrosh/model/user_info.dart';
import 'package:http/http.dart' as http;

import '../../utils/constants.dart';

class AuthRepository {
  Future<(String, UserInfo)> signIn(String username, String password) async {
    final response = await http.post(
      Uri.parse('$url/auth/sign-in'),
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
      return (data['token'] as String, UserInfo.fromJson(data));
    } else if (response.statusCode == 401) {
      throw AuthException('Неверный логин или пароль');
    } else {
      throw ServerException(
          '${response.statusCode}, Сервер не может обработать запрос. Повторите попытку позже');
    }
  }
}
