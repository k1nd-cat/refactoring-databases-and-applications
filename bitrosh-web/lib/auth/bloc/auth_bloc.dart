import 'package:bitrosh/exceptions/auth_exceptions.dart';
import 'package:bitrosh/repository/user_info_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../model/user_info.dart';
import '../../utils/localstorage_manager.dart';
import '../repository/auth_repository.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository authRepository;
  final UserInfoRepository userInfoRepository;

  AuthBloc(this.authRepository, this.userInfoRepository)
      : super(AuthInitial()) {
    on<CheckAuthEvent>((event, emit) async {
      emit(AuthLoading());
      try {
        final token = await getToken();
        if (token == null) {
          emit(Unauthenticated());
        } else {
          try {
            final userInfo = await userInfoRepository.getUserInfo();
            // final user = User()..fromUserInfo(userInfo);
            final user = User2.fromUserInfo(userInfo);
            saveUser(user);
            if (user.currentWorkspace == null) {
              final (_, workspaces) =
                  await userInfoRepository.getUserWorkspaces();
              emit(WorkspaceInitial(workspaces));
            } else {
              emit(Authenticated());
            }
          } catch (e, stackTrace) {
            print(e);
            print(stackTrace);
            emit(Unauthenticated());
          }
        }
      } catch (e, stackTrace) {
        print(e);
        print(stackTrace);
        emit(AuthError(e.toString()));
      }
      // //   TODO: Убрать переход на главный экран без аутентификации
      //   emit(Authenticated());
    });

    on<LoginEvent>((event, emit) async {
      emit(AuthLoading());
      try {
        final (token, userInfo) =
            await authRepository.signIn(event.username, event.password);
        // final user = User()..fromUserInfo(userInfo);
        final user = User2.fromUserInfo(userInfo);
        saveUser(user);
        saveToken(token);
        if (user.currentWorkspace == null) {
          final (_, workspaces) = await userInfoRepository.getUserWorkspaces();
          emit(WorkspaceInitial(workspaces));
        } else {
          emit(Authenticated());
        }
      } on AuthException catch (e, stackTrace) {
        print(e);
        print(stackTrace);
        emit(AuthFailed(e.toString()));
      } catch (e, stackTrace) {
        print(e);
        print(stackTrace);
        emit(AuthError(e.toString()));
      }
    });

    on<CheckWorkspaceEvent>((event, emit) async {
      emit(AuthLoading());
      final workspaceName = event.workspaceName;
      try {
        userInfoRepository.setWorkspace(workspaceName);
        emit(Authenticated());
      } catch (e, stackTrace) {
        print(e);
        print(stackTrace);
        emit(AuthError(e.toString()));
      }
    });
  }
}
