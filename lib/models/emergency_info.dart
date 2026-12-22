class KeralaHelpline {
  const KeralaHelpline({
    required this.number,
    required this.title,
    required this.subtitle,
    required this.category,
    this.isUrgent = false,
  });

  final String number;
  final String title;
  final String subtitle;
  final String category;
  final bool isUrgent;
}

class ReliefPlace {
  const ReliefPlace({
    required this.name,
    required this.type,
    required this.area,
    required this.distanceLabel,
    required this.availability,
    this.isOpen = true,
  });

  final String name;
  final String type;
  final String area;
  final String distanceLabel;
  final String availability;
  final bool isOpen;
}
