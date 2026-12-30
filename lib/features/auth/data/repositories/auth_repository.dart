import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository();
});

class AuthRepository {
  final _authStateController = StreamController<String?>.broadcast();
  String? _currentUserUid;

  AuthRepository();

  Stream<String?> get authStateChanges async* {
    yield _currentUserUid;
    yield* _authStateController.stream;
  }
  String? get currentUserUid => _currentUserUid;

  Future<String> signIn(String email, String password) async {
    // Removed artificial delay to make login instant
    final mockUid = 'mock_uid_${email.hashCode}';
    _currentUserUid = mockUid;
    _authStateController.add(_currentUserUid);
    return mockUid;
  }

  Future<String> signUp(String email, String password) async {
    // Removed artificial delay to make signup instant
    final mockUid = 'mock_uid_${email.hashCode}';
    _currentUserUid = mockUid;
    _authStateController.add(_currentUserUid);
    return mockUid;
  }

  Future<void> signOut() async {
    _currentUserUid = null;
    _authStateController.add(null);
  }
}
