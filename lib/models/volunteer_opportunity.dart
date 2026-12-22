enum OpportunityCategory {
  all,
  blood,
  foodDrives,
  disasterDrill,
  palliative,
  cleanup;

  String get label => switch (this) {
    OpportunityCategory.all => 'All',
    OpportunityCategory.blood => 'Blood',
    OpportunityCategory.foodDrives => 'Food Drives',
    OpportunityCategory.disasterDrill => 'Disaster Drill',
    OpportunityCategory.palliative => 'Palliative',
    OpportunityCategory.cleanup => 'Cleanup',
  };
}

class VolunteerOpportunity {
  const VolunteerOpportunity({
    required this.id,
    required this.title,
    required this.squad,
    required this.category,
    required this.location,
    required this.dateTime,
    required this.totalSpots,
    required this.filledSpots,
    required this.skillTags,
    required this.summary,
    this.isJoined = false,
  });

  final String id;
  final String title;
  final String squad;
  final OpportunityCategory category;
  final String location;
  final String dateTime;
  final int totalSpots;
  final int filledSpots;
  final List<String> skillTags;
  final String summary;
  final bool isJoined;

  int get spotsLeft => (totalSpots - filledSpots).clamp(0, totalSpots);

  double get fillRatio =>
      totalSpots == 0 ? 0 : (filledSpots / totalSpots).clamp(0.0, 1.0);

  VolunteerOpportunity copyWith({int? filledSpots, bool? isJoined}) {
    return VolunteerOpportunity(
      id: id,
      title: title,
      squad: squad,
      category: category,
      location: location,
      dateTime: dateTime,
      totalSpots: totalSpots,
      filledSpots: filledSpots ?? this.filledSpots,
      skillTags: skillTags,
      summary: summary,
      isJoined: isJoined ?? this.isJoined,
    );
  }
}
