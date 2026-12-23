enum CampSupplyStatus { needed, partial, stocked }

class CampSupplyNeed {
  const CampSupplyNeed({
    required this.id,
    required this.campName,
    required this.itemName,
    required this.unitLabel,
    required this.neededQty,
    required this.pledgedQty,
    required this.priorityUrgent,
  });

  final String id;
  final String campName;
  final String itemName;
  final String unitLabel;
  final int neededQty;
  final int pledgedQty;
  final bool priorityUrgent;

  int get remaining => (neededQty - pledgedQty).clamp(0, neededQty);

  double get ratio =>
      neededQty == 0 ? 1 : (pledgedQty / neededQty).clamp(0.0, 1.0);

  CampSupplyStatus get status {
    if (pledgedQty >= neededQty) return CampSupplyStatus.stocked;
    if (pledgedQty > 0) return CampSupplyStatus.partial;
    return CampSupplyStatus.needed;
  }

  CampSupplyNeed copyWith({int? pledgedQty}) {
    return CampSupplyNeed(
      id: id,
      campName: campName,
      itemName: itemName,
      unitLabel: unitLabel,
      neededQty: neededQty,
      pledgedQty: pledgedQty ?? this.pledgedQty,
      priorityUrgent: priorityUrgent,
    );
  }
}

class SafetyCheckIn {
  const SafetyCheckIn({
    required this.id,
    required this.personName,
    required this.locationLabel,
    required this.note,
    required this.timestamp,
    this.isSafe = true,
  });

  final String id;
  final String personName;
  final String locationLabel;
  final String note;
  final String timestamp;
  final bool isSafe;
}

class SupplyOffer {
  const SupplyOffer({
    required this.id,
    required this.donorName,
    required this.itemName,
    required this.quantityLabel,
    required this.locationLabel,
    required this.contactPhone,
    required this.note,
    required this.timestamp,
  });

  final String id;
  final String donorName;
  final String itemName;
  final String quantityLabel;
  final String locationLabel;
  final String contactPhone;
  final String note;
  final String timestamp;
}

class ReliefMapPin {
  const ReliefMapPin({
    required this.id,
    required this.name,
    required this.category,
    required this.area,
    required this.detail,
    required this.latitude,
    required this.longitude,
  });

  final String id;
  final String name;
  final String category; // Hospital, Camp, Meals, Blood
  final String area;
  final String detail;
  final double latitude;
  final double longitude;
}

abstract final class CommunityMockData {
  static List<CampSupplyNeed> initialSupplies() => const [
    CampSupplyNeed(
      id: 'SUP-1',
      campName: 'Govt. VHSS Relief Camp, Kottuli',
      itemName: 'Drinking Water (20L Cans)',
      unitLabel: 'Cans',
      neededQty: 25,
      pledgedQty: 14,
      priorityUrgent: true,
    ),
    CampSupplyNeed(
      id: 'SUP-2',
      campName: 'Meppadi Panchayat Camp, Wayanad',
      itemName: 'Blankets & Sleeping Mats',
      unitLabel: 'Sets',
      neededQty: 60,
      pledgedQty: 38,
      priorityUrgent: true,
    ),
    CampSupplyNeed(
      id: 'SUP-3',
      campName: 'Govt. VHSS Relief Camp, Kottuli',
      itemName: 'Sanitary Pads & Hygiene Kits',
      unitLabel: 'Packs',
      neededQty: 40,
      pledgedQty: 22,
      priorityUrgent: false,
    ),
    CampSupplyNeed(
      id: 'SUP-4',
      campName: 'Taluk Hospital Bystander Desk, Kondotty',
      itemName: 'Infant Diapers & ORS Packets',
      unitLabel: 'Boxes',
      neededQty: 15,
      pledgedQty: 15,
      priorityUrgent: false,
    ),
  ];

  static List<SafetyCheckIn> initialCheckIns() => const [
    SafetyCheckIn(
      id: 'CHK-1',
      personName: 'Ramesh Nair & Family',
      locationLabel: 'Govt. VHSS Camp, Kottuli',
      note: 'Shifted safely before dusk with medicines and phone chargers.',
      timestamp: '10:42 AM',
    ),
    SafetyCheckIn(
      id: 'CHK-2',
      personName: 'Amina Beevi',
      locationLabel: 'Meppadi Panchayat Hall, Wayanad',
      note: 'Reached camp safely with 2 children. Need no urgent transport.',
      timestamp: '11:15 AM',
    ),
    SafetyCheckIn(
      id: 'CHK-3',
      personName: 'Jose Thomas',
      locationLabel: 'Kondotty Bypass Relative House',
      note: 'Safe indoors; battery at 60% so checking in early.',
      timestamp: '12:04 PM',
    ),
  ];

  static List<SupplyOffer> initialOffers() => const [
    SupplyOffer(
      id: 'OFR-1',
      donorName: 'Calicut Wholesale Mart',
      itemName: 'Rice Bags (10 kg) & Pulses',
      quantityLabel: '20 Bags',
      locationLabel: 'Palayam, Kozhikode',
      contactPhone: '+91 98470 55110',
      note: 'Packed and ready for pickup by any verified relief vehicle.',
      timestamp: '11:20 AM',
    ),
    SupplyOffer(
      id: 'OFR-2',
      donorName: 'Nisha & Neighbours Group',
      itemName: 'Dry Clothes, Towels & Blankets',
      quantityLabel: '35 Sets',
      locationLabel: 'Thurakkal, Kondotty',
      contactPhone: '+91 94462 77890',
      note: 'Clean, sorted by family size. Can drop at Taluk Hospital desk.',
      timestamp: '12:15 PM',
    ),
  ];

  static const List<ReliefMapPin> mapPins = [
    ReliefMapPin(
      id: 'PIN-1',
      name: 'Medical College Kozhikode',
      category: 'Hospital',
      area: 'Medical College Junction',
      detail: '24×7 Casualty, Blood Bank Counter 2 & Pothichoru Main Gate',
      latitude: 11.2725,
      longitude: 75.8371,
    ),
    ReliefMapPin(
      id: 'PIN-2',
      name: 'IMCH Maternal & Child Gate 2',
      category: 'Meals',
      area: 'Kozhikode Medical College Campus',
      detail: 'Youth Brigade Pothichoru drop · 160 packets at 12:25 PM',
      latitude: 11.2748,
      longitude: 75.8342,
    ),
    ReliefMapPin(
      id: 'PIN-3',
      name: 'Taluk Hospital Kondotty',
      category: 'Hospital',
      area: 'NH 966 Bypass, Kondotty',
      detail: 'OPD, Emergency Care & Pothichoru East Wing drop (110 pkts)',
      latitude: 11.1457,
      longitude: 75.9639,
    ),
    ReliefMapPin(
      id: 'PIN-4',
      name: 'Govt. VHSS Relief Camp',
      category: 'Camp',
      area: 'Kottuli, Kozhikode',
      detail: '42 / 120 beds available · Meals, drinking water & first aid',
      latitude: 11.2672,
      longitude: 75.7924,
    ),
    ReliefMapPin(
      id: 'PIN-5',
      name: 'Beach General Hospital',
      category: 'Meals',
      area: 'Calicut Beach Road',
      detail: 'Ward 5 & Palliative Annex · Evening porridge & Pothichoru',
      latitude: 11.2582,
      longitude: 75.7689,
    ),
    ReliefMapPin(
      id: 'PIN-6',
      name: 'Meppadi Panchayat Camp',
      category: 'Camp',
      area: 'Meppadi, Wayanad',
      detail: 'Active hill-zone relief shelter · 4x4 rescue staging point',
      latitude: 11.5570,
      longitude: 76.1355,
    ),
  ];
}
