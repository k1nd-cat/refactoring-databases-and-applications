import 'package:bitrosh/create_chat/model/created_chat.dart';
import 'package:bitrosh/model/participant.dart';
import 'package:equatable/equatable.dart';

abstract class CreateChatState extends Equatable {
  const CreateChatState();

  @override
  List<Object> get props => [];
}

class CreateChatLoading extends CreateChatState {}

class ChatTypeSelection extends CreateChatState {}

abstract class ChatSettings extends CreateChatState {
  List<Participant> get participants;
}

class SelectingChatState extends CreateChatState {}

class PrivateChatSettings extends ChatSettings {
  @override
  final List<Participant> participants;

  PrivateChatSettings(this.participants);

  @override
  List<Object> get props => [participants];
}

class GroupChatSettings extends ChatSettings {
  @override
  final List<Participant> participants;

  GroupChatSettings(this.participants);

  @override
  List<Object> get props => [participants];
}

class CreateChatExit extends CreateChatState {
  final CreateChatStatus status;

  const CreateChatExit(this.status);

  @override
  List<Object> get props => [status];
}
