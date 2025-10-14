import 'dart:convert';
import 'dart:typed_data';

import 'package:bitrosh/chat/model/message.dart';
import 'package:bitrosh/model/pagination_info.dart';
import 'package:bitrosh/model/participant.dart';
import 'package:bitrosh/model/roles.dart';
import 'package:http/http.dart' as http;

import '../../utils/constants.dart';
import '../../utils/localstorage_manager.dart';

class ChatRepository {
  Future<(PaginationInfo, List<Message>)> getAll(
    int page,
    int size,
    int chatId,
    DateTime cutoffTime,
  ) async {
    final token = await getToken();
    final response = await http.get(
      Uri.parse(
          '$url/message/get-all?page=$page&size=$size&chat_id=$chatId&cutoff_time=${cutoffTime.toIso8601String()}'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      final paginationInfo =
          PaginationInfo(data['totalElements'], data['totalPages']);
      final messagesJson = data['content'] as List;
      final messages =
          messagesJson.map((json) => Message.fromJson(json)).toList();
      return (paginationInfo, messages);
    } else {
      // TODO: Сделать обработку ошибок
      throw Exception();
    }
  }

  Future<void> sendMessage(MessageToSend message) async {
    final token = await getToken();
    final uri = Uri.parse('$url/message/send?chat_id=${message.chatId}');
    var request = http.MultipartRequest("POST", uri);
    request.headers['Authorization'] = 'Bearer $token';
    // request.fields["chat_id"] = message.chatId.toString();

    if (message.textContent != null && message.textContent!.isNotEmpty) {
      request.fields["text_content"] = message.textContent!;
    }
    

    if (message.file != null && message.fileName != null) {
      request.files.add(
        http.MultipartFile.fromBytes(
          "file",
          message.file!,
          filename: message.fileName!,
        ),
      );
    }

    try {
      var response = await request.send();
      if (response.statusCode == 200) {
        print('Всё ок должно быть');
        var responseData = await response.stream.bytesToString();
        print("Сообщение отправлено: $responseData");
      } else {
        print("Ошибка отправки сообщения: ${response.statusCode}");
        var responseData = await response.stream.bytesToString();
        print("Хуйня: $responseData");
      }
    } catch (e, stackTrace) {
      print("Ошибка запроса: $e");
      print(stackTrace);
      throw Exception(e);
    }
  }

  Future<void> removeMessage(int messageId) async {
    final token = await getToken();
    try {
      final response = await http.delete(
        Uri.parse('$url/message/delete?message_id=$messageId'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode != 200) {
        final data = response.bodyBytes;
        print(data);
      }
    } catch (e, stackTrace) {
      print(e);
      print(stackTrace);
    }
  }

  Future<(Uint8List, String)> downloadFile(int messageId, String fileName) async {
    final token = await getToken();
    final response = await http.get(
      Uri.parse('$url/message/file/download?message_id=$messageId'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final contentDisposition = response.headers['content-disposition'];
      return (response.bodyBytes, fileName);
    } else {
    //   TODO: Добавить обработку ошибок
      throw Exception();
    }
  }

  Future<void> editMessage(int messageId, String textContent) async {
    final token = await getToken();
    final response = await http.post(
      Uri.parse('$url/message/edit?message_id=$messageId&text_content=$textContent'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode != 200) {
    //   TODO: Добавить обработку ошибок
      print(jsonDecode(utf8.decode(response.bodyBytes)));
      throw Exception();
    }
  }

  Future<List<Participant>> getChatParticipants(int chatId) async {
    final token = await getToken();
    final response = await http.get(
      Uri.parse('$url/chat/$chatId/users'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(utf8.decode(response.bodyBytes)) as List;
      return data.map((p) => Participant.fromJson(p)).toList();
    } else {
    //   TODO: Добавить обработку ошибки
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      print(data);
      throw Exception();
    }
  }

  Future<void> addParticipant2Chat(int chatId, String username) async {
    final token = await getToken();
    final response = await http.post(
      Uri.parse('$url/chat/add/group?username=$username&chat_id=$chatId&role=${Permissions.USER_RW.name}'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );
  }

  Future<void> addParticipant2Channel(int chatId, String username) async {
    final token = await getToken();
    final response = await http.post(
      Uri.parse('$url/chat/add/channel?username=$username&chat_id=$chatId&role=${Permissions.USER_RO.name}'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );
  }

  Future<void> removeUserFromChat(int chatId, int userId) async {
    final token = await getToken();
    final response = await http.post(
      Uri.parse('$url/chat/remove/user?chat_id=$chatId&user_id=$userId'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );
  }

  Future<void> renameChat(int chatId, String title) async {
    final token = await getToken();
    final response = await http.post(
      Uri.parse('$url/chat/rename?chat_id=$chatId&new_title=$title'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );
  }
}
