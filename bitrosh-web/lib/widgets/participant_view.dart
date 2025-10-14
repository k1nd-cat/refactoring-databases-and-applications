import 'package:bitrosh/model/participant.dart';
import 'package:bitrosh/model/roles.dart';
import 'package:flutter/cupertino.dart';

class ParticipantView extends StatelessWidget {
  final Participant participant;
  final Widget? action;

  const ParticipantView({
    required this.participant,
    required this.action,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color.fromRGBO(79, 79, 81, 1),
        borderRadius: BorderRadius.circular(3),
        border: Border.all(
          color: const Color.fromRGBO(242, 196, 206, 1),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          const SizedBox(width: 20),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 7),
              Text(participant.username),
              if (participant.chatRole != null) const SizedBox(height: 5),
              if (participant.chatRole != null)
                Text(
                  'Разрешения в чате: ${participant.chatRole!.string()}',
                  style: const TextStyle(fontSize: 12),
                ),
              if (participant.role != null) const SizedBox(height: 5),
              if (participant.role != null)
                Text(
                  'Глобальная роль: ${participant.role!.string()}',
                  style: const TextStyle(fontSize: 12),
                ),
              if (participant.workspaceRole != null) const SizedBox(height: 5),
              if (participant.workspaceRole != null)
                Text(
                  'Разрешения в рабочем пространстве: ${participant.workspaceRole!.string()}',
                  style: const TextStyle(fontSize: 12),
                ),
              const SizedBox(height: 7),
            ],
          ),
          const Spacer(),
          if (action != null) action!,
          const SizedBox(width: 12),
        ],
      ),
    );
  }
}
