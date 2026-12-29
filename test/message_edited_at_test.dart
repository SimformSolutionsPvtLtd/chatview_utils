import 'package:chatview_utils/chatview_utils.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final createdAt = DateTime(2026, 12, 1, 10);
  final editedAt = DateTime(2026, 12, 1, 11);

  Message build({DateTime? editedAt}) => Message(
    id: '1',
    message: 'Hi',
    createdAt: createdAt,
    sentBy: '1',
    updatedAt: createdAt,
    voiceMessageDuration: const Duration(seconds: 1),
    update: const {'status': ''},
    editedAt: editedAt,
  );

  test('updatedAt alone does not mark a message as edited', () {
    expect(build().editedAt, isNull);
    expect(Message.fromJson(build().toJson()).editedAt, isNull);
  });

  test('editedAt survives a JSON round trip', () {
    final message = build(editedAt: editedAt);
    for (final includeNullValues in [true, false]) {
      final json = message.toJson(includeNullValues: includeNullValues);
      expect(json['edited_at'], editedAt.toIso8601String());
      expect(Message.fromJson(json).editedAt, editedAt);
    }
  });

  test('an empty editedAt is left out of JSON without null values', () {
    final json = build().toJson(includeNullValues: false);
    expect(json, isNot(contains('edited_at')));
  });

  test('copyWith keeps, replaces and clears editedAt', () {
    final message = build(editedAt: editedAt);
    expect(message.copyWith().editedAt, editedAt);
    expect(message.copyWith(editedAt: createdAt).editedAt, createdAt);
    expect(message.copyWith(forceNullValue: true).editedAt, isNull);
  });

  test('messages with a different editedAt are not equal', () {
    final reaction = Reaction(reactions: [], reactedUserIds: []);
    const reply = ReplyMessage();
    Message same({DateTime? editedAt}) =>
        build(editedAt: editedAt)
            .copyWith(reaction: reaction, replyMessage: reply);
    expect(same(editedAt: editedAt), same(editedAt: editedAt));
    expect(same(editedAt: editedAt), isNot(same()));
    expect(same(editedAt: editedAt).hashCode, isNot(same().hashCode));
  });

  test('a reaction keeps the other fields of the message', () {
    final controller = ChatController(
      initialMessageList: [build(editedAt: editedAt)],
      scrollController: ScrollController(),
      currentUser: ChatUser(id: '1', name: 'a'),
      otherUsers: [],
    )..setReaction(emoji: '👍', messageId: '1', userId: '2');
    addTearDown(controller.dispose);

    final message = controller.initialMessageList.single;
    expect(message.reaction.reactions, ['👍']);
    expect(message.editedAt, editedAt);
    expect(message.updatedAt, createdAt);
    expect(message.voiceMessageDuration, const Duration(seconds: 1));
    expect(message.update, const {'status': ''});
  });
}
