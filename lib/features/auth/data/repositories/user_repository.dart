import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/user_model.dart';

final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepository();
});

class UserRepository {
  // In-Memory mock storage
  final Map<String, UserModel> _mockUsers = {};

  Future<void> createUser(UserModel user) async {
    _mockUsers[user.id] = user;
  }

  Future<UserModel?> getUser(String uid) async {
    return _mockUsers[uid];
  }

  Future<void> updateUserRole(String uid, UserRole role) async {
    if (_mockUsers.containsKey(uid)) {
      _mockUsers[uid] = _mockUsers[uid]!.copyWith(role: role);
    }
  }

  Future<void> markOnboardingComplete(String uid) async {
    if (_mockUsers.containsKey(uid)) {
      _mockUsers[uid] = _mockUsers[uid]!.copyWith(isOnboardingComplete: true);
    }
  }
}
