// import 'dart:nativewrappers/_internal/vm/lib/typed_data_patch.dart';

import 'dart:typed_data';

import 'package:bitrosh/chat/model/chat_info.dart';
import 'package:bitrosh/main/model/chat_preview.dart';
import 'package:bitrosh/main/model/new_message.dart';
import 'package:bitrosh/main/repository/changed_message_repository.dart';
import 'package:bitrosh/model/participant.dart';
import 'package:equatable/equatable.dart';

import '../model/message.dart';

abstract class ChatEvent extends Equatable {
  const ChatEvent();

  @override
  List<Object> get props => [];
}

class LoadDataEvent extends ChatEvent {}

class SendMessageEvent extends ChatEvent {
  // TODO: Добавить файловую составляющую
  final String? textContent;
  final Uint8List? file;
  final String? fileName;

  const SendMessageEvent(this.textContent, this.file, this.fileName);

  @override
  List<Object> get props => [
        if (textContent != null) textContent!,
        if (file != null) file!,
        if (fileName != null) fileName!,
      ];
}

class ReceiveMessageEvent extends ChatEvent {
  final Message message;

  const ReceiveMessageEvent(this.message);

  @override
  List<Object> get props => [message];
}

class NewMessageEvent extends ChatEvent {
  final NewMessage newMessage;

  const NewMessageEvent(this.newMessage);

  @override
  List<Object> get props => [newMessage];
}

class DownloadFileEvent extends ChatEvent {
  final int messageId;
  final String fileName;

  const DownloadFileEvent(this.messageId, this.fileName);

  @override
  List<Object> get props => [messageId, fileName];
}

class RemoveMessageEvent extends ChatEvent {
  final Message message;

  const RemoveMessageEvent(this.message);

  @override
  List<Object> get props => [message];
}

class EditMessageEvent extends ChatEvent {
  final Message message;

  const EditMessageEvent(this.message);

  @override
  List<Object> get props => [message];
}

class DeleteUserEvent extends ChatEvent {
  final int userId;

  const DeleteUserEvent(this.userId);

  @override
  List<Object> get props => [userId];
}

class AddUserEvent extends ChatEvent {
  final String username;

  const AddUserEvent(this.username);

  @override
  List<Object> get props => [username];
}

class RenameChatEvent extends ChatEvent {
  final String newTitle;

  const RenameChatEvent(this.newTitle);

  @override
  List<Object> get props => [newTitle];
}

class ChangeChatEvent extends ChatEvent {
  final ChatPreview chatPreview;

  const ChangeChatEvent(this.chatPreview);

  @override
  List<Object> get props => [chatPreview];
}

class ChangeParticipantsEvent extends ChatEvent {
  final ChatPreview chatPreview;
  final Participant participant;
  final ParticipantOperation operation;

  const ChangeParticipantsEvent(this.chatPreview, this.participant, this.operation);

  @override
  List<Object> get props => [chatPreview, participant, operation];
}
