import 'dart:convert';

import 'package:bitrosh/exceptions/auth_exceptions.dart';
import 'package:bitrosh/model/pagination_info.dart';
import 'package:bitrosh/model/participant.dart';
import 'package:bitrosh/model/roles.dart';
import 'package:bitrosh/utils/localstorage_manager.dart';
import 'package:http/http.dart' as http;

import '../model/user_info.dart';
import '../utils/constants.dart';

class ParticipantsRepository {
  Future<(PaginationInfo, List<Participant>)> getWorkspaceParticipants({
    int page = 0,
    int size = 10000,
  }) async {
    // TODO: Добавить пагинацию
    final token = await getToken();
    final user = getUser();
    final response = await http.get(
      // Uri.parse('$url/user/info/list/${User().currentWorkspace!.name}?page=$page&size=$size'),
      Uri.parse(
          '$url/user/info/list/${user.currentWorkspace!.name}?page=$page&size=$size'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      final paginationInfo =
          PaginationInfo(data['totalElements'], data['totalPages']);
      final jsonParticipants = data['content'] as List;
      final participants = jsonParticipants
          .map((participant) => Participant.fromJson(participant))
          .toList();
      return (paginationInfo, participants);
    } else {
      // TODO: Реализовать ошибки в соответствии с ошибками сервера
      throw Exception();
    }
  }

  Future<(PaginationInfo, List<Participant>)>
      getParticipantsWithoutPrivateChat({
    int page = 0,
    int size = 1000,
  }) async {
    final token = await getToken();
    final user = getUser();
    final workspaceName = user.currentWorkspace!.name;
    
    final response = await http.get(
      Uri.parse('$url/api/v1/chats/workspaces/$workspaceName/users/without-private-chat'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(utf8.decode(response.bodyBytes)) as List;
      // Backend returns List<UserInfoDto>, not paginated response
      final participants = data.map((json) {
        // Map UserInfoDto to Participant
        final id = json['id'] as int;
        final username = json['username'] as String? ?? '';
        final roleStr = json['role'] as String?;
        
        if (username.isEmpty) {
          throw Exception('Username is empty for participant with id: $id');
        }
        
        return Participant(
          id: id,
          username: username,
          role: roleStr != null ? RoleExtension.fromJson(roleStr) : null,
          workspaceRole: null, // UserInfoDto doesn't have workspaceRole
          chatRole: null, // UserInfoDto doesn't have chatRole
        );
      }).toList();
      
      // Return empty pagination info since backend doesn't paginate this endpoint
      return (PaginationInfo(participants.length, 1), participants);
    } else if (response.statusCode == 401) {
      throw AuthException('Ошибка авторизации');
    } else {
      try {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        final message = data['message'] as String? ?? 'Ошибка получения списка пользователей';
        throw ServerException(message);
      } catch (e) {
        if (e is ServerException) rethrow;
        throw ServerException('Ошибка получения списка пользователей (${response.statusCode})');
      }
    }
  }

  Future<bool> isParticipantsWithoutPrivateChat() async {
    // Check if there are any users without private chat by calling the endpoint
    // If the list is not empty, return true
    try {
      final (_, participants) = await getParticipantsWithoutPrivateChat();
      return participants.isNotEmpty;
    } catch (e) {
      // If error occurs, assume there are no participants without private chat
      return false;
    }
  }
}
