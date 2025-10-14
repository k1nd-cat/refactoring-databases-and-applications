import 'package:bitrosh/auth/widgets/auth_form.dart';
import 'package:bitrosh/auth/widgets/workspace_form.dart';
import 'package:bitrosh/widgets/styled_loading.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'bloc/auth_bloc.dart';
import 'bloc/auth_event.dart';
import 'bloc/auth_state.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {

  @override
  void initState() {
    super.initState();
    context.read<AuthBloc>().add(CheckAuthEvent());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          automaticallyImplyLeading: false,
      ),
      body: Center(
        child: BlocListener<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state is Authenticated) {
              Navigator.pushReplacementNamed(context, '/main');
            }
          },
          child: BlocBuilder<AuthBloc, AuthState>(
            builder: (context, state) {
              if (state is AuthLoading) {
                return const StyledLoading();
              } else if (state is AuthError) {
                return Text(
                  state.message,
                  style: const TextStyle(fontSize: 30),
                );
              } else if (state is Unauthenticated || state is AuthError) {
                return AuthForm(
                  onPressed: (String username, String password) {
                    context
                        .read<AuthBloc>()
                        .add(LoginEvent(username, password));
                  },
                  errorMessage: state is AuthError ? state.message : null,
                );
              } else if (state is WorkspaceInitial) {
                return WorkSpaceForm(
                  onPressed: (String value) {
                    context.read<AuthBloc>().add(CheckWorkspaceEvent(value));
                  },
                  workspaces: state.workspaces,
                );
              }
              return Container();
            },
          ),
        ),
      ),
    );
  }
}
