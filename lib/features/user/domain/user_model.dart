class UserProfile {
  final String id;
  final int monthlyIncome;
  final List<String> mainCategories;
  final String financialGoal;
  final bool allowNotifications;

  UserProfile({
    required this.id,
    required this.monthlyIncome,
    required this.mainCategories,
    required this.financialGoal,
    required this.allowNotifications,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'monthlyIncome': monthlyIncome,
        'mainCategories': mainCategories,
        'financialGoal': financialGoal,
        'allowNotifications': allowNotifications,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        id: json['id'] as String? ?? 'local',
        monthlyIncome: json['monthlyIncome'] as int? ?? 0,
        mainCategories: List<String>.from(json['mainCategories'] ?? []),
        financialGoal: json['financialGoal'] as String? ?? '',
        allowNotifications: json['allowNotifications'] as bool? ?? true,
      );
}
