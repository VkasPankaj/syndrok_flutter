class UserProfile {
  final String fullName;
  final String? email;
  final int? age;
  final int? heightCm;
  final double? weightKg;
  final String? gender;
  final String? goal;
  final String? profession;
  final String? country;
  final String? bio;

  final String plan;
  final bool darkMode;
  final String language;
  final bool emailNotifications;

  UserProfile({
    required this.fullName,
    required this.email,
    required this.plan,
    required this.darkMode,
    required this.language,
    required this.emailNotifications,
    this.age,
    this.heightCm,
    this.weightKg,
    this.gender,
    this.goal,
    this.profession,
    this.country,
    this.bio,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      fullName: json['fullName'] ?? "",
      email: json['email'],
      age: json['age'],
      heightCm: json['heightCm'],
      weightKg: json['weightKg'] == null
          ? null
          : (json['weightKg'] as num).toDouble(),
      gender: json['gender'],
      goal: json['goal'],
      profession: json['profession'],
      country: json['country'],
      bio: json['bio'],
      plan: json['plan'] ?? "free",
      darkMode: json['darkMode'] ?? false,
      language: json['language'] ?? "en",
      emailNotifications: json['emailNotifications'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "fullName": fullName,
      "age": age,
      "heightCm": heightCm,
      "weightKg": weightKg,
      "gender": gender,
      "goal": goal,
      "profession": profession,
      "country": country,
      "bio": bio,
      "darkMode": darkMode,
      "language": language,
      "emailNotifications": emailNotifications,
    };
  }

  /// ⭐ THE FIX: MANUAL copyWith ⭐
  UserProfile copyWith({
    String? fullName,
    String? email,
    int? age,
    int? heightCm,
    double? weightKg,
    String? gender,
    String? goal,
    String? profession,
    String? country,
    String? bio,
    String? plan,
    bool? darkMode,
    String? language,
    bool? emailNotifications,
  }) {
    return UserProfile(
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      age: age ?? this.age,
      heightCm: heightCm ?? this.heightCm,
      weightKg: weightKg ?? this.weightKg,
      gender: gender ?? this.gender,
      goal: goal ?? this.goal,
      profession: profession ?? this.profession,
      country: country ?? this.country,
      bio: bio ?? this.bio,
      plan: plan ?? this.plan,
      darkMode: darkMode ?? this.darkMode,
      language: language ?? this.language,
      emailNotifications: emailNotifications ?? this.emailNotifications,
    );
  }
}
