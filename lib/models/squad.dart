import 'dart:typed_data';

class VolunteerProfile {
  const VolunteerProfile({
    required this.name,
    required this.role,
    required this.squadName,
    required this.baseLocation,
    required this.memberId,
    required this.isVerified,
    required this.skills,
    required this.requestsFulfilled,
    required this.mealsServed,
    required this.bloodUnits,
    required this.onDuty,
    this.phone = '+91 98470 40821',
    this.bloodGroup = 'O+',
    this.availableToDonate = true,
    this.validThru = 'DEC 2027',
    this.photoBytes,
  });

  final String name;
  final String role;
  final String squadName;
  final String baseLocation;
  final String memberId;
  final bool isVerified;
  final List<String> skills;
  final int requestsFulfilled;
  final int mealsServed;
  final int bloodUnits;
  final bool onDuty;
  final String phone;
  final String bloodGroup;
  final bool availableToDonate;
  final String validThru;
  final Uint8List? photoBytes;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return 'P';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  VolunteerProfile copyWith({
    String? name,
    String? role,
    String? squadName,
    String? baseLocation,
    String? memberId,
    bool? isVerified,
    List<String>? skills,
    int? requestsFulfilled,
    int? mealsServed,
    int? bloodUnits,
    bool? onDuty,
    String? phone,
    String? bloodGroup,
    bool? availableToDonate,
    String? validThru,
    Uint8List? photoBytes,
    bool clearPhoto = false,
  }) {
    return VolunteerProfile(
      name: name ?? this.name,
      role: role ?? this.role,
      squadName: squadName ?? this.squadName,
      baseLocation: baseLocation ?? this.baseLocation,
      memberId: memberId ?? this.memberId,
      isVerified: isVerified ?? this.isVerified,
      skills: skills ?? this.skills,
      requestsFulfilled: requestsFulfilled ?? this.requestsFulfilled,
      mealsServed: mealsServed ?? this.mealsServed,
      bloodUnits: bloodUnits ?? this.bloodUnits,
      onDuty: onDuty ?? this.onDuty,
      phone: phone ?? this.phone,
      bloodGroup: bloodGroup ?? this.bloodGroup,
      availableToDonate: availableToDonate ?? this.availableToDonate,
      validThru: validThru ?? this.validThru,
      photoBytes: clearPhoto ? null : (photoBytes ?? this.photoBytes),
    );
  }
}

class SquadMember {
  const SquadMember({
    required this.name,
    required this.role,
    required this.zone,
    required this.skills,
    required this.isAvailable,
    required this.isVerified,
    required this.missionsCount,
  });

  final String name;
  final String role;
  final String zone;
  final List<String> skills;
  final bool isAvailable;
  final bool isVerified;
  final int missionsCount;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return 'V';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}
