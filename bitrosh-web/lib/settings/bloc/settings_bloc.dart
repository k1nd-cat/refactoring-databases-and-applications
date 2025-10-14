import 'package:bitrosh/settings/bloc/settings_event.dart';
import 'package:bitrosh/settings/bloc/settings_state.dart';
import 'package:bitrosh/utils/localstorage_manager.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  SettingsBloc() : super(SettingsInitial()) {
    on<LogoutEvent>((event, emit) async {
      removeUser();
      await removeToken();
      emit(LogoutState());
    });
  }
}