## 4.0.0

* **Breaking**: [29](https://github.com/SimformSolutionsPvtLtd/chatview_utils/pull/29) Raise the minimum Dart SDK to 3.13 and Flutter to 3.47, matching chatview 4.0.0.
* **Chore**: Use `flutter/widgets.dart` instead of the deprecated Material/Cupertino imports.
* **Chore**: Update `flutter_lints` to 6.0.0 and reformat with the new Dart formatter style.
* **Feat**: Add `hasOtherUsers` getter to `ChatController` to check for other users without copying them.
* **Feat**: [30](https://github.com/SimformSolutionsPvtLtd/chatview_utils/pull/30) Allow voice messages on macOS.
* **Feat**: [31](https://github.com/SimformSolutionsPvtLtd/chatview_utils/pull/31) Add `editedAt` to `Message`, the time of the last edit. `updatedAt` can also change for other updates, such as reactions.
* **Fix**: [31](https://github.com/SimformSolutionsPvtLtd/chatview_utils/pull/31) Keep `updatedAt`, `voiceMessageDuration` and `update` of a message when a reaction is set with `ChatController.setReaction()`.
* **Fix**: [32](https://github.com/SimformSolutionsPvtLtd/chatview_utils/pull/32) Fix a chat missing from the chat list when it is added back before its removal animation ends, a removed chat staying in the list when another chat is added at the same time, and chat list updates being ignored while a chat is being removed.

## 3.1.0

* **Fix**: [26](https://github.com/SimformSolutionsPvtLtd/chatview_utils/pull/26) Rename `updateAt` to `updatedAt` in `Message` model for consistency
* **Docs**: [27](https://github.com/SimformSolutionsPvtLtd/chatview_utils/pull/27)Update `voiceMessageDuration` doc comment in `Message` and `ReplyMessage`

## 3.0.0

* **Feat**: [18](https://github.com/SimformSolutionsPvtLtd/chatview_utils/pull/18) Added
  `updateMessage()` method in `ChatController` to update existing messages.
* **Feat**: [17](https://github.com/SimformSolutionsPvtLtd/chatview_utils/pull/17) Added
  `loadMoreData()` method in `ChatController` to fetch older or new messages.
* **Feat**: [19](https://github.com/SimformSolutionsPvtLtd/chatview_utils/pull/19) Introduced
  `ChatListController`to support `ChatList` widget for managing chat list operations like
  add, remove and update chat with animated UI, search functionality, and pagination.

## 0.0.1

- Initial version.