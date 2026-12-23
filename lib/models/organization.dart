enum VolunteerApprovalStatus {
  approved,
  pendingOrg,
  rejected,
  independent;

  String get badgeLabel => switch (this) {
    VolunteerApprovalStatus.approved => 'VERIFIED',
    VolunteerApprovalStatus.pendingOrg => 'PENDING AUTHORITY',
    VolunteerApprovalStatus.rejected => 'REJECTED',
    VolunteerApprovalStatus.independent => 'INDIVIDUAL · UNVERIFIED',
  };

  String get pdfLabel => switch (this) {
    VolunteerApprovalStatus.approved => 'VERIFIED',
    VolunteerApprovalStatus.pendingOrg => 'PENDING ORG',
    VolunteerApprovalStatus.rejected => 'REJECTED',
    VolunteerApprovalStatus.independent => 'INDIVIDUAL',
  };
}

const List<String> kOrganizationCategories = [
  'Civic Relief Organization',
  'News / Media Organization',
  'Youth Civic & Relief Unit',
  'Disaster Rescue & 4x4 Unit',
  'Palliative & Community Care',
  'NGO / Charitable Trust',
  'Hospital / Medical Unit',
];

class OrganizationProfile {
  const OrganizationProfile({
    required this.id,
    required this.name,
    required this.category,
    required this.district,
    required this.registrationNo,
    required this.authorityName,
    required this.authorityTitle,
    required this.contactPhone,
    required this.officialEmail,
    this.address = '',
    this.password = 'org123',
    this.isVerifiedOrg = true,
  });

  final String id;
  final String name;
  final String category;
  final String district;
  final String registrationNo;
  final String authorityName;
  final String authorityTitle;
  final String contactPhone;
  final String officialEmail;
  final String address;
  final String password;
  final bool isVerifiedOrg;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return 'O';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }
}

class AppreciationCertificate {
  const AppreciationCertificate({
    required this.id,
    required this.volunteerId,
    required this.volunteerName,
    required this.organizationName,
    required this.authorityName,
    required this.authorityTitle,
    required this.title,
    required this.citation,
    required this.issuedDate,
    required this.missionsCount,
    required this.mealsServed,
    required this.bloodUnits,
  });

  final String id;
  final String volunteerId;
  final String volunteerName;
  final String organizationName;
  final String authorityName;
  final String authorityTitle;
  final String title;
  final String citation;
  final String issuedDate;
  final int missionsCount;
  final int mealsServed;
  final int bloodUnits;
}

class OrgVolunteerRecord {
  const OrgVolunteerRecord({
    required this.id,
    required this.name,
    required this.phone,
    required this.address,
    required this.aadhaarNumber,
    required this.district,
    required this.organizationName,
    required this.role,
    required this.bloodGroup,
    required this.skills,
    required this.approvalStatus,
    this.missionsCount = 0,
    this.mealsServed = 0,
    this.bloodUnits = 0,
    this.verifiedByAuthority,
    this.isCurrentUser = false,
  });

  final String id;
  final String name;
  final String phone;
  final String address;
  final String aadhaarNumber;
  final String district;
  final String organizationName;
  final String role;
  final String bloodGroup;
  final List<String> skills;
  final VolunteerApprovalStatus approvalStatus;
  final int missionsCount;
  final int mealsServed;
  final int bloodUnits;
  final String? verifiedByAuthority;
  final bool isCurrentUser;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return 'V';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  String get maskedAadhaar {
    final digits = aadhaarNumber.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 4) return 'XXXX XXXX XXXX';
    final last4 = digits.substring(digits.length - 4);
    return 'XXXX XXXX $last4';
  }

  int get performanceScore =>
      (missionsCount * 10) + (bloodUnits * 15) + (mealsServed ~/ 5);

  OrgVolunteerRecord copyWith({
    VolunteerApprovalStatus? approvalStatus,
    String? verifiedByAuthority,
    int? missionsCount,
    int? mealsServed,
    int? bloodUnits,
  }) {
    return OrgVolunteerRecord(
      id: id,
      name: name,
      phone: phone,
      address: address,
      aadhaarNumber: aadhaarNumber,
      district: district,
      organizationName: organizationName,
      role: role,
      bloodGroup: bloodGroup,
      skills: skills,
      approvalStatus: approvalStatus ?? this.approvalStatus,
      missionsCount: missionsCount ?? this.missionsCount,
      mealsServed: mealsServed ?? this.mealsServed,
      bloodUnits: bloodUnits ?? this.bloodUnits,
      verifiedByAuthority: verifiedByAuthority ?? this.verifiedByAuthority,
      isCurrentUser: isCurrentUser,
    );
  }
}
