import 'package:bitrosh/create_chat/bloc/create_chat_event.dart';
import 'package:bitrosh/create_chat/model/created_chat.dart';
import 'package:bitrosh/main/model/chat_preview.dart';
import 'package:bitrosh/repository/participants_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'create_chat_state.dart';

class CreateChatBloc extends Bloc<CreateChatEvent, CreateChatState> {
  final ParticipantsRepository participantsRepository;
  late final CreatedChat _createdChat;

  // CreateChatBloc(this.participantsRepository) : super(ChatTypeSelection()) {
  //   on<ChatTypeSelectedEvent>(_onChatTypeSelected);
  //   on<GroupChatSettingsSetEvent>(_onGroupChatSettingsSet);
  //   on<PrivateChatSettingsSetEvent>(_onPrivateChatSettingsSet);
  //   on<CancelCreateChatEvent>(_onCancelCreateChat);
  // }

  CreateChatBloc(this.participantsRepository) : super(CreateChatLoading()) {
    on<InitialEvent>(_initial);
    on<ChatTypeSelectedEvent>(_onChatTypeSelected);
    on<GroupChatSettingsSetEvent>(_onGroupChatSettingsSet);
    on<PrivateChatSettingsSetEvent>(_onPrivateChatSettingsSet);
    on<CancelCreateChatEvent>(_onCancelCreateChat);
  }

  Future<void> _initial(
    InitialEvent event,
    Emitter<CreateChatState> emit,
  ) async {
    emit(CreateChatLoading());
    try {
      final isParticipantsWithoutPrivateChat =
      await participantsRepository.isParticipantsWithoutPrivateChat();
      if (isParticipantsWithoutPrivateChat) {
        emit(SelectingChatState());
      } else {
        final (_, participants) = await participantsRepository
            .getWorkspaceParticipants();
        emit(GroupChatSettings(participants));
      }
    } catch (e, stackTrace) {
      print(e);
      print(stackTrace);
      emit(const CreateChatExit(CreateChatError('Произошла ошибка при создании чата')));
    }
  }

  Future<void> _onChatTypeSelected(
    ChatTypeSelectedEvent event,
    Emitter<CreateChatState> emit,
  ) async {
    emit(CreateChatLoading());
    _createdChat = CreatedChat(event.chatType);

    try {
      if (event.chatType == ChatType.PRIVATE) {
        final (_, participants) =
            await participantsRepository.getParticipantsWithoutPrivateChat();
        emit(PrivateChatSettings(participants));
      } else {
        final (_, participants) =
            await participantsRepository.getWorkspaceParticipants();
        emit(GroupChatSettings(participants));
      }
    } catch (e, stackTrace) {
      print(e);
      print(stackTrace);
      // TODO: добавить логику обработки ошибки
      final error = CreateChatError(e.toString());
      emit(CreateChatExit(error));
    }
  }

  void _onGroupChatSettingsSet(
    GroupChatSettingsSetEvent event,
    Emitter<CreateChatState> emit,
  ) {
    _createdChat.title = event.title;
    _createdChat.participantsId =
        event.participants.map((participant) => participant.id).toList();
    emit(CreateChatExit(CreateChatOk(_createdChat)));
  }

  void _onPrivateChatSettingsSet(
    PrivateChatSettingsSetEvent event,
    Emitter<CreateChatState> emit,
  ) {
    _createdChat.participantsId = [event.participant.id];
    emit(CreateChatExit(CreateChatOk(_createdChat)));
  }

  void _onCancelCreateChat(
    CancelCreateChatEvent event,
    Emitter<CreateChatState> emit,
  ) {
    emit(CreateChatExit(CreateChatCancel()));
  }
}
