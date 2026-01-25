import 'package:bitrosh/exceptions/auth_exceptions.dart';
import 'package:bitrosh/model/user_info.dart';
import 'package:bitrosh/repository/user_info_repository.dart';
import 'package:bitrosh/utils/localstorage_manager.dart';
import 'package:flutter/foundation.dart';
import '../auth/repository/auth_repository.dart';

enum AuthStatus {
  initial,
  loading,
  authenticated,
  unauthenticated,
  workspaceSelection,
  error,
}

class AuthProvider with ChangeNotifier {
  final AuthRepository authRepository;
  final UserInfoRepository userInfoRepository;

  AuthStatus _status = AuthStatus.initial;
  String? _errorMessage;
  List<Workspace>? _workspaces;
  User? _user;

  AuthProvider(this.authRepository, this.userInfoRepository);

  AuthStatus get status => _status;
  String? get errorMessage => _errorMessage;
  List<Workspace>? get workspaces => _workspaces;
  User? get user => _user;

  Future<void> checkAuth() async {
    _status = AuthStatus.loading;
    notifyListeners();

    try {
      final token = await getToken();
      if (token == null) {
        _status = AuthStatus.unauthenticated;
        notifyListeners();
        return;
      }

      try {
        final userInfo = await userInfoRepository.getUserInfo();
        final user = User.fromUserInfo(userInfo);
        saveUser(user);
        _user = user;

        if (user.currentWorkspace == null) {
          final (_, workspaces) = await userInfoRepository.getUserWorkspaces();
          _workspaces = workspaces;
          
          // Проверяем наличие workspace "default" и автоматически выбираем его
          final defaultWorkspaceIndex = workspaces.indexWhere((ws) => ws.name == 'default');
          
          if (defaultWorkspaceIndex != -1) {
            // Найден workspace "default", автоматически выбираем его
            await selectWorkspace(workspaces[defaultWorkspaceIndex].name);
          } else {
            // Workspace "default" не найден, показываем форму выбора
            _status = AuthStatus.workspaceSelection;
          }
        } else {
          _status = AuthStatus.authenticated;
        }
      } catch (e, stackTrace) {
        print(e);
        print(stackTrace);
        // Если ошибка авторизации, очищаем токен и пользователя
        String errorMsg = e.toString();
        if (errorMsg.contains('Ошибка авторизации') || errorMsg.contains('401')) {
          await removeToken();
          removeUser();
        }
        _status = AuthStatus.unauthenticated;
      }
    } catch (e, stackTrace) {
      print(e);
      print(stackTrace);
      // Если ошибка авторизации, очищаем токен и пользователя
      String errorMsg = e.toString();
      if (errorMsg.contains('Ошибка авторизации') || errorMsg.contains('401')) {
        await removeToken();
        removeUser();
      }
      _errorMessage = e.toString();
      _status = AuthStatus.error;
    }
    notifyListeners();
  }

  Future<void> login(String username, String password) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final (token, userInfo) = await authRepository.signIn(username, password);
      final user = User.fromUserInfo(userInfo);
      saveUser(user);
      saveToken(token);
      _user = user;

      if (user.currentWorkspace == null) {
        final (_, workspaces) = await userInfoRepository.getUserWorkspaces();
        _workspaces = workspaces;
        
        // Проверяем наличие workspace "default" и автоматически выбираем его
        final defaultWorkspaceIndex = workspaces.indexWhere((ws) => ws.name == 'default');
        
        if (defaultWorkspaceIndex != -1) {
          // Найден workspace "default", автоматически выбираем его
          await selectWorkspace(workspaces[defaultWorkspaceIndex].name);
        } else {
          // Workspace "default" не найден, показываем форму выбора
          _status = AuthStatus.workspaceSelection;
        }
      } else {
        _status = AuthStatus.authenticated;
      }
    } on AuthException catch (e, stackTrace) {
      print(e);
      print(stackTrace);
      _errorMessage = e.message ?? 'Ошибка при входе в систему';
      _status = AuthStatus.error;
    } catch (e, stackTrace) {
      print(e);
      print(stackTrace);
      // Извлекаем сообщение об ошибке
      String errorMsg = e.toString();
      if (errorMsg.startsWith('Exception: ')) {
        errorMsg = errorMsg.substring(11);
      }
      _errorMessage = errorMsg.isNotEmpty ? errorMsg : 'Ошибка при входе в систему';
      _status = AuthStatus.error;
    }
    notifyListeners();
  }

  Future<void> signUp(String username, String password) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final (token, userInfo) = await authRepository.signUp(username, password);
      final user = User.fromUserInfo(userInfo);
      saveUser(user);
      saveToken(token);
      _user = user;

      if (user.currentWorkspace == null) {
        final (_, workspaces) = await userInfoRepository.getUserWorkspaces();
        _workspaces = workspaces;
        
        // Проверяем наличие workspace "default" и автоматически выбираем его
        final defaultWorkspaceIndex = workspaces.indexWhere((ws) => ws.name == 'default');
        
        if (defaultWorkspaceIndex != -1) {
          // Найден workspace "default", автоматически выбираем его
          await selectWorkspace(workspaces[defaultWorkspaceIndex].name);
        } else {
          // Workspace "default" не найден, показываем форму выбора
          _status = AuthStatus.workspaceSelection;
        }
      } else {
        _status = AuthStatus.authenticated;
      }
    } on AuthException catch (e, stackTrace) {
      print(e);
      print(stackTrace);
      _errorMessage = e.message ?? e.toString();
      _status = AuthStatus.error;
    } catch (e, stackTrace) {
      print(e);
      print(stackTrace);
      _errorMessage = e.toString();
      _status = AuthStatus.error;
    }
    notifyListeners();
  }

  Future<void> selectWorkspace(String workspaceName) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      await userInfoRepository.setWorkspace(workspaceName);
      // После успешного выбора, обновляем информацию о пользователе
      final userInfo = await userInfoRepository.getUserInfo();
      final user = User.fromUserInfo(userInfo);
      saveUser(user);
      _user = user;
      _status = AuthStatus.authenticated;
    } catch (e, stackTrace) {
      print(e);
      print(stackTrace);
      // Извлекаем сообщение об ошибке, убирая префикс "Exception: "
      String errorMsg = e.toString();
      if (errorMsg.startsWith('Exception: ')) {
        errorMsg = errorMsg.substring(11);
      }
      // Если ошибка авторизации, очищаем токен и пользователя
      if (errorMsg.contains('Ошибка авторизации') || errorMsg.contains('401')) {
        await removeToken();
        removeUser();
        _status = AuthStatus.unauthenticated;
      } else {
        _errorMessage = errorMsg.isNotEmpty ? errorMsg : 'Ошибка при выборе рабочего пространства';
        // Если есть список workspace, возвращаемся к выбору workspace
        // Если нет - показываем ошибку
        if (_workspaces != null && _workspaces!.isNotEmpty) {
          _status = AuthStatus.workspaceSelection;
        } else {
          _status = AuthStatus.error;
        }
      }
    }
    notifyListeners();
  }

  Future<Workspace?> createWorkspace(String name, String title) async {
    try {
      final workspace = await userInfoRepository.createWorkspace(name, title);
      // Обновляем список workspace
      final (_, workspaces) = await userInfoRepository.getUserWorkspaces();
      _workspaces = workspaces;
      notifyListeners();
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

  void clearError() {
    _errorMessage = null;
    if (_status == AuthStatus.error) {
      _status = AuthStatus.unauthenticated;
    }
    notifyListeners();
  }
}

