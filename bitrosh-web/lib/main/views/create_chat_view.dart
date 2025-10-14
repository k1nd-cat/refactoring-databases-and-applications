import 'package:flutter/material.dart';

class CreateChatView extends StatefulWidget {
  const CreateChatView({super.key});

  @override
  State<CreateChatView> createState() => _CreateChatViewState();
}

class _CreateChatViewState extends State<CreateChatView> {
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Создание чата'),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: const Text('Отмена'),
        ),
        TextButton(
          onPressed: () {},
          child: const Text('Далее'),
        ),
      ],
    );
  }
}

class SelectChatType extends StatelessWidget {
  final int selectedValue;

  const SelectChatType({
    required this.selectedValue,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return Column();
  }
}
