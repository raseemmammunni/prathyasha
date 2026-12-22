class RadioChannel {
  const RadioChannel({
    required this.id,
    required this.code,
    required this.name,
    required this.frequencyLabel,
    required this.activeListeners,
    required this.zone,
  });

  final String id;
  final String code;
  final String name;
  final String frequencyLabel;
  final int activeListeners;
  final String zone;

  String get displayTitle => '$code: $name';
}

class RadioTransmission {
  const RadioTransmission({
    required this.id,
    required this.channelId,
    required this.senderName,
    required this.senderSquad,
    required this.timestamp,
    required this.durationSeconds,
    required this.transcriptPreview,
    this.isSosBeacon = false,
    this.isMe = false,
  });

  final String id;
  final String channelId;
  final String senderName;
  final String senderSquad;
  final String timestamp;
  final int durationSeconds;
  final String transcriptPreview;
  final bool isSosBeacon;
  final bool isMe;

  String get durationLabel =>
      '0:${durationSeconds.clamp(1, 59).toString().padLeft(2, '0')}';
}
