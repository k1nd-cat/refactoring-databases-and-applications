import 'package:bitrosh/auth/auth_screen.dart';
import 'package:bitrosh/auth/repository/auth_repository.dart';
import 'package:bitrosh/main/main_screen.dart';
import 'package:bitrosh/main/providers/main_provider.dart';
import 'package:bitrosh/main/repository/main_repository.dart';
import 'package:bitrosh/providers/auth_provider.dart';
import 'package:bitrosh/repository/participants_repository.dart';
import 'package:bitrosh/repository/user_info_repository.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

Map<String, WidgetBuilder> get appRoutes => {
      '/': (context) => ChangeNotifierProvider(
            create: (context) =>
                AuthProvider(AuthRepository(), UserInfoRepository()),
            child: const AuthScreen(),
          ),
      '/main': (context) => ChangeNotifierProvider(
            create: (context) => MainProvider(
              MainRepository(),
              ParticipantsRepository(),
              UserInfoRepository(),
            ),
            child: const MainScreen(),
          ),
    };

