import 'package:hive/hive.dart';
import '../models/user_model.dart';

class AuthService {
  static const String _usersBox = 'users';
  static const String _currentUserKey = 'currentUser';

  late Box<User> _users;

  Future<void> init() async {
    _users = await Hive.openBox<User>(_usersBox);
  }

  // Sign up new user
  Future<bool> signUp(String username, String email, String password) async {
    // Check if username or email already exists
    for (var user in _users.values) {
      if (user.username == username) {
        throw 'اسم المستخدم موجود مسبقاً';
      }
      if (user.email == email) {
        throw 'البريد الإلكتروني موجود مسبقاً';
      }
    }

    // Create new user
    final newUser = User(
      username: username,
      email: email,
      password: password, // In real app, hash this password
      registeredDate: DateTime.now(),
    );

    await _users.put(email, newUser);
    await setCurrentUser(email);
    return true;
  }

  // Login user
  Future<bool> login(String email, String password) async {
    final user = _users.get(email);

    if (user == null) {
      throw 'البريد الإلكتروني غير موجود';
    }

    if (user.password != password) {
      throw 'كلمة المرور غير صحيحة';
    }

    await setCurrentUser(email);
    return true;
  }

  // Set current user
  Future<void> setCurrentUser(String email) async {
    final prefs = await Hive.openBox('preferences');
    await prefs.put(_currentUserKey, email);
  }

  // Get current user
  Future<User?> getCurrentUser() async {
    final prefs = await Hive.openBox('preferences');
    final email = prefs.get(_currentUserKey);

    if (email != null) {
      return _users.get(email);
    }
    return null;
  }

  // Logout user
  Future<void> logout() async {
    final prefs = await Hive.openBox('preferences');
    await prefs.delete(_currentUserKey);
  }

  // Update user score
  Future<void> updateUserScore(int score) async {
    final currentUser = await getCurrentUser();
    if (currentUser != null && score > currentUser.highScore) {
      final updatedUser = currentUser.copyWith(
        highScore: score,
        gamesPlayed: currentUser.gamesPlayed + 1,
      );
      await _users.put(currentUser.email, updatedUser);
    } else if (currentUser != null) {
      final updatedUser = currentUser.copyWith(
        gamesPlayed: currentUser.gamesPlayed + 1,
      );
      await _users.put(currentUser.email, updatedUser);
    }
  }

  // Check if user is logged in
  Future<bool> isLoggedIn() async {
    return await getCurrentUser() != null;
  }

  // Get all users (for leaderboard)
  List<User> getAllUsers() {
    return _users.values.toList()
      ..sort((a, b) => b.highScore.compareTo(a.highScore));
  }
}