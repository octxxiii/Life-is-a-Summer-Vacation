import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../evolution/data/bug_repository.dart';
import '../../evolution/domain/bug_entity.dart';
import '../../timer/data/session_repository.dart';
import '../../timer/domain/session_entity.dart';
import '../domain/collection_entity.dart';
import '../domain/grass_tile_entity.dart';

final Provider<CollectionRepository> collectionRepositoryProvider =
    Provider<CollectionRepository>(
  (ref) => CollectionRepository(
    sessionRepository: ref.watch(sessionRepositoryProvider),
    bugRepository: ref.watch(bugRepositoryProvider),
  ),
);

final FutureProviderFamily<List<GrassTile>, DateTime> grassMapProvider =
    FutureProvider.family<List<GrassTile>, DateTime>((ref, month) {
  return ref.watch(collectionRepositoryProvider).getGrassTiles(
        month.year,
        month.month,
      );
});

final FutureProvider<CollectionEntity> collectionSummaryProvider =
    FutureProvider<CollectionEntity>((ref) {
  return ref.watch(collectionRepositoryProvider).getTotalStats();
});

class CollectionRepository {
  CollectionRepository({
    required SessionRepository sessionRepository,
    required BugRepository bugRepository,
  })  : _sessionRepository = sessionRepository,
        _bugRepository = bugRepository;

  final SessionRepository _sessionRepository;
  final BugRepository _bugRepository;

  Future<List<GrassTile>> getGrassTiles(int year, int month) async {
    final List<SessionEntity> sessions = await _sessionRepository.getAllSessions();
    final List<CapturedBugEntity> bugs = await _bugRepository.getAll();
    final DateTime lastDay = DateTime(year, month + 1, 0);
    final List<GrassTile> tiles = <GrassTile>[];

    for (int day = 1; day <= lastDay.day; day += 1) {
      final String monthString = month.toString().padLeft(2, '0');
      final String dayString = day.toString().padLeft(2, '0');
      final String key = '$year-$monthString-$dayString';
      final List<SessionEntity> daySessions = sessions
          .where((SessionEntity item) => item.date == key)
          .toList();
      final List<CapturedBugEntity> dayBugs = bugs.where((CapturedBugEntity item) {
        final DateTime local = item.caughtAt.toLocal();
        return local.year == year && local.month == month && local.day == day;
      }).toList();
      final int totalMinutes = daySessions.fold<int>(
        0,
        (int value, SessionEntity item) => value + item.actualDurationMin,
      );
      tiles.add(
        GrassTile(
          date: key,
          totalMinutes: totalMinutes,
          sessionCount: daySessions.length,
          grassLevel: _grassLevel(totalMinutes),
          bugIds: dayBugs.map((CapturedBugEntity item) => item.id).toList(),
        ),
      );
    }

    return tiles;
  }

  Future<CollectionEntity> getTotalStats() async {
    final List<SessionEntity> sessions = await _sessionRepository.getAllSessions();
    final List<CapturedBugEntity> bugs = await _bugRepository.getAll();
    final int totalFocusMinutes = sessions.fold<int>(
      0,
      (int value, SessionEntity item) => value + item.actualDurationMin,
    );
    final int daysWithSessions = sessions.map((SessionEntity item) => item.date).toSet().length;
    final double discoveryRate = bugs.isEmpty
        ? 0
        : bugs.map((CapturedBugEntity item) => item.speciesId).toSet().length / 5;
    final Map<String, int> rarityBreakdown = <String, int>{};
    for (final CapturedBugEntity bug in bugs) {
      rarityBreakdown.update(
        bug.rarity.name,
        (int value) => value + 1,
        ifAbsent: () => 1,
      );
    }

    return CollectionEntity(
      totalBugs: bugs.length,
      totalFocusMinutes: totalFocusMinutes,
      daysWithSessions: daysWithSessions,
      discoveryRate: discoveryRate.clamp(0, 1),
      rarityBreakdown: rarityBreakdown,
    );
  }

  int _grassLevel(int minutes) {
    return (minutes ~/ 30).clamp(0, 4);
  }
}
