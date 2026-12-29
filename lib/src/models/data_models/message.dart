/*
 * Copyright (c) 2022 Simform Solutions
 *
 * Permission is hereby granted, free of charge, to any person obtaining a copy
 * of this software and associated documentation files (the "Software"), to deal
 * in the Software without restriction, including without limitation the rights
 * to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
 * copies of the Software, and to permit persons to whom the Software is
 * furnished to do so, subject to the following conditions:
 *
 * The above copyright notice and this permission notice shall be
 * included in all copies or substantial portions of the Software.
 *
 * THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
 * IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
 * FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
 * AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
 * LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
 * OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
 * SOFTWARE.
 */

import 'package:flutter/foundation.dart';

import '../../extensions/extensions.dart';
import '../../values/enumeration.dart';
import 'reaction.dart';
import 'reply_message.dart';

class Message {
  Message({
    required this.message,
    required this.createdAt,
    required this.sentBy,
    this.id = '',
    this.replyMessage = const ReplyMessage(),
    this.messageType = MessageType.text,
    this.voiceMessageDuration,
    DateTime? updatedAt,
    @Deprecated('Use updatedAt instead.') DateTime? updateAt,
    this.editedAt,
    this.update,
    MessageStatus status = MessageStatus.pending,
    Reaction? reaction,
  }) : updatedAt = updatedAt ?? updateAt,
       reaction = reaction ?? Reaction(reactions: [], reactedUserIds: []),
       _status = ValueNotifier(status),
       assert(
         defaultTargetPlatform.isAudioWaveformsSupported ||
             !messageType.isVoice,
         'Voice messages are only supported on Android, iOS and macOS',
       );

  factory Message.fromJson(Map<String, dynamic> json) {
    final replyMessageData = json[_replyMessage];
    final updateData = json[_update];
    final reactionData = json[_reaction];
    return Message(
      id: json['id']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      createdAt:
          DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now(),
      sentBy: json['sentBy']?.toString() ?? '',
      replyMessage: replyMessageData is Map<String, dynamic>
          ? ReplyMessage.fromJson(replyMessageData)
          : const ReplyMessage(),
      reaction: reactionData is Map<String, dynamic>
          ? Reaction.fromJson(reactionData)
          : Reaction(reactions: [], reactedUserIds: []),
      messageType:
          MessageType.tryParse(json['message_type']?.toString()) ??
          MessageType.text,
      voiceMessageDuration: Duration(
        microseconds: int.tryParse(json[_voiceMessageDuration].toString()) ?? 0,
      ),
      status:
          MessageStatus.tryParse(json['status']?.toString()) ??
          MessageStatus.pending,
      update: updateData is Map<String, dynamic> ? updateData : null,
      updatedAt:
          DateTime.tryParse(json[_updatedAt].toString()) ??
          DateTime.tryParse(json[_updateAt].toString()),
      editedAt: DateTime.tryParse(json[_editedAt].toString()),
    );
  }

  static const String _replyMessage = 'reply_message';
  static const String _reaction = 'reaction';
  static const String _voiceMessageDuration = 'voice_message_duration';
  static const String _updateAt = 'update_at';
  static const String _updatedAt = 'updated_at';
  static const String _editedAt = 'edited_at';
  static const String _update = 'update';

  /// Unique identifier for the message.
  final String id;

  /// The message content, which can be text, an image path,
  /// or an audio file path.
  final String message;

  /// The date and time when the message was created.
  final DateTime createdAt;

  /// The sender's unique identifier (ID).
  final String sentBy;

  /// The replied message, if the user has replied to any message.
  final ReplyMessage replyMessage;

  /// Represents reaction on message.
  final Reaction reaction;

  /// Represents the type of message.
  ///
  /// {@macro chatview_utils.enumeration.MessageType}
  final MessageType messageType;

  /// The date and time when the message was last updated, as set by your app or
  /// backend, for example for a reaction.
  ///
  /// An edit does not always change it. Use [editedAt] to check whether the
  /// message was edited.
  final DateTime? updatedAt;

  /// Deprecated. Use [updatedAt] instead.
  ///
  /// This getter is kept for backward compatibility and will be removed
  /// in a future version.
  @Deprecated('Use updatedAt instead.')
  DateTime? get updateAt => updatedAt;

  /// The date and time when the sender last edited the message content, or
  /// `null` if the message was never edited.
  final DateTime? editedAt;

  final Map<String, dynamic>? update;

  /// Status of the message.
  final ValueNotifier<MessageStatus> _status;

  /// Duration of the voice message.
  Duration? voiceMessageDuration;

  /// Provides message's current status.
  ///
  /// {@macro chatview_utils.enumeration.MessageStatus}
  MessageStatus get status => _status.value;

  /// A [ValueListenable] for [MessageStatus] that notifies listeners
  /// when the message state changes.
  ///
  /// Helps avoid `setState((){})`, ensuring efficient UI updates
  /// when message receipts change.
  ValueListenable<MessageStatus> get statusNotifier => _status;

  /// Updates the message status and triggers UI rebuilds
  /// for configured listeners.
  set setStatus(MessageStatus messageStatus) => _status.value = messageStatus;

  Map<String, dynamic> toJson({bool includeNullValues = true}) {
    final data = <String, dynamic>{
      'id': id,
      'message': message,
      'createdAt': createdAt.toIso8601String(),
      'sentBy': sentBy,
      'status': _status.value.name,
      'message_type': messageType.name,
    };

    if (includeNullValues) {
      data[_replyMessage] = replyMessage.toJson();
      data[_reaction] = reaction.toJson();
      data[_voiceMessageDuration] = voiceMessageDuration?.inMicroseconds;
      data[_updatedAt] = updatedAt?.toIso8601String();
      data[_updateAt] = updatedAt?.toIso8601String();
      data[_editedAt] = editedAt?.toIso8601String();
      data[_update] = update;
    } else {
      if (!replyMessage.isEmpty) data[_replyMessage] = replyMessage.toJson();
      if (!reaction.isEmpty) data[_reaction] = reaction.toJson();
      if (voiceMessageDuration case final duration?) {
        data[_voiceMessageDuration] = duration.inMicroseconds;
      }
      if (updatedAt case final updatedAt?) {
        data[_updatedAt] = updatedAt.toIso8601String();
        data[_updateAt] = updatedAt.toIso8601String();
      }
      if (editedAt case final editedAt?) {
        data[_editedAt] = editedAt.toIso8601String();
      }
      if (update?.isNotEmpty ?? false) data[_update] = update;
    }

    return data;
  }

  /// Creates a copy of this message with the given fields replaced.
  ///
  /// If [forceNullValue] is `true`, [voiceMessageDuration], [updatedAt],
  /// [editedAt] and [update] are set to `null` unless they are passed again.
  /// Clearing [editedAt] means the message no longer counts as edited.
  Message copyWith({
    String? id,
    String? message,
    DateTime? createdAt,
    String? sentBy,
    ReplyMessage? replyMessage,
    Reaction? reaction,
    MessageType? messageType,
    Duration? voiceMessageDuration,
    MessageStatus? status,
    DateTime? updatedAt,
    @Deprecated('Use updatedAt instead.') DateTime? updateAt,
    DateTime? editedAt,
    Map<String, dynamic>? update,
    bool forceNullValue = false,
  }) {
    final resolvedUpdatedAt = updatedAt ?? updateAt;
    return Message(
      id: id ?? this.id,
      message: message ?? this.message,
      createdAt: createdAt ?? this.createdAt,
      sentBy: sentBy ?? this.sentBy,
      messageType: messageType ?? this.messageType,
      voiceMessageDuration: forceNullValue
          ? voiceMessageDuration
          : voiceMessageDuration ?? this.voiceMessageDuration,
      reaction: reaction ?? this.reaction,
      replyMessage: replyMessage ?? this.replyMessage,
      updatedAt: forceNullValue
          ? resolvedUpdatedAt
          : resolvedUpdatedAt ?? this.updatedAt,
      // this.updateAt is stored in the local updatedAt variable
      // so no need to pass this.updateAt
      editedAt: forceNullValue ? editedAt : editedAt ?? this.editedAt,
      update: forceNullValue ? update : update ?? this.update,
      status: status ?? this.status,
    );
  }

  @override
  String toString() => '''Message(${toJson()})''';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is Message &&
        other.id == id &&
        other.message == message &&
        other.createdAt == createdAt &&
        other.sentBy == sentBy &&
        other.replyMessage == replyMessage &&
        other.reaction == reaction &&
        other.messageType == messageType &&
        other.voiceMessageDuration == voiceMessageDuration &&
        other.status == status &&
        mapEquals(other.update, update) &&
        other.updatedAt == updatedAt &&
        other.editedAt == editedAt;
  }

  @override
  int get hashCode => Object.hashAllUnordered([
    id,
    message,
    createdAt,
    sentBy,
    replyMessage,
    reaction,
    messageType,
    voiceMessageDuration,
    status,
    update,
    updatedAt,
    editedAt,
  ]);
}
