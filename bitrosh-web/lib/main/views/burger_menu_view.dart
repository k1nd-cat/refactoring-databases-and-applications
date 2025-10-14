import 'package:bitrosh/model/participant.dart';
import 'package:bitrosh/model/roles.dart';
import 'package:bitrosh/model/user_info.dart';
import 'package:flutter/material.dart';

class BurgerMenuView extends StatefulWidget {
  final User2 user;
  final VoidCallback onCloseBurgerMenu;
  final VoidCallback onOpenSettings;

  const BurgerMenuView({
    required this.user,
    required this.onCloseBurgerMenu,
    required this.onOpenSettings,
    super.key,
  });

  @override
  State<BurgerMenuView> createState() => _BurgerMenuViewState();
}

class _BurgerMenuViewState extends State<BurgerMenuView> {
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          mainAxisSize: MainAxisSize.max,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 11, top: 11),
              child: IconButton(
                onPressed: widget.onCloseBurgerMenu,
                icon: const Icon(
                  Icons.menu_open,
                  size: 35,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 50),
        Padding(
          padding: const EdgeInsets.only(left: 30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  widget.user.username,
                  style: TextStyle(fontSize: 25),
                ),
              ),
              const SizedBox(height: 7),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Глобальная роль: ${widget.user.role.string()}',
                ),
              ),
              const SizedBox(height: 5),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Роль в рабочем пространстве: ${widget.user.currentWorkspace!.role?.string() ?? 'Не определена'}',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 7),
        const Divider(
          height: 1,
          color: Color.fromRGBO(79, 79, 81, 1.8),
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 11),
          width: double.infinity,
          child: OutlinedButton(
              onPressed: () {}, child: const Text('Сменить рабочее пространство'),),
        ),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 11),
          width: double.infinity,
          child: ElevatedButton(
            onPressed: widget.onOpenSettings,
            child: const Text('Настройки'),
          ),
        ),
        const SizedBox(height: 6),
      ],
    );
  }
}
