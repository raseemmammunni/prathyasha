enum ChatChannelId {
  allVolunteers,
  bloodAlerts,
  foodDispatch,
  youthBrigade,
  whiteGuard,
  idealRelief;

  String get tag => switch (this) {
    ChatChannelId.allVolunteers => '#all-volunteers',
    ChatChannelId.bloodAlerts => '#blood-alerts',
    ChatChannelId.foodDispatch => '#food-dispatch',
    ChatChannelId.youthBrigade => '#youth-brigade',
    ChatChannelId.whiteGuard => '#white-guard',
    ChatChannelId.idealRelief => '#ideal-relief',
  };

  String get description => switch (this) {
    ChatChannelId.allVolunteers => 'Cross-squad coordination across Kerala',
    ChatChannelId.bloodAlerts => 'Urgent donor matching & blood bank updates',
    ChatChannelId.foodDispatch => 'Open meal requests & kitchen drop updates',
    ChatChannelId.youthBrigade => 'Youth Brigade unit ops & Pothichoru runs',
    ChatChannelId.whiteGuard => 'White Guard palliative & coastal support',
    ChatChannelId.idealRelief => 'Ideal Relief Wing rescue & 4x4 teams',
  };
}

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.channel,
    required this.senderName,
    required this.senderSquad,
    required this.body,
    required this.timestamp,
    this.isMe = false,
    this.attachmentLabel,
  });

  final String id;
  final ChatChannelId channel;
  final String senderName;
  final String senderSquad;
  final String body;
  final String timestamp;
  final bool isMe;
  final String? attachmentLabel;
}
