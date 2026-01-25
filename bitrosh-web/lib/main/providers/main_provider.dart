import 'package:flutter/foundation.dart';

import 'package:bitrosh/chat/providers/chat_provider.dart';
import 'package:bitrosh/chat/repository/chat_repository.dart';
import 'package:bitrosh/create_chat/model/created_chat.dart';
import 'package:bitrosh/exceptions/auth_exceptions.dart';
import 'package:bitrosh/main/model/chat_preview.dart';
import 'package:bitrosh/main/model/chat_with_user.dart';
import 'package:bitrosh/main/model/new_message.dart';
import 'package:bitrosh/main/repository/changed_message_repository.dart';
import 'package:bitrosh/main/repository/main_repository.dart';
import 'package:bitrosh/model/participant.dart';
import 'package:bitrosh/repository/participants_repository.dart';
import 'package:bitrosh/repository/user_info_repository.dart';
import 'package:bitrosh/utils/localstorage_manager.dart';

import '../../model/user_info.dart';

enum MainViewState {
  initial,
  loading,
  loaded,
  error,
  authError,
}

class MainProvider with ChangeNotifier {
  final MainRepository mainRepository;
  final ParticipantsRepository participantsRepository;
  final ChangeMessageRepository changeMessageRepository = ChangeMessageRepository();
  final UserInfoRepository userInfoRepository;

  MainViewState _state = MainViewState.initial;
  MainViewState get state => _state;

  List<ChatPreview> _chatPreviews = [];
  List<ChatPreview> get chatPreviews => _chatPreviews;

  ChatPreview? _currentChatPreview;
  ChatPreview? get currentChatPreview => _currentChatPreview;

  ChatProvider? _chatProvider;
  ChatProvider? get chatProvider => _chatProvider;

  User? _user;
  User? get user => _user;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  MainProvider(this.mainRepository, this.participantsRepository, this.userInfoRepository) {
    _user = getUser();
    _initializeWebSocket();
  }

  void _initializeWebSocket() {
    changeMessageRepository.connect(
      onMessageReceived: _onMessageReceived,
      onChangedChat: _onChangeChat,
      onChangedUser: _onChangeParticipant,
    );
  }

  Future<void> loadChatsPreview() async {
    _state = MainViewState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = getUser();
      _chatPreviews = await mainRepository.getChatPreviews(user.currentWorkspace!.name);
      _state = MainViewState.loaded;
      notifyListeners();
    } on AuthException catch (e, stackTrace) {
      print(e);
      print(stackTrace);
      _state = MainViewState.authError;
      notifyListeners();
    } on ServerException catch (e, stackTrace) {
      print(e);
      print(stackTrace);
      _errorMessage = e.message ?? 'Ошибка при загрузке чатов';
      _state = MainViewState.error;
      notifyListeners();
    } catch (e, stackTrace) {
      print(e);
      print(stackTrace);
      // Извлекаем сообщение об ошибке, убирая префикс "Exception: "
      String errorMsg = e.toString();
      if (errorMsg.startsWith('Exception: ')) {
        errorMsg = errorMsg.substring(11);
      }
      _errorMessage = errorMsg.isNotEmpty ? errorMsg : 'Ошибка при загрузке чатов';
      _state = MainViewState.error;
      notifyListeners();
    }
  }

  void selectChat(ChatPreview chatPreview) {
    if (_currentChatPreview?.id == chatPreview.id) return;

    _currentChatPreview = chatPreview;
    _chatProvider = ChatProvider(ChatRepository(), _currentChatPreview!);
    notifyListeners();
  }

  void leaveChat() {
    _currentChatPreview = null;
    _chatProvider = null;
    notifyListeners();
  }

  Future<void> finishCreateChat(CreateChatStatus status) async {
    if (status is CreateChatError) {
      _errorMessage = status.errorMessage;
      _state = MainViewState.error;
      notifyListeners();
    } else if (status is CreateChatCancel) {
      // Do nothing, just return to current state
      notifyListeners();
    } else if (status is CreateChatOk) {
      await _handleCreateChatSuccess(status);
    }
  }

  Future<void> _handleCreateChatSuccess(CreateChatOk status) async {
    try {
      final createdChat = status.chat;
      final newChatPreview = await _createChatPreview(createdChat);

      _chatPreviews.insert(0, newChatPreview);
      _currentChatPreview = newChatPreview;
      _chatProvider = ChatProvider(ChatRepository(), _currentChatPreview!);
      _state = MainViewState.loaded;
      
      // Use Future.microtask to defer notifyListeners() to avoid _dirty assertion error
      // This ensures the provider is fully initialized before widget tree rebuilds
      Future.microtask(() {
        notifyListeners();
      });
    } on ServerException catch (e, stackTrace) {
      print(e);
      print(stackTrace);
      _errorMessage = e.message ?? 'Ошибка при создании чата';
      _state = MainViewState.error;
      Future.microtask(() {
        notifyListeners();
      });
    } catch (e, stackTrace) {
      print(e);
      print(stackTrace);
      // Извлекаем сообщение об ошибке, убирая префикс "Exception: "
      String errorMsg = e.toString();
      if (errorMsg.startsWith('Exception: ')) {
        errorMsg = errorMsg.substring(11);
      }
      _errorMessage = errorMsg.isNotEmpty ? errorMsg : 'Ошибка при создании чата';
      _state = MainViewState.error;
      Future.microtask(() {
        notifyListeners();
      });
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
    final message = newMessage.message;
    if (newMessage.status == NewMessageStatus.created) {
      final index = _chatPreviews.indexWhere((cp) => cp.id == message.chatId);
      if (index != -1) {
        final updatedPreview = _chatPreviews[index].copyWith(
          lastMessageText: message.textContent ?? message.fileName!,
          lastMessageSenderId: message.sender.id,
          lastMessageTime: message.createdAt,
        );
        _chatPreviews = List.from(_chatPreviews)
          ..[index] = updatedPreview
          ..sort();
      }
    }

    if (_currentChatPreview?.id == message.chatId) {
      _chatProvider?.handleNewMessage(newMessage);
    }

    notifyListeners();
  }

  void _onChangeChat(ChatPreview chatPreview, ChatOperations operation) {
    if (operation == ChatOperations.updated) {
      final index = _chatPreviews.indexWhere((c) => c.id == chatPreview.id);
      if (index != -1) {
        _chatPreviews[index].title = chatPreview.title;
        _chatPreviews = [..._chatPreviews];
        final newChatPreview = _chatPreviews[index];
        if (_currentChatPreview?.id == newChatPreview.id) {
          _currentChatPreview = newChatPreview;
          _chatProvider?.changeChat(_currentChatPreview!);
        }
      }
    }
    notifyListeners();
  }

  void _onChangeParticipant(ChatWithUser chatWithUser, ParticipantOperation operation) {
    final participant = chatWithUser.participant;
    final changedChatPreview = chatWithUser.chatPreview;
    final updatedChatPreview = _chatPreviews.firstWhere((c) => c.id == changedChatPreview.id);
    updatedChatPreview.participants = changedChatPreview.participants;
    _chatPreviews = [..._chatPreviews];
    final newChatPreview = _chatPreviews.firstWhere((c) => c.id == updatedChatPreview.id);
    if (_currentChatPreview?.id == updatedChatPreview.id) {
      _currentChatPreview = newChatPreview;
    }
    _chatProvider?.changeParticipants(newChatPreview, participant, operation);
    notifyListeners();
  }

  @override
  void dispose() {
    _chatProvider = null;
    changeMessageRepository.disconnect();
    super.dispose();
  }

  Future<void> switchWorkspace(String workspaceName) async {
    try {
      await userInfoRepository.setWorkspace(workspaceName);
      // Обновляем информацию о пользователе
      final userInfo = await userInfoRepository.getUserInfo();
      final user = User.fromUserInfo(userInfo);
      saveUser(user);
      _user = user;
      // Закрываем текущий чат
      _currentChatPreview = null;
      _chatProvider = null;
      // Перезагружаем список чатов
      await loadChatsPreview();
    } catch (e, stackTrace) {
      print(e);
      print(stackTrace);
      // Извлекаем сообщение об ошибке
      String errorMsg = e.toString();
      if (errorMsg.startsWith('Exception: ')) {
        errorMsg = errorMsg.substring(11);
      }
      _errorMessage = errorMsg.isNotEmpty ? errorMsg : 'Ошибка при переключении рабочего пространства';
      _state = MainViewState.error;
      notifyListeners();
    }
  }

  Future<Workspace?> createWorkspace(String name, String title) async {
    try {
      final workspace = await userInfoRepository.createWorkspace(name, title);
      return workspace;
    } catch (e, stackTrace) {
      print(e);
      print(stackTrace);
      // Извлекаем сообщение об ошибке
      String errorMsg = e.toString();
      if (errorMsg.startsWith('Exception: ')) {
        errorMsg = errorMsg.substring(11);
      }
      _errorMessage = errorMsg.isNotEmpty ? errorMsg : 'Ошибка при создании рабочего пространства';
      notifyListeners();
      return null;
    }
  }
}
