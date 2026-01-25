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
      Uri.parse('$url/api/v1/chats?workspace_name=$workspaceName'),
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
      try {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        final message = data['message'] as String? ?? 'Доступ запрещен';
        throw ServerException(message);
      } catch (e) {
        if (e is ServerException) rethrow;
        throw ServerException('Доступ запрещен');
      }
    } else {
      try {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        final message = data['message'] as String? ?? 'Ошибка при загрузке чатов';
        throw ServerException(message);
      } catch (e) {
        if (e is ServerException) rethrow;
        throw ServerException('Ошибка при загрузке чатов (${response.statusCode})');
      }
    }
  }

  Future<ChatPreview> createPrivateChat(int userId) async {
    final token = await getToken();
    final user = getUser();
    final response = await http.post(
      Uri.parse('$url/api/v1/chats/private'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'workspaceName': user.currentWorkspace!.name,
        'userId': userId,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      return ChatPreview.fromJson(data);
    } else {
      try {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        final message = data['message'] as String? ?? 'Ошибка при создании приватного чата';
        throw ServerException(message);
      } catch (e) {
        if (e is ServerException) rethrow;
        throw ServerException('Ошибка при создании приватного чата (${response.statusCode})');
      }
    }
  }

  Future<ChatPreview> createGroupChat(String title, List userIds) async {
    final token = await getToken();
    final user = getUser();
    final response = await http.post(
      Uri.parse('$url/api/v1/chats/group'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'workspaceName': user.currentWorkspace!.name,
        'title': title,
        'userIds': userIds,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      return ChatPreview.fromJson(data);
    } else {
      try {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        final message = data['message'] as String? ?? 'Ошибка при создании группового чата';
        throw ServerException(message);
      } catch (e) {
        if (e is ServerException) rethrow;
        throw ServerException('Ошибка при создании группового чата (${response.statusCode})');
      }
    }
  }
}
