enum RequestType {
  blood,
  food,
  disaster;

  String get label => switch (this) {
    RequestType.blood => 'Blood Request',
    RequestType.food => 'Food Request',
    RequestType.disaster => 'Disaster SOS',
  };

  String get labelMl => switch (this) {
    RequestType.blood => 'രക്തം ആവശ്യമാണ്',
    RequestType.food => 'ഭക്ഷണ സഹായം',
    RequestType.disaster => 'ദുരന്ത രക്ഷാപ്രവർത്തനം',
  };
}

enum TicketStatus {
  pending,
  claimed,
  enRoute,
  completed;

  String pillText(String? squadName) => switch (this) {
    TicketStatus.pending => 'PENDING',
    TicketStatus.claimed => 'CLAIMED BY ${(squadName ?? 'SQUAD').toUpperCase()}',
    TicketStatus.enRoute => 'EN ROUTE • ${(squadName ?? 'SQUAD').toUpperCase()}',
    TicketStatus.completed => 'COMPLETED',
  };
}

const List<String> kBloodGroups = [
  'A+',
  'A-',
  'B+',
  'B-',
  'O+',
  'O-',
  'AB+',
  'AB-',
];

const List<String> kDisasterTypes = [
  'Flood',
  'Landslide',
  'Stranded',
  'Medical Evac',
  'Fallen Tree',
];

class HelpTicket {
  const HelpTicket({
    required this.id,
    required this.type,
    required this.title,
    required this.location,
    required this.distanceKm,
    required this.timeAgo,
    required this.status,
    required this.isUrgent,
    required this.note,
    this.claimedBySquad,
    this.bloodGroup,
    this.unitsNeeded,
    this.contactNumber,
    this.headcount,
    this.emergencyType,
    this.isAssignedToMe = false,
    this.createdByUser = false,
  });

  final String id;
  final RequestType type;
  final String title;
  final String location;
  final double distanceKm;
  final String timeAgo;
  final TicketStatus status;
  final bool isUrgent;
  final String note;
  final String? claimedBySquad;
  final String? bloodGroup;
  final int? unitsNeeded;
  final String? contactNumber;
  final int? headcount;
  final String? emergencyType;
  final bool isAssignedToMe;
  final bool createdByUser;

  String get distanceLabel => '${distanceKm.toStringAsFixed(1)} km';

  HelpTicket copyWith({
    TicketStatus? status,
    String? claimedBySquad,
    bool? isAssignedToMe,
    String? timeAgo,
  }) {
    return HelpTicket(
      id: id,
      type: type,
      title: title,
      location: location,
      distanceKm: distanceKm,
      timeAgo: timeAgo ?? this.timeAgo,
      status: status ?? this.status,
      isUrgent: isUrgent,
      note: note,
      claimedBySquad: claimedBySquad ?? this.claimedBySquad,
      bloodGroup: bloodGroup,
      unitsNeeded: unitsNeeded,
      contactNumber: contactNumber,
      headcount: headcount,
      emergencyType: emergencyType,
      isAssignedToMe: isAssignedToMe ?? this.isAssignedToMe,
      createdByUser: createdByUser,
    );
  }
}
