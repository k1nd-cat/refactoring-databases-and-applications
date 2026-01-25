import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:bitrosh/chat/chat_screen.dart';
import 'package:bitrosh/chat/providers/chat_provider.dart';
import 'package:bitrosh/create_chat/create_chat_screen.dart';
import 'package:bitrosh/create_chat/model/created_chat.dart';
import 'package:bitrosh/create_chat/providers/create_chat_provider.dart';
import 'package:bitrosh/main/providers/main_provider.dart';
import 'package:bitrosh/main/views/burger_menu_view.dart';
import 'package:bitrosh/main/views/chats_list_view.dart';
import 'package:bitrosh/repository/participants_repository.dart';
import 'package:bitrosh/settings/providers/settings_provider.dart';
import 'package:bitrosh/settings/settings_screen.dart';
import 'package:bitrosh/widgets/styled_loading.dart';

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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MainProvider>().loadChatsPreview();
    });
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
      body: Consumer<MainProvider>(
        builder: (context, mainProvider, child) {
          // Listen for auth error
          if (mainProvider.state == MainViewState.authError) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                Navigator.pushReplacementNamed(context, '/');
              }
            });
          }

          if (mainProvider.state == MainViewState.loading) {
            return const StyledLoading();
          } else if (mainProvider.state == MainViewState.loaded) {
            return Row(
              children: [
                if ((screenWidth > 750 || mainProvider.currentChatPreview == null) &&
                    !_isBurgerMenu)
                  SizedBox(
                    width: chatPreviewsWidth,
                    child: ChatsListView(
                      key: ObjectKey(mainProvider.chatPreviews),
                      chats: mainProvider.chatPreviews,
                      selectedChatTitle: mainProvider.currentChatPreview?.title,
                      onSelectingChat: (ChatPreview chatPreview) {
                        if (mainProvider.currentChatPreview?.id == chatPreview.id)
                          return;
                        mainProvider.selectChat(chatPreview);
                      },
                      onCreateChat: () async {
                        final participantsRepository =
                            mainProvider.participantsRepository;
                        final status = await _showCreateChatDialog(
                            context, participantsRepository);
                        if (mounted && status != null) {
                          mainProvider.finishCreateChat(status);
                        }
                      },
                      onOpenBurgerMenu: () {
                        setState(() {
                          _isBurgerMenu = true;
                        });
                      },
                    ),
                  ),
                if ((screenWidth > 750 || mainProvider.currentChatPreview == null) &&
                    _isBurgerMenu)
                  SizedBox(
                    width: chatPreviewsWidth,
                    child: BurgerMenuView(
                        user: mainProvider.user!,
                        onCloseBurgerMenu: () {
                          setState(() {
                            _isBurgerMenu = false;
                          });
                        },
                        onOpenSettings: () {
                          showDialog(
                              context: context,
                              builder: (BuildContext context) =>
                                  ChangeNotifierProvider(
                                    create: (context) => SettingsProvider(),
                                    child: const SettingsScreen(),
                                  ));
                        }),
                  ),
                if (screenWidth > 750 && mainProvider.currentChatPreview == null)
                  Container(
                    width: chatWidth,
                    color: const Color.fromRGBO(45, 45, 50, 1),
                    child: const Center(
                      child: Text('Выберете, кому хотели бы написать'),
                    ),
                  ),
                if (mainProvider.currentChatPreview != null &&
                    mainProvider.chatProvider != null)
                  SizedBox(
                    width: chatWidth,
                    child: ChangeNotifierProvider<ChatProvider>.value(
                      key: ValueKey(mainProvider.currentChatPreview!.id),
                      value: mainProvider.chatProvider!,
                      child: ChatScreen(
                        onLeaveChat: () => mainProvider.leaveChat(),
                      ),
                    ),
                  ),
              ],
            );
          } else if (mainProvider.state == MainViewState.error) {
            return Center(
              child: Text(
                mainProvider.errorMessage ??
                    'Произошла очень странная ошибка...\nПопробуйте зайти позже :(',
              ),
            );
          } else {
            return const Center(child: Text('Вот тут проблема'));
          }
        },
      ),
    );
  }

  Future<CreateChatStatus?> _showCreateChatDialog(BuildContext context,
          ParticipantsRepository participantsRepository) async =>
      await showDialog<CreateChatStatus>(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) => ChangeNotifierProvider(
          create: (context) => CreateChatProvider(participantsRepository),
          child: const CreateChatScreen(),
        ),
      );
}
