import 'package:chatview_utils/chatview_utils.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('public constructor names and hasOtherUsers survive', () {
    AutoAnimateSliverListController<int>(
      items: const [1],
      itemKeyExtractor: (i) => '$i',
      animationDuration: Duration.zero,
      enableMoveAnimation: false,
    );
    ChatListController(
      initialChatList: const [],
      scrollController: ScrollController(),
      disposeOtherResources: false,
    );
    ChatController build(List<ChatUser> otherUsers) {
      final scrollController = ScrollController();
      addTearDown(scrollController.dispose);
      return ChatController(
        initialMessageList: [],
        scrollController: scrollController,
        currentUser: ChatUser(id: '1', name: 'a'),
        otherUsers: otherUsers,
      );
    }

    expect(build([]).hasOtherUsers, isFalse);
    expect(build([ChatUser(id: '2', name: 'b')]).hasOtherUsers, isTrue);
  });
}
