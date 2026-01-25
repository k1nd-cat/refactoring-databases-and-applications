import 'dart:html' as html;
import 'dart:typed_data';

import 'package:flutter/foundation.dart';

import 'package:bitrosh/chat/model/message.dart';
import 'package:bitrosh/chat/repository/chat_repository.dart';
import 'package:bitrosh/main/model/chat_preview.dart';
import 'package:bitrosh/main/model/new_message.dart';
import 'package:bitrosh/main/repository/changed_message_repository.dart';
import 'package:bitrosh/model/pagination_info.dart';
import 'package:bitrosh/model/participant.dart';

enum ChatViewState {
  initial,
  loading,
  loaded,
  error,
}

class ChatProvider with ChangeNotifier {
  final ChatRepository repository;
  final ChatPreview chatPreview;

  ChatViewState _state = ChatViewState.initial;
  ChatViewState get state => _state;

  List<Message> _messages = [];
  List<Message> get messages => _messages;

  List<Participant> _participants = [];
  List<Participant> get participants => _participants;

  ChatPreview _currentChatPreview;
  ChatPreview get currentChatPreview => _currentChatPreview;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  final DateTime cutoffTime;
  final int size = 10000;
  int page = 0;
  late PaginationInfo paginationInfo;

  ChatProvider(this.repository, this.chatPreview)
      : _currentChatPreview = chatPreview,
        cutoffTime = DateTime.now();

  Future<void> loadData() async {
    _state = ChatViewState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final (paginationInfo, messages) = await repository.getAll(
        page,
        size,
        chatPreview.id,
        cutoffTime,
      );
      this.paginationInfo = paginationInfo;
      _participants = await repository.getChatParticipants(chatPreview.id);
      _messages = messages;
      _state = ChatViewState.loaded;
      notifyListeners();
    } catch (e, stackTrace) {
      print(e);
      print(stackTrace);
      _errorMessage = 'Надо будет найти ошибку';
      _state = ChatViewState.error;
      notifyListeners();
    }
  }

  Future<void> sendMessage(String? textContent, Uint8List? file, String? fileName) async {
    final message = MessageToSend(
      chatId: chatPreview.id,
      textContent: textContent,
      file: file,
      fileName: fileName,
    );
    try {
      await repository.sendMessage(message);
    } catch (e, stackTrace) {
      print(e);
      print(stackTrace);
    }
  }

  void receiveMessage(Message message) {
    if (_state == ChatViewState.loaded) {
      _messages = [message, ..._messages];
      notifyListeners();
    }
  }

  void handleNewMessage(NewMessage newMessage) {
    final message = newMessage.message;
    final status = newMessage.status;

    List<Message> updatedMessages = List.from(_messages);

    switch (status) {
      case NewMessageStatus.created:
        updatedMessages.insert(0, message);
        break;
      case NewMessageStatus.updated:
        final index = updatedMessages.indexWhere((m) => m.id == message.id);
        if (index != -1) updatedMessages[index] = message;
        break;
      case NewMessageStatus.deleted:
        updatedMessages.removeWhere((m) => m.id == message.id);
        break;
    }

    _messages = updatedMessages;
    notifyListeners();
  }

  Future<void> downloadFile(int messageId, String fileName) async {
    try {
      final (fileBytes, downloadedFileName) = await repository.downloadFile(messageId, fileName);
      final blob = html.Blob([fileBytes]);
      final url = html.Url.createObjectUrlFromBlob(blob);

      html.AnchorElement(href: url)
        ..setAttribute("download", downloadedFileName)
        ..click();

      html.Url.revokeObjectUrl(url);
    } catch (e) {
      print('Error downloading file: $e');
    }
  }

  Future<void> removeMessage(Message message) async {
    try {
      await repository.removeMessage(message.id);
    } catch (e) {
      print('Error removing message: $e');
    }
  }

  Future<void> editMessage(Message message) async {
    try {
      await repository.editMessage(message.id, message.textContent ?? '');
    } catch (e) {
      print('Error editing message: $e');
    }
  }

  Future<void> deleteUser(int userId) async {
    try {
      await repository.removeUserFromChat(chatPreview.id, userId);
    } catch (e) {
      print('Error deleting user: $e');
    }
  }

  Future<void> renameChat(String newTitle) async {
    try {
      await repository.renameChat(chatPreview.id, newTitle);
    } catch (e) {
      print('Error renaming chat: $e');
    }
  }

  Future<void> addUser(String username) async {
    try {
      if (chatPreview.type == ChatType.CHANNEL) {
        await repository.addParticipant2Channel(chatPreview.id, username);
      } else if (chatPreview.type == ChatType.GROUP) {
        await repository.addParticipant2Chat(chatPreview.id, username);
      }
    } catch (e) {
      print('Error adding user: $e');
    }
  }

  void changeChat(ChatPreview newChatPreview) {
    _currentChatPreview = newChatPreview;
    notifyListeners();
  }

  void changeParticipants(ChatPreview chatPreview, Participant participant, ParticipantOperation operation) {
    _currentChatPreview = chatPreview;
    switch (operation) {
      case ParticipantOperation.delete:
        _participants.removeWhere((p) => p.id == participant.id);
        break;
      case ParticipantOperation.create:
        _participants.add(participant);
        break;
    }
    notifyListeners();
  }
}
