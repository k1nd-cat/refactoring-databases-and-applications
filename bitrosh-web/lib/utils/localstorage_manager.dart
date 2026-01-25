import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'dart:html';

import '../model/user_info.dart';

Future<String?> getToken() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString('token');
}

Future<void> saveToken(String token) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString('token', token);
}

Future<void> removeToken() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove('token');
}

void saveUser(User user) =>
    window.localStorage['user'] = jsonEncode(user.toJson());

User getUser() => User.fromJson(jsonDecode(window.localStorage['user']!));

void removeUser() => window.localStorage.remove('user');
