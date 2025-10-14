import 'package:flutter/material.dart';

class ChatAppBar extends StatefulWidget {
  final String title;
  final int? participantsCount;
  final bool isMenu;
  final VoidCallback onPressedBack;
  final VoidCallback onOpenMenu;

  const ChatAppBar({
    required this.isMenu,
    required this.title,
    required this.participantsCount,
    required this.onPressedBack,
    required this.onOpenMenu,
    super.key,
  });

  @override
  State<ChatAppBar> createState() => _ChatAppBarState();
}

class _ChatAppBarState extends State<ChatAppBar> {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      height: 72,
      color: const Color.fromRGBO(44, 43, 48, 1),
      child: Row(
        mainAxisSize: MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          IconButton(
            onPressed: widget.onPressedBack,
            icon: const Icon(Icons.arrow_back),
          ),
          const SizedBox(width: 10),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.title,
                style: const TextStyle(
                  fontSize: 23,
                ),
              ),
              if (widget.participantsCount != null)
                Text(
                  '${widget.participantsCount!} участников',
                  style: const TextStyle(fontSize: 15, color: Colors.white24),
                ),
            ],
          ),
          const Spacer(),
          if (widget.isMenu)
            IconButton(
              onPressed: widget.onOpenMenu,
              icon: const Icon(Icons.more_vert),
            ),
        ],
      ),
    );
  }
}
