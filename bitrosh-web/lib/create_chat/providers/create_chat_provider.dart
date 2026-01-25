import 'package:bitrosh/create_chat/model/created_chat.dart';
import 'package:bitrosh/main/model/chat_preview.dart';
import 'package:bitrosh/model/participant.dart';
import 'package:bitrosh/repository/participants_repository.dart';
import 'package:bitrosh/utils/localstorage_manager.dart';
import 'package:flutter/foundation.dart';

enum CreateChatViewState {
  loading,
  selectingChatType,
  privateChatSettings,
  groupChatSettings,
}

class CreateChatProvider with ChangeNotifier {
  final ParticipantsRepository participantsRepository;

  CreateChatViewState _state = CreateChatViewState.loading;
  CreateChatViewState get state => _state;

  List<Participant> _participants = [];
  List<Participant> get participants => _participants;

  CreatedChat? _createdChat;
  CreatedChat? get createdChat => _createdChat;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  CreateChatStatus? _result;
  CreateChatStatus? get result => _result;

  CreateChatProvider(this.participantsRepository);

  Future<void> initialize() async {
    _state = CreateChatViewState.loading;
    _errorMessage = null;
    _result = null;
    notifyListeners();

    try {
      final isParticipantsWithoutPrivateChat =
          await participantsRepository.isParticipantsWithoutPrivateChat();
      if (isParticipantsWithoutPrivateChat) {
        _state = CreateChatViewState.selectingChatType;
      } else {
        final (_, participants) =
            await participantsRepository.getWorkspaceParticipants();
        _participants = _filterCurrentUser(participants);
        _state = CreateChatViewState.groupChatSettings;
      }
      notifyListeners();
    } catch (e, stackTrace) {
      print(e);
      print(stackTrace);
      _errorMessage = 'Произошла ошибка при создании чата';
      notifyListeners();
    }
  }

  Future<void> selectChatType(ChatType chatType) async {
    _state = CreateChatViewState.loading;
    _errorMessage = null;
    _createdChat = CreatedChat(chatType);
    notifyListeners();

    try {
      if (chatType == ChatType.PRIVATE) {
        final (_, participants) =
            await participantsRepository.getParticipantsWithoutPrivateChat();
        _participants = _filterCurrentUser(participants);
        _state = CreateChatViewState.privateChatSettings;
      } else {
        final (_, participants) =
            await participantsRepository.getWorkspaceParticipants();
        _participants = _filterCurrentUser(participants);
        _state = CreateChatViewState.groupChatSettings;
      }
      notifyListeners();
    } catch (e, stackTrace) {
      print(e);
      print(stackTrace);
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  void finishGroupChat(String title, List<Participant> selectedParticipants) {
    if (_createdChat == null || selectedParticipants.isEmpty) return;
    _createdChat!.title = title;
    _createdChat!.participantsId =
        selectedParticipants.map((participant) => participant.id).toList();
    _result = CreateChatOk(_createdChat!);
    notifyListeners();
  }

  void finishPrivateChat(Participant participant) {
    if (_createdChat == null) return;
    _createdChat!.participantsId = [participant.id];
    _result = CreateChatOk(_createdChat!);
    notifyListeners();
  }

  void cancel() {
    _result = CreateChatCancel();
    notifyListeners();
  }

  /// Filters out the current logged-in user from the participants list
  List<Participant> _filterCurrentUser(List<Participant> participants) {
    try {
      final currentUser = getUser();
      return participants.where((participant) => participant.id != currentUser.id).toList();
    } catch (e) {
      // If getUser() fails, return original list
      print('Error getting current user: $e');
      return participants;
    }
  }
}
