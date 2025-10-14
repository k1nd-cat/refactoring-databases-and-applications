import 'dart:convert';

import 'package:bitrosh/exceptions/auth_exceptions.dart';
import 'package:bitrosh/main/model/chat_preview.dart';
import 'package:bitrosh/utils/localstorage_manager.dart';
import 'package:http/http.dart' as http;

import '../../model/user_info.dart';
import '../../utils/constants.dart';

class MainRepository {
  Future<List<ChatPreview>> getChatPreviews(String workspaceName) async {
    final token = await getToken();
    final response = await http.get(
      Uri.parse('$url/chat/my?workspace_name=$workspaceName'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes)) as List;
        return data.map((chat) => ChatPreview.fromJson(chat)).toList();
    } else if (response.statusCode == 401) {
      throw AuthException();
    } else if (response.statusCode == 403) {
      throw ServerException('Вот тут произошла ошибка');
    } else {
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      throw ServerException(data['message']);
    }
  }

  Future<ChatPreview> createPrivateChat(int userId) async {
    final token = await getToken();
    final user = getUser();
    final response = await http.post(
      Uri.parse('$url/chat/create/private'),
      headers: {
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        // 'workspaceName': User().currentWorkspace!.title,
        'workspaceName': user.currentWorkspace!.title,
        'userId': userId,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      return ChatPreview.fromJson(data);
    } else {
      // TODO: Добавить логику обработки ошибок
      throw Exception();
    }
  }

  Future<ChatPreview> createGroupChat(String title, List userIds) async {
    final token = await getToken();
    final user = getUser();
    final response = await http.post(
      Uri.parse('$url/chat/create/private'),
      headers: {
        'Authorization': 'Bearer $token',
      },
      // TODO: Убедиться, что правильно работает
      body: jsonEncode({
        // 'workspaceName': User().currentWorkspace!.title,
        'workspaceName': user.currentWorkspace!.title,
        'title': title,
        'userIds': userIds,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      return ChatPreview.fromJson(data);
    } else {
      // TODO: Добавить логику обработки ошибок
      throw Exception();
    }
  }
}
