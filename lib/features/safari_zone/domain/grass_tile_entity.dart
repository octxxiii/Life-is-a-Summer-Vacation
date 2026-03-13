class GrassTile {
  const GrassTile({
    required this.date,
    required this.totalMinutes,
    required this.sessionCount,
    required this.grassLevel,
    required this.bugIds,
  });

  final String date;
  final int totalMinutes;
  final int sessionCount;
  final int grassLevel;
  final List<int> bugIds;
}
