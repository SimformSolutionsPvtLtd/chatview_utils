import 'package:chatview_utils/chatview_utils.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

Message _voice() => Message(
  message: 'path',
  createdAt: DateTime(2024),
  sentBy: '1',
  messageType: MessageType.voice,
);

void main() {
  tearDown(() => debugDefaultTargetPlatformOverride = null);

  test('voice message is allowed on macOS', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    expect(_voice, returnsNormally);
  });

  test('voice message asserts on unsupported platforms', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    expect(_voice, throwsAssertionError);
  });
}
