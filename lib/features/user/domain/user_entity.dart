class UserSettingsEntity {
  const UserSettingsEntity({
    required this.focusLengthMinutes,
    required this.soundOn,
    required this.hapticOn,
  });

  final int focusLengthMinutes;
  final bool soundOn;
  final bool hapticOn;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'focusLengthMinutes': focusLengthMinutes,
      'soundOn': soundOn,
      'hapticOn': hapticOn,
    };
  }

  factory UserSettingsEntity.fromJson(Map<String, dynamic> json) {
    return UserSettingsEntity(
      focusLengthMinutes: json['focusLengthMinutes'] as int? ?? 25,
      soundOn: json['soundOn'] as bool? ?? true,
      hapticOn: json['hapticOn'] as bool? ?? true,
    );
  }
}

class UserEntity {
  const UserEntity({
    required this.id,
    required this.nickname,
    required this.totalFocusMinutes,
    required this.totalBugsCaught,
    required this.currentStreak,
    required this.longestStreak,
    required this.createdAt,
    required this.settings,
    required this.lastActiveDate,
  });

  final int id;
  final String nickname;
  final int totalFocusMinutes;
  final int totalBugsCaught;
  final int currentStreak;
  final int longestStreak;
  final DateTime createdAt;
  final UserSettingsEntity settings;
  final String? lastActiveDate;

  factory UserEntity.initial() {
    return UserEntity(
      id: 1,
      nickname: '여름 수집가',
      totalFocusMinutes: 0,
      totalBugsCaught: 0,
      currentStreak: 0,
      longestStreak: 0,
      createdAt: DateTime.now().toUtc(),
      settings: const UserSettingsEntity(
        focusLengthMinutes: 25,
        soundOn: true,
        hapticOn: true,
      ),
      lastActiveDate: null,
    );
  }

  UserEntity copyWith({
    int? id,
    String? nickname,
    int? totalFocusMinutes,
    int? totalBugsCaught,
    int? currentStreak,
    int? longestStreak,
    DateTime? createdAt,
    UserSettingsEntity? settings,
    String? lastActiveDate,
    bool clearLastActiveDate = false,
  }) {
    return UserEntity(
      id: id ?? this.id,
      nickname: nickname ?? this.nickname,
      totalFocusMinutes: totalFocusMinutes ?? this.totalFocusMinutes,
      totalBugsCaught: totalBugsCaught ?? this.totalBugsCaught,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      createdAt: createdAt ?? this.createdAt,
      settings: settings ?? this.settings,
      lastActiveDate: clearLastActiveDate
          ? null
          : lastActiveDate ?? this.lastActiveDate,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'nickname': nickname,
      'totalFocusMinutes': totalFocusMinutes,
      'totalBugsCaught': totalBugsCaught,
      'currentStreak': currentStreak,
      'longestStreak': longestStreak,
      'createdAt': createdAt.toIso8601String(),
      'settings': settings.toJson(),
      'lastActiveDate': lastActiveDate,
    };
  }

  factory UserEntity.fromJson(Map<String, dynamic> json) {
    return UserEntity(
      id: json['id'] as int? ?? 1,
      nickname: json['nickname'] as String? ?? '여름 수집가',
      totalFocusMinutes: json['totalFocusMinutes'] as int? ?? 0,
      totalBugsCaught: json['totalBugsCaught'] as int? ?? 0,
      currentStreak: json['currentStreak'] as int? ?? 0,
      longestStreak: json['longestStreak'] as int? ?? 0,
      createdAt: DateTime.parse(
        json['createdAt'] as String? ?? DateTime.now().toUtc().toIso8601String(),
      ),
      settings: UserSettingsEntity.fromJson(
        (json['settings'] as Map<dynamic, dynamic>? ?? <String, dynamic>{})
            .cast<String, dynamic>(),
      ),
      lastActiveDate: json['lastActiveDate'] as String?,
    );
  }
}
