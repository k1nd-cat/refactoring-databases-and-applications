import 'package:bitrosh/create_chat/model/created_chat.dart';
import 'package:bitrosh/main/model/chat_preview.dart';
import 'package:bitrosh/main/model/chat_with_user.dart';
import 'package:bitrosh/main/model/new_message.dart';
import 'package:bitrosh/main/repository/changed_message_repository.dart';
import 'package:equatable/equatable.dart';

abstract class MainEvent extends Equatable {
  const MainEvent();

  @override
  List<Object> get props => [];
}

class LoadChatsPreviewEvent extends MainEvent {}

class SelectChatEvent extends MainEvent {
  final ChatPreview chatPreview;

  const SelectChatEvent(this.chatPreview);

  @override
  List<Object> get props => [chatPreview];
}

class LeaveChatEvent extends MainEvent {}

class FinishCreateChatEvent extends MainEvent {
  final CreateChatStatus status;

  const FinishCreateChatEvent(this.status);

  @override
  List<Object> get props => [status];
}

class NewMessageEvent extends MainEvent {
  final NewMessage newMessage;

  const NewMessageEvent(this.newMessage);

  @override
  List<Object> get props => [newMessage];
}

class ChangedChatPreviewEvent extends MainEvent {
  final ChatPreview chatPreview;
  final ChatOperations operation;

  const ChangedChatPreviewEvent(this.chatPreview, this.operation);

  @override
  List<Object> get props => [chatPreview, operation];
}

class ChangedParticipantEvent extends MainEvent {
  final ChatWithUser chatWithParticipant;
  final ParticipantOperation operation;

  const ChangedParticipantEvent(this.chatWithParticipant, this.operation);

  @override
  List<Object> get props => [chatWithParticipant, operation];
}
