import 'dart:html' as html;
import 'package:bitrosh/chat/bloc/chat_event.dart';
import 'package:bitrosh/chat/model/message.dart';
import 'package:bitrosh/chat/repository/chat_repository.dart';
import 'package:bitrosh/main/model/chat_preview.dart';
import 'package:bitrosh/main/model/new_message.dart';
import 'package:bitrosh/main/repository/changed_message_repository.dart';
import 'package:bitrosh/model/pagination_info.dart';
import 'package:bitrosh/utils/localstorage_manager.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:stomp_dart_client/stomp_dart_client.dart';

import '../../model/participant.dart';
import 'chat_state.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  ChatPreview chatPreview;
  final ChatRepository repository;
  final DateTime cutoffTime;
  final int size = 10000;
  int page = 0;
  late PaginationInfo paginationInfo;
  List<Message> _messages = [];
  late List<Participant> _participants;

  ChatBloc(this.repository, this.chatPreview)
      : cutoffTime = DateTime.now(),
        super(ChatInitial()) {
    final user = getUser();
    // webSocketService.connect(user.username, (StompFrame frame) {
    //   final data = jsonDecode(frame.body!);
    //   final message = Message.fromJson(data);
    //   add(ReceiveMessageEvent(message));
    // });
    // '$ws/ws/queue/create'
    // TODO: разнести логику по методам
    on<LoadDataEvent>((event, emit) async {
      emit(ChatLoading());
      try {
        final (paginationInfo, messages) = await repository.getAll(
          page,
          size,
          chatPreview.id,
          cutoffTime,
        );
        _participants = await repository.getChatParticipants(chatPreview.id);
        _messages = messages;
        emit(ShowMessages(chatPreview, _messages, _participants));
      } catch (e, stackTrace) {
        print(e);
        print(stackTrace);
        emit(const ChatError('Надо будет найти ошибку'));
      }
    });
    on<SendMessageEvent>((event, emit) async {
      final message = MessageToSend(
        chatId: chatPreview.id,
        textContent: event.textContent,
        file: event.file,
        fileName: event.fileName,
      );
      try {
        await repository.sendMessage(message);
      } catch (e, stackTrace) {
        print(e);
        print(stackTrace);
      }
    });
    on<ReceiveMessageEvent>((event, emit) {
      if (state is ShowMessages) {
        final currentState = state as ShowMessages;
        final updatedMessages = List<Message>.from(currentState.messages)
          ..insert(0, event.message);
        // add(event.message);
        emit(ShowMessages(chatPreview, updatedMessages, _participants));
      }
    });
    on<NewMessageEvent>((event, emit) {
      final newMessage = event.newMessage.message;
      final status = event.newMessage.status;

      List<Message> updatedMessages = List.from(_messages);

      switch (status) {
        case NewMessageStatus.created:
          updatedMessages.insert(0, newMessage);
          break;
        case NewMessageStatus.updated:
          final index =
              updatedMessages.indexWhere((m) => m.id == newMessage.id);
          if (index != -1) updatedMessages[index] = newMessage;
          break;
        case NewMessageStatus.deleted:
          updatedMessages.removeWhere((m) => m.id == newMessage.id);
          break;
      }

      _messages = updatedMessages;
      emit(ShowMessages(chatPreview, List.from(_messages), _participants));
    });
    on<DownloadFileEvent>((event, emit) async {
      final (fileBytes, fileName) =
          await repository.downloadFile(event.messageId, event.fileName);
      final blob = html.Blob([fileBytes]);
      final url = html.Url.createObjectUrlFromBlob(blob);

      final anchor = html.AnchorElement(href: url)
        ..setAttribute("download", fileName)
        ..click();

      html.Url.revokeObjectUrl(url);
    });
    on<RemoveMessageEvent>((event, emit) async {
      final messageForRemove = event.message;
      await repository.removeMessage(messageForRemove.id);
    });
    on<EditMessageEvent>((event, emit) async {
      final message2Edit = event.message;
      await repository.editMessage(
          message2Edit.id, message2Edit.textContent ?? '');
    });
    on<DeleteUserEvent>((event, emit) async {
      await repository.removeUserFromChat(chatPreview.id, event.userId);
    });
    on<RenameChatEvent>((event, emit) async {
      await repository.renameChat(chatPreview.id, event.newTitle);
    });
    on<AddUserEvent>((event, emit) async {
      if (chatPreview.type == ChatType.CHANNEL) {
        await repository.addParticipant2Channel(chatPreview.id, event.username);
      } else if (chatPreview.type == ChatType.GROUP) {
        await repository.addParticipant2Chat(chatPreview.id, event.username);
      }
    });
    on<ChangeChatEvent>((event, emit) {
      chatPreview = event.chatPreview;
      emit(ShowMessages(chatPreview, _messages, _participants));
    });
    on<ChangeParticipantsEvent>((event, emit) {
      chatPreview = event.chatPreview;
      switch (event.operation) {
        case ParticipantOperation.delete:
          _participants = [
            ..._participants..removeWhere((p) => p.id == event.participant.id)
          ];
          break;
        case ParticipantOperation.create:
          _participants = [..._participants..add(event.participant)];
          break;
      }
      emit(ShowMessages(chatPreview, _messages, _participants));
    });
  }
}
