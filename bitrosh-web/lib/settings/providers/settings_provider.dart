import 'package:bitrosh/model/participant.dart';
import 'package:bitrosh/repository/user_info_repository.dart';
import 'package:bitrosh/utils/localstorage_manager.dart' as storage;
import 'package:flutter/foundation.dart';

class SettingsProvider with ChangeNotifier {
  bool _isLoggingOut = false;
  bool _shouldNavigateToLogin = false;
  
  bool _isLoadingUsers = false;
  List<Participant> _workspaceUsers = [];
  String? _errorMessage;
  
  final UserInfoRepository userInfoRepository = UserInfoRepository();
  
  bool get isLoggingOut => _isLoggingOut;
  bool get shouldNavigateToLogin => _shouldNavigateToLogin;
  bool get isLoadingUsers => _isLoadingUsers;
  List<Participant> get workspaceUsers => _workspaceUsers;
  String? get errorMessage => _errorMessage;

  Future<void> logout() async {
    _isLoggingOut = true;
    notifyListeners();

    try {
      storage.removeUser();
      await storage.removeToken();
      _isLoggingOut = false;
      _shouldNavigateToLogin = true;
      notifyListeners();
    } catch (e) {
      _isLoggingOut = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> loadWorkspaceUsers(String workspaceName) async {
    _isLoadingUsers = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final (_, users) = await userInfoRepository.getWorkspaceUsers(workspaceName);
      _workspaceUsers = users;
      _isLoadingUsers = false;
      notifyListeners();
    } catch (e) {
      _isLoadingUsers = false;
      String errorMsg = e.toString();
      if (errorMsg.startsWith('Exception: ')) {
        errorMsg = errorMsg.substring(11);
      }
      _errorMessage = errorMsg;
      notifyListeners();
    }
  }

  Future<bool> inviteUser(String workspaceName, String username, String role) async {
    _errorMessage = null;
    notifyListeners();

    try {
      await userInfoRepository.inviteUserToWorkspace(workspaceName, username, role);
      // Reload users list
      await loadWorkspaceUsers(workspaceName);
      return true;
    } catch (e) {
      String errorMsg = e.toString();
      if (errorMsg.startsWith('Exception: ')) {
        errorMsg = errorMsg.substring(11);
      }
      _errorMessage = errorMsg;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateUserRole(String workspaceName, String username, String role) async {
    _errorMessage = null;
    notifyListeners();

    try {
      await userInfoRepository.updateWorkspaceUserRole(workspaceName, username, role);
      // Reload users list
      await loadWorkspaceUsers(workspaceName);
      return true;
    } catch (e) {
      String errorMsg = e.toString();
      if (errorMsg.startsWith('Exception: ')) {
        errorMsg = errorMsg.substring(11);
      }
      _errorMessage = errorMsg;
      notifyListeners();
      return false;
    }
  }

  Future<bool> removeUser(String workspaceName, String username) async {
    _errorMessage = null;
    notifyListeners();

    try {
      await userInfoRepository.removeUserFromWorkspace(workspaceName, username);
      // Reload users list
      await loadWorkspaceUsers(workspaceName);
      return true;
    } catch (e) {
      String errorMsg = e.toString();
      if (errorMsg.startsWith('Exception: ')) {
        errorMsg = errorMsg.substring(11);
      }
      _errorMessage = errorMsg;
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
