import 'package:hive/hive.dart';

part 'user_model.g.dart';

@HiveType(typeId: 0)
class User {
  @HiveField(0)
  final String username;

  @HiveField(1)
  final String email;

  @HiveField(2)
  final String password;

  @HiveField(3)
  final int highScore;

  @HiveField(4)
  final int gamesPlayed;

  @HiveField(5)
  final DateTime registeredDate;

  User({
    required this.username,
    required this.email,
    required this.password,
    this.highScore = 0,
    this.gamesPlayed = 0,
    required this.registeredDate,
  });

  User copyWith({
    String? username,
    String? email,
    String? password,
    int? highScore,
    int? gamesPlayed,
    DateTime? registeredDate,
  }) {
    return User(
      username: username ?? this.username,
      email: email ?? this.email,
      password: password ?? this.password,
      highScore: highScore ?? this.highScore,
      gamesPlayed: gamesPlayed ?? this.gamesPlayed,
      registeredDate: registeredDate ?? this.registeredDate,
    );
  }
}