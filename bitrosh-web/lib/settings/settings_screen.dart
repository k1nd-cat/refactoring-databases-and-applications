import 'package:bitrosh/settings/bloc/settings_bloc.dart';
import 'package:bitrosh/settings/bloc/settings_event.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'bloc/settings_state.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    return BlocListener<SettingsBloc, SettingsState>(
      listener: (context, state) {
        if (state is LogoutState) {
          Navigator.popAndPushNamed(context, '/');
        }
      },
      child: AlertDialog(
        scrollable: true,
        content: SizedBox(
          width: 500,
          height: 800,
          child: Column(
            children: [
              ElevatedButton(
                onPressed: () {
                  context.read<SettingsBloc>().add(LogoutEvent());
                },
                child: const Text('Выйти из аккаунта'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
