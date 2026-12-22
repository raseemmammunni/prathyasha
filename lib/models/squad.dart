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

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return 'P';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  VolunteerProfile copyWith({
    int? requestsFulfilled,
    int? mealsServed,
    int? bloodUnits,
    bool? onDuty,
  }) {
    return VolunteerProfile(
      name: name,
      role: role,
      squadName: squadName,
      baseLocation: baseLocation,
      memberId: memberId,
      isVerified: isVerified,
      skills: skills,
      requestsFulfilled: requestsFulfilled ?? this.requestsFulfilled,
      mealsServed: mealsServed ?? this.mealsServed,
      bloodUnits: bloodUnits ?? this.bloodUnits,
      onDuty: onDuty ?? this.onDuty,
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
