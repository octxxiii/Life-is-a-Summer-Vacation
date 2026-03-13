class CollectionEntity {
  const CollectionEntity({
    required this.totalBugs,
    required this.totalFocusMinutes,
    required this.daysWithSessions,
    required this.discoveryRate,
    required this.rarityBreakdown,
  });

  final int totalBugs;
  final int totalFocusMinutes;
  final int daysWithSessions;
  final double discoveryRate;
  final Map<String, int> rarityBreakdown;
}
