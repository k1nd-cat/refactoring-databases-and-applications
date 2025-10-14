import 'dart:convert';

import 'package:bitrosh/model/pagination_info.dart';
import 'package:bitrosh/model/participant.dart';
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
    final token = getToken();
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
    final response = await http.get(
      Uri.parse('$url/...'),
      headers: {'Authorisation': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      final paginationInfo = PaginationInfo(
          data['totalElements'] as int, data['totalPages'] as int);
      final jsonParticipants = data['content'] as List;
      final participants =
          jsonParticipants.map((json) => Participant.fromJson(json)).toList();
      return (paginationInfo, participants);
    } else {
      //   TODO: Сделать обработку ошибок
      throw Exception();
    }
  }

  Future<bool> isParticipantsWithoutPrivateChat() async {
    final token = await getToken();
    // final user = User();
    final user = getUser();
    final response = await http.post(
      Uri.parse('$url/TODO'),
      headers: {'Authorisation': 'Bearer $token'},
      body: jsonEncode({
        'workspace_id': user.currentWorkspace!.title,
        'user_id': user.id,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      return data['value'];
    } else {
      //   TODO: Сделать обработку ошибок
      throw Exception();
    }
  }
}
