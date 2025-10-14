import 'package:bitrosh/chat/bloc/chat_bloc.dart';
import 'package:bitrosh/chat/bloc/chat_event.dart' as chat;
import 'package:bitrosh/chat/repository/chat_repository.dart';
import 'package:bitrosh/create_chat/model/created_chat.dart';
import 'package:bitrosh/exceptions/auth_exceptions.dart';
import 'package:bitrosh/main/model/chat_preview.dart';
import 'package:bitrosh/main/model/chat_with_user.dart';
import 'package:bitrosh/main/model/new_message.dart';
import 'package:bitrosh/main/repository/main_repository.dart';
import 'package:bitrosh/model/participant.dart';
import 'package:bitrosh/repository/participants_repository.dart';
import 'package:bitrosh/utils/localstorage_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../chat/model/chat_info.dart';
import '../../model/user_info.dart';
import '../model/chat_preview_example.dart';
import '../repository/changed_message_repository.dart';
import 'main_event.dart';
import 'main_state.dart';

class MainBloc extends Bloc<MainEvent, MainState> {
  final MainRepository mainRepository;
  final ParticipantsRepository participantsRepository;
  List<ChatPreview> _chatPreviews = [];
  ChatPreview? _currentChatPreview;
  final changeMessageRepository = ChangeMessageRepository();
  ChatBloc? _chatBloc;
  late User2 user;

  MainBloc(this.mainRepository, this.participantsRepository)
      : super(MainInitial()) {
    user = getUser();
    changeMessageRepository.connect(
      onMessageReceived: _onMessageReceived,
      onChangedChat: _onChangeChat,
      onChangedUser: _onChangeParticipant,
    );
    on<LoadChatsPreviewEvent>(_onLoadChatsPreview);
    on<SelectChatEvent>(_onSelectChat);
    on<LeaveChatEvent>(_onLeaveChat);
    on<FinishCreateChatEvent>(_onFinishCreateChat);
    on<NewMessageEvent>(_onNewMessageHandler);
    on<ChangedParticipantEvent>(_onChangedParticipantEvent);
    on<ChangedChatPreviewEvent>(_onChangedChatPreviewEvent);
  }

  // TODO: Исправить ошибку мнгновенного изменения этой радости
  void _onChangedParticipantEvent(
    ChangedParticipantEvent event,
    Emitter<MainState> emit,
  ) {
    final participant = event.chatWithParticipant.participant;
    final changedChatPreview = event.chatWithParticipant.chatPreview;
    final updatedChatPreview =
        _chatPreviews.firstWhere((c) => c.id == changedChatPreview.id);
    updatedChatPreview.participants = changedChatPreview.participants;
    _chatPreviews = [..._chatPreviews];
    final newChatPreview = _chatPreviews.firstWhere((c) => c.id == updatedChatPreview.id);
    if (_currentChatPreview?.id == updatedChatPreview.id) {
      _currentChatPreview = newChatPreview;
    }
    emit(MainChatPreviews(_chatPreviews, _currentChatPreview, _chatBloc, user));
    _chatBloc?.add(chat.ChangeParticipantsEvent(
        _currentChatPreview!, participant, event.operation));
  }

  // TODO: Исправить ошибку мнгновенного изменения этой радости
  void _onChangedChatPreviewEvent(
    ChangedChatPreviewEvent event,
    Emitter<MainState> emit,
  ) {
    final changedChatPreview = event.chatPreview;
    final operation = event.operation;
    if (operation == ChatOperations.updated) {
      final index = _chatPreviews.indexWhere((c) => c.id == changedChatPreview.id);
      _chatPreviews[index].title = changedChatPreview.title;
      _chatPreviews = [..._chatPreviews];
      final newChatPreview = _chatPreviews[index];
      if (_currentChatPreview?.id == newChatPreview.id) {
        _currentChatPreview = newChatPreview;
        _chatBloc?.add(chat.ChangeChatEvent(_currentChatPreview!));
      }
      emit(MainChatPreviews(_chatPreviews, _currentChatPreview, _chatBloc, user));
    }
    // switch (operation) {
    //   case ChatOperations.deleted:
    //     if (_currentChatPreview != null &&
    //         _currentChatPreview!.id == chatPreview.id) {
    //       _chatPreviews.removeWhere((c) => c.id == chatPreview.id);
    //       _currentChatPreview = null;
    //       _chatBloc?.close();
    //       _chatBloc = null;
    //       emit(MainChatPreviews(_chatPreviews, null, _chatBloc, user));
    //     }
    //     break;
    //   case ChatOperations.updated:
    //     final chatPreview2Update =
    //         _chatPreviews.firstWhere((c) => c.id == chatPreview.id);
    //     chatPreview2Update.title = chatPreview.title;
    //     if (_currentChatPreview?.id == chatPreview.id) {
    //       if (_chatBloc != null) {
    //         _chatBloc!.add(chat.ChangeChatEvent(chatPreview));
    //       }
    //     }
    //     // _chatPreviews.remove(chatPreview2Update);
    //     // _chatPreviews.add(chatPreview);
    //     break;
    //   case ChatOperations.created:
    //     _chatPreviews.add(chatPreview);
    //     break;
    // }
    // _chatPreviews = [..._chatPreviews];
    // if (_currentChatPreview != null) {
    //   _currentChatPreview =
    //       _chatPreviews.firstWhere((c) => c.id == _currentChatPreview!.id);
    // }
    // emit(MainChatPreviews(_chatPreviews, _currentChatPreview, _chatBloc, user));
  }

  Future<void> _onLoadChatsPreview(
    LoadChatsPreviewEvent event,
    Emitter<MainState> emit,
  ) async {
    emit(MainLoading());
    // _chatPreviews = getChatsExample();
    // emit(MainChatPreviews(_chatPreviews, null));

    try {
      final user = getUser();
      // _chatPreviews = await mainRepository.getChatPreviews(User().currentWorkspace!.name);
      _chatPreviews =
          await mainRepository.getChatPreviews(user.currentWorkspace!.name);
      emit(MainChatPreviews(_chatPreviews, null, null, user));
    } on AuthException catch (e, stackTrace) {
      print(e);
      print(stackTrace);
      emit(MainAuthError());
    } on ServerException catch (e, stackTrace) {
      print(e);
      print(stackTrace);
      emit(MainError(e.toString()));
    } catch (e, stackTrace) {
      print(e);
      print(stackTrace);
      emit(MainError(e.toString()));
    }
  }

  void _onSelectChat(SelectChatEvent event, Emitter<MainState> emit) {
    // emit(MainChatPreviews(_chatPreviews, null, null));
    // _chatBloc!.close();
    _currentChatPreview = event.chatPreview;
    _chatBloc = ChatBloc(ChatRepository(), _currentChatPreview!);
    emit(MainChatPreviews(_chatPreviews, _currentChatPreview, _chatBloc, user));
  }

  void _onLeaveChat(LeaveChatEvent event, Emitter<MainState> emit) {
    _currentChatPreview = null;
    _chatBloc!.close();
    _chatBloc = null;
    emit(MainChatPreviews(_chatPreviews, _currentChatPreview, _chatBloc, user));
  }

  Future<void> _onFinishCreateChat(
    FinishCreateChatEvent event,
    Emitter<MainState> emit,
  ) async {
    final status = event.status;

    if (status is CreateChatError) {
      emit(MainError(status.errorMessage));
    } else if (status is CreateChatCancel) {
      emit(MainChatPreviews(
          _chatPreviews, _currentChatPreview, _chatBloc, user));
    } else if (status is CreateChatOk) {
      await _handleCreateChatSuccess(status, emit);
    }
  }

  Future<void> _handleCreateChatSuccess(
    CreateChatOk status,
    Emitter<MainState> emit,
  ) async {
    try {
      final createdChat = status.chat;
      final newChatPreview = await _createChatPreview(createdChat);

      _chatPreviews.insert(0, newChatPreview);
      _currentChatPreview = newChatPreview;
      _chatBloc = ChatBloc(ChatRepository(), _currentChatPreview!);
      emit(MainChatPreviews(
          _chatPreviews, _currentChatPreview, _chatBloc, user));
    } catch (e, stackTrace) {
      print(e);
      print(stackTrace);
      emit(MainError(e.toString()));
    }
  }

  Future<ChatPreview> _createChatPreview(CreatedChat createdChat) async {
    if (createdChat.type == ChatType.GROUP) {
      return await mainRepository.createGroupChat(
        createdChat.title!,
        createdChat.participantsId!,
      );
    } else {
      return await mainRepository.createPrivateChat(
        createdChat.participantsId!.first,
      );
    }
  }

  void _onMessageReceived(NewMessage newMessage) {
    add(NewMessageEvent(newMessage));
  }

  void _onChangeChat(ChatPreview chatPreview, ChatOperations operation) {
    add(ChangedChatPreviewEvent(chatPreview, operation));
  }

  void _onChangeParticipant(
      ChatWithUser chatWithUser, ParticipantOperation operation) {
    add(ChangedParticipantEvent(chatWithUser, operation));
  }

  void _onNewMessageHandler(
    NewMessageEvent event,
    Emitter<MainState> emit,
  ) {
    final newMessage = event.newMessage;
    final message = newMessage.message;
    if (newMessage.status == NewMessageStatus.created) {
      final index = _chatPreviews.indexWhere((cp) => cp.id == message.chatId);
      if (index != -1) {
        // Создаем обновленный ChatPreview
        final updatedPreview = _chatPreviews[index].copyWith(
          lastMessageText: message.textContent ?? message.fileName!,
          lastMessageSenderId: message.sender.id,
          lastMessageTime: message.createdAt,
        );
        // Создаем новый список чатов
        _chatPreviews = List.from(_chatPreviews)
          ..[index] = updatedPreview
          ..sort();
      }
    }

    if (_currentChatPreview?.id == message.chatId) {
      _chatBloc?.add(chat.NewMessageEvent(newMessage));
    }

    emit(MainChatPreviews(
        List.from(_chatPreviews), _currentChatPreview, _chatBloc, user));
  }

  @override
  Future<void> close() {
    _chatBloc?.close();
    changeMessageRepository.disconnect();
    return super.close();
  }
}
