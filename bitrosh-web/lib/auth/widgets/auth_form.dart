import 'package:bitrosh/widgets/auth_text_field.dart';
import 'package:flutter/material.dart';

class AuthForm extends StatefulWidget {
  final void Function(String username, String password) onPressed;
  final String? errorMessage;

  const AuthForm({
    required this.onPressed,
    required this.errorMessage,
    super.key,
  });

  @override
  State<AuthForm> createState() => _AuthFormState();
}

class _AuthFormState extends State<AuthForm> {
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();
  final isButtonEnabled = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    usernameController.addListener(_updateButtonState);
    passwordController.addListener(_updateButtonState);
  }

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    isButtonEnabled.dispose();
    super.dispose();
  }

  void _updateButtonState() {
    isButtonEnabled.value = usernameController.text.isNotEmpty &&
        passwordController.text.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          widget.errorMessage ?? '',
          style: const TextStyle(color: Colors.deepOrange),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: 300,
          child: AuthTextField(
            controller: usernameController,
            labelText: 'Username',
            // decoration: const InputDecoration(labelText: 'Username'),
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: 300,
          child: AuthTextField(
            controller: passwordController,
            labelText: 'Password',
            obscureText: true,
          ),
        ),
        const SizedBox(height: 20),
        ValueListenableBuilder<bool>(
          valueListenable: isButtonEnabled,
          builder: (context, isEnabled, child) {
            return ElevatedButton(
              onPressed: isEnabled
                  ? () => widget.onPressed(
                        usernameController.text,
                        passwordController.text,
                      )
                  : null,
              child: const Text('Войти'),
            );
          },
        ),
      ],
    );
  }
}
