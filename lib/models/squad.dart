import 'dart:typed_data';

import 'organization.dart';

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
    this.address = 'House No. 14/288, Thurakkal Road, Kondotty, Malappuram 673638',
    this.aadhaarNumber = '482910387412',
    this.bloodGroup = 'O+',
    this.availableToDonate = true,
    this.validThru = 'DEC 2027',
    this.approvalStatus = VolunteerApprovalStatus.approved,
    this.verifiedByAuthority = 'Salman Faris (Unit Coordinator)',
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
  final String address;
  final String aadhaarNumber;
  final String bloodGroup;
  final bool availableToDonate;
  final String validThru;
  final VolunteerApprovalStatus approvalStatus;
  final String? verifiedByAuthority;
  final Uint8List? photoBytes;

  bool get isIndependent => squadName == 'Independent Volunteer';

  String get maskedAadhaar {
    final digits = aadhaarNumber.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 4) return 'XXXX XXXX XXXX';
    return 'XXXX XXXX ${digits.substring(digits.length - 4)}';
  }

  String get formattedAadhaar {
    final digits = aadhaarNumber.replaceAll(RegExp(r'\D'), '');
    if (digits.length != 12) return aadhaarNumber;
    return '${digits.substring(0, 4)} ${digits.substring(4, 8)} ${digits.substring(8, 12)}';
  }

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
    String? address,
    String? aadhaarNumber,
    String? bloodGroup,
    bool? availableToDonate,
    String? validThru,
    VolunteerApprovalStatus? approvalStatus,
    String? verifiedByAuthority,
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
      address: address ?? this.address,
      aadhaarNumber: aadhaarNumber ?? this.aadhaarNumber,
      bloodGroup: bloodGroup ?? this.bloodGroup,
      availableToDonate: availableToDonate ?? this.availableToDonate,
      validThru: validThru ?? this.validThru,
      approvalStatus: approvalStatus ?? this.approvalStatus,
      verifiedByAuthority: verifiedByAuthority ?? this.verifiedByAuthority,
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
