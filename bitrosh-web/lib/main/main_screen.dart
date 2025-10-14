import 'package:bitrosh/chat/bloc/chat_bloc.dart';
import 'package:bitrosh/chat/chat_screen.dart';
import 'package:bitrosh/chat/repository/chat_repository.dart';
import 'package:bitrosh/chat/widgets/chat_app_bar.dart';
import 'package:bitrosh/chat/widgets/message_view.dart';
import 'package:bitrosh/create_chat/bloc/create_chat_bloc.dart';
import 'package:bitrosh/create_chat/create_chat_screen.dart';
import 'package:bitrosh/create_chat/model/created_chat.dart';
import 'package:bitrosh/main/bloc/main_state.dart';
import 'package:bitrosh/main/views/burger_menu_view.dart';
import 'package:bitrosh/main/views/chats_list_view.dart';
import 'package:bitrosh/repository/participants_repository.dart';
import 'package:bitrosh/settings/bloc/settings_bloc.dart';
import 'package:bitrosh/settings/settings_screen.dart';
import 'package:bitrosh/widgets/styled_loading.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../chat/bloc/chat_event.dart' as chat;
import '../chat/model/message.dart' as chat;

import 'bloc/main_bloc.dart';
import 'bloc/main_event.dart';
import 'model/chat_preview.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  bool _isBurgerMenu = false;

  @override
  void initState() {
    super.initState();
    context.read<MainBloc>().add(LoadChatsPreviewEvent());
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;

    double chatPreviewsWidth = screenWidth / 2.5;
    if (chatPreviewsWidth < 350) {
      chatPreviewsWidth = 350;
    } else if (chatPreviewsWidth > 550) {
      chatPreviewsWidth = 550;
    }
    double chatWidth = screenWidth - chatPreviewsWidth;
    if (screenWidth <= 750) {
      chatPreviewsWidth = screenWidth;
      chatWidth = screenWidth;
    }

    return Scaffold(
      body: BlocListener<MainBloc, MainState>(
        listener: (context, state) {
          if (state is MainAuthError) {
            Navigator.pushReplacementNamed(context, '/');
          }
          // else if (state is SendNewMessage2Chat) {
          //   context.read<ChatBloc>().add(chat.NewMessageEvent(state.newMessage));
          // }
        },
        child: BlocBuilder<MainBloc, MainState>(
          builder: (context, state) {
            if (state is MainLoading) {
              return const StyledLoading();
            } else if (state is MainChatPreviews) {
              return Row(
                children: [
                  if ((screenWidth > 750 || state.openChatPreview == null) &&
                      !_isBurgerMenu)
                    SizedBox(
                      width: chatPreviewsWidth,
                      child: ChatsListView(
                        key: ObjectKey(state.chatPreviews),
                        chats: state.chatPreviews,
                        selectedChatTitle: state.openChatPreview?.title,
                        onSelectingChat: (ChatPreview chatPreview) {
                          if (state.openChatPreview?.id == chatPreview.id)
                            return;
                          context
                              .read<MainBloc>()
                              .add(SelectChatEvent(chatPreview));
                        },
                        onCreateChat: () async {
                          final participantsRepository =
                              context.read<MainBloc>().participantsRepository;
                          final status = await _showCreateChatDialog(
                              context, participantsRepository);
                          if (mounted) {
                            context
                                .read<MainBloc>()
                                .add(FinishCreateChatEvent(status));
                          }
                        },
                        onOpenBurgerMenu: () {
                          setState(() {
                            _isBurgerMenu = true;
                          });
                        },
                      ),
                    ),
                  if ((screenWidth > 750 || state.openChatPreview == null) &&
                      _isBurgerMenu)
                    SizedBox(
                      width: chatPreviewsWidth,
                      child: BurgerMenuView(
                          user: state.user,
                          onCloseBurgerMenu: () {
                            setState(() {
                              _isBurgerMenu = false;
                            });
                          },
                          onOpenSettings: () {
                            showDialog(
                                context: context,
                                builder: (BuildContext context) => BlocProvider(
                                      create: (context) => SettingsBloc(),
                                      child: const SettingsScreen(),
                                    ));
                          }),
                    ),
                  if (screenWidth > 750 && state.openChatPreview == null)
                    Container(
                      width: chatWidth,
                      color: const Color.fromRGBO(79, 79, 81, 1),
                      child: const Center(
                        child: Text('Выберете, кому хотели бы написать'),
                      ),
                    ),
                  if (state.openChatPreview != null)
                    SizedBox(
                      width: chatWidth,
                      // constraints: BoxConstraints(maxWidth: chatWidth),
                      child: BlocProvider(
                        key: ObjectKey(state.chatBloc!),
                        create: (context) => state.chatBloc!,
                        child: ChatScreen(
                          onLeaveChat: () =>
                              context.read<MainBloc>().add(LeaveChatEvent()),
                        ),
                      ),
                    ),
                ],
              );
            } else if (state is MainError) {
              return const Center(
                child: Text(
                    'Произошла очень странная ошибка...\nПопробуйте зайти позже :('),
              );
            } else {
              // context.read<MainBloc>().add(LoadChatsPreviewEvent());
              // TODO: убрать эту строчку
              return const Center(child: Text('Вот тут проблема'));
            }
          },
        ),
      ),
    );
  }

  Future<CreateChatStatus> _showCreateChatDialog(BuildContext context,
          ParticipantsRepository participantsRepository) async =>
      await showDialog<CreateChatStatus>(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) => BlocProvider(
          create: (context) => CreateChatBloc(participantsRepository),
          child: const CreateChatScreen(),
        ),
      ) as CreateChatStatus;
}
