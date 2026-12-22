enum DropStatus {
  dispatched,
  scheduled,
  delivered;

  String get label => switch (this) {
    DropStatus.dispatched => 'DISPATCHED',
    DropStatus.scheduled => 'SCHEDULED',
    DropStatus.delivered => 'DELIVERED',
  };
}

class HospitalDrop {
  const HospitalDrop({
    required this.hospitalName,
    required this.gateOrWard,
    required this.time,
    required this.packetCount,
    required this.status,
  });

  final String hospitalName;
  final String gateOrWard;
  final String time;
  final int packetCount;
  final DropStatus status;
}

class AidProgram {
  const AidProgram({
    required this.id,
    required this.title,
    required this.titleMl,
    required this.subtitle,
    required this.operatingSquad,
    required this.schedule,
    required this.coverageArea,
    required this.verifiedBadge,
    required this.isReserved,
    required this.description,
    required this.metricLabel,
    required this.metricValue,
    required this.iconKey,
    this.reservedNotice,
    this.drops = const [],
  });

  final String id;
  final String title;
  final String titleMl;
  final String subtitle;
  final String operatingSquad;
  final String schedule;
  final String coverageArea;
  final String verifiedBadge;
  final bool isReserved;
  final String description;
  final String metricLabel;
  final String metricValue;
  final String iconKey;
  final String? reservedNotice;
  final List<HospitalDrop> drops;
}
