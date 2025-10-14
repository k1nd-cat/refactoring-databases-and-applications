import 'package:bitrosh/main/model/chat_preview.dart';
import 'package:bitrosh/model/participant.dart';
import 'package:equatable/equatable.dart';

class CreateChatEvent extends Equatable {
  const CreateChatEvent();

  @override
  List<Object> get props => [];
}

class InitialEvent extends CreateChatEvent {}

class ChatTypeSelectedEvent extends CreateChatEvent {
  final ChatType chatType;

  const ChatTypeSelectedEvent(this.chatType);

  @override
  List<Object> get props => [chatType];
}

class PrivateChatSettingsSetEvent extends CreateChatEvent {
  final Participant participant;

  const PrivateChatSettingsSetEvent(this.participant);

  @override
  List<Object> get props => [participant];
}

class GroupChatSettingsSetEvent extends CreateChatEvent {
  final String title;
  final List<Participant> participants;

  const GroupChatSettingsSetEvent(this.title, this.participants);

  @override
  List<Object> get props => [title, participants];
}

class CancelCreateChatEvent extends CreateChatEvent {}
