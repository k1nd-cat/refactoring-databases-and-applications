import 'dart:convert';

import 'package:bitrosh/main/model/chat_preview.dart';
import 'package:bitrosh/main/model/chat_with_user.dart';
import 'package:bitrosh/main/model/new_message.dart';
import 'package:bitrosh/utils/localstorage_manager.dart';
import 'package:stomp_dart_client/stomp_dart_client.dart';

import '../../chat/model/message.dart';
import '../../utils/constants.dart';

class ChangeMessageRepository {
  late StompClient _stompClient;

  void connect({
    required Function(NewMessage) onMessageReceived,
    required Function(ChatPreview, ChatOperations) onChangedChat,
    required Function(ChatWithUser, ParticipantOperation) onChangedUser,
  }) async {
    final username = getUser().username;
    _stompClient = StompClient(
      config: StompConfig(
        url: ws,
        onConnect: (StompFrame frame) {
          print('websocket super!');
          _stompClient.subscribe(
            destination: '/topic/$username/queue/create/message',
            callback: (StompFrame frame) {
              final message = parseMessage(frame);
              onMessageReceived(NewMessage(message, NewMessageStatus.created));
            },
          );
          _stompClient.subscribe(
            destination: '/topic/$username/queue/update/message',
            callback: (StompFrame frame) {
              final message = parseMessage(frame);
              onMessageReceived(NewMessage(message, NewMessageStatus.updated));
            },
          );
          _stompClient.subscribe(
            destination: '/topic/$username/queue/delete/message',
            callback: (StompFrame frame) {
              final message = parseMessage(frame);
              onMessageReceived(NewMessage(message, NewMessageStatus.deleted));
            },
          );
          _stompClient.subscribe(
            destination: '/topic/$username/queue/create/chat',
            callback: (StompFrame frame) {
              final chatPreview = ChatPreview.fromJson(jsonDecode(frame.body!));
              onChangedChat(chatPreview, ChatOperations.created);
            },
          );
          _stompClient.subscribe(
            destination: '/topic/$username/queue/delete/chat',
            callback: (StompFrame frame) {
              final chatPreview = ChatPreview.fromJson(jsonDecode(frame.body!));
              onChangedChat(chatPreview, ChatOperations.deleted);
            },
          );
          _stompClient.subscribe(
            destination: '/topic/$username/queue/update/chat',
            callback: (StompFrame frame) {
              final chatPreview = ChatPreview.fromJson(jsonDecode(frame.body!));
              onChangedChat(chatPreview, ChatOperations.updated);
            },
          );
          _stompClient.subscribe(
            destination: '/topic/$username/queue/create/participant/add',
            callback: (StompFrame frame) {
              final chatWithUser = ChatWithUser.fromJson(jsonDecode(frame.body!));
              onChangedUser(chatWithUser, ParticipantOperation.create);
            },
          );
          _stompClient.subscribe(
            destination: '/topic/$username/queue/create/participant/remove',
            callback: (StompFrame frame) {
              print(jsonDecode(frame.body!));
              final chatWithUser = ChatWithUser.fromJson(jsonDecode(frame.body!));
              onChangedUser(chatWithUser, ParticipantOperation.delete);
            },
          );
        },
        onWebSocketError: (dynamic error) {
          print('WebSocket error: $error');
        },
        onStompError: (StompFrame frame) {
          print('STOMP error: ${frame.body}');
        },
      ),
    );

    _stompClient.activate();
  }

  void disconnect() {
    _stompClient.deactivate();
  }

  static Message parseMessage(StompFrame frame) {
    final data = jsonDecode(frame.body!);
    return Message.fromJson(data);
  }
}

enum ChatOperations {
  deleted,
  updated,
  created,
}

enum ParticipantOperation {
  delete,
  create,
}
