import 'package:bitrosh/auth/repository/auth_repository.dart';
import 'package:bitrosh/auth/auth_screen.dart';
import 'package:bitrosh/kanban/board_screen.dart';
import 'package:bitrosh/main/main_screen.dart';
import 'package:bitrosh/main/repository/main_repository.dart';
import 'package:bitrosh/repository/user_info_repository.dart';
import 'package:bitrosh/repository/participants_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';

import 'auth/bloc/auth_bloc.dart';
import 'kanban/board_provider.dart';
import 'main/bloc/main_bloc.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => BoardProvider(),
      child: const BiTroshApp(),
    ),
  );
}

class BiTroshApp extends StatelessWidget {
  const BiTroshApp({super.key});

  @override
  Widget build(BuildContext context) {
    final userInfoRepository = UserInfoRepository();
    final participantsRepository = ParticipantsRepository();
    return MaterialApp(
      title: 'BiTrosh',
      theme: ThemeData(
        appBarTheme: const AppBarTheme(
          backgroundColor: Color.fromRGBO(79, 79, 81, 1),
          titleTextStyle:
              TextStyle(color: Color.fromRGBO(214, 214, 214, 1), fontSize: 20),
        ),
        scaffoldBackgroundColor: const Color.fromRGBO(44, 43, 48, 1),

        textTheme: const TextTheme(
          bodyLarge: TextStyle(
            color: Color.fromRGBO(214, 214, 214, 1),
          ),
          bodyMedium: TextStyle(
            color: Color.fromRGBO(214, 214, 214, 1),
          ),
          bodySmall: TextStyle(
            color: Color.fromRGBO(214, 214, 214, 1),
          ),
          titleLarge: TextStyle(
            color: Color.fromRGBO(214, 214, 214, 1),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color.fromRGBO(242, 196, 206, 1),
            side: const BorderSide(
                color: Color.fromRGBO(242, 196, 206, 1), width: 1),
            minimumSize: const Size(300, 54),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            foregroundColor: const Color.fromRGBO(44, 43, 48, 1),
            minimumSize: const Size(300, 54),
            backgroundColor: const Color.fromRGBO(242, 196, 206, 1),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: const Color.fromRGBO(242, 196, 206, 0.8),
            disabledForegroundColor: const Color.fromRGBO(242, 196, 206, 0.4),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          errorStyle: const TextStyle(color: Color.fromRGBO(89, 49, 49, 1.0)),
          enabledBorder: OutlineInputBorder(
            borderSide: const BorderSide(
                color: Color.fromRGBO(242, 196, 206, 1), width: 1.0),
            borderRadius: BorderRadius.circular(3.0),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: const BorderSide(
                color: Color.fromRGBO(242, 196, 206, 1), width: 1.0),
            borderRadius: BorderRadius.circular(3.0),
          ),
          errorBorder: OutlineInputBorder(
            borderSide: const BorderSide(
                color: Color.fromRGBO(89, 49, 49, 1.0), width: 1.0),
            borderRadius: BorderRadius.circular(3.0),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderSide: const BorderSide(
                color: Color.fromRGBO(89, 49, 49, 1.0), width: 1.0),
            borderRadius: BorderRadius.circular(3.0),
          ),
        ),
        dialogTheme: DialogTheme(
          backgroundColor: const Color.fromRGBO(44, 43, 48, 1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.0),
          ),
          elevation: 16.0,
          titleTextStyle: const TextStyle(
            color: Color.fromRGBO(214, 214, 214, 1),
            fontSize: 20.0,
            fontWeight: FontWeight.normal,
          ),
          contentTextStyle: const TextStyle(
            color: Color.fromRGBO(214, 214, 214, 1),
            // fontSize: 16.0,
          ),
        ),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => BlocProvider(
              create: (context) =>
                  AuthBloc(AuthRepository(), userInfoRepository),
              child: const AuthScreen(),
            ),
        '/main': (context) => BlocProvider(
              create: (context) =>
                  MainBloc(MainRepository(), participantsRepository),
              child: const MainScreen(),
            ),
      },
    );
  }
}
