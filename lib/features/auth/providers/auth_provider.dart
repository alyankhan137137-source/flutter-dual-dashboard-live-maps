import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/user_repository.dart';
import '../domain/models/user_model.dart';

// Provides the stream of Firebase User
final authStateProvider = StreamProvider<User?>((ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  return authRepository.authStateChanges;
});

// Provides the current user model from Firestore
final currentUserProvider = FutureProvider<UserModel?>((ref) async {
  final firebaseUser = ref.watch(authStateProvider).value;
  if (firebaseUser == null) return null;

  final userRepository = ref.watch(userRepositoryProvider);
  return await userRepository.getUser(firebaseUser.uid);
});

// StateNotifier to handle auth logic (login, register, role selection)
final authNotifierProvider = StateNotifierProvider<AuthNotifier, AsyncValue<void>>((ref) {
  return AuthNotifier(
    ref.watch(authRepositoryProvider),
    ref.watch(userRepositoryProvider),
    ref,
  );
});

class AuthNotifier extends StateNotifier<AsyncValue<void>> {
  final AuthRepository _authRepository;
  final UserRepository _userRepository;
  final Ref _ref;

  AuthNotifier(this._authRepository, this._userRepository, this._ref)
      : super(const AsyncValue.data(null));

  Future<void> login(String email, String password) async {
    state = const AsyncValue.loading();
    try {
      await _authRepository.signIn(email, password);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> register(String name, String email, String password) async {
    state = const AsyncValue.loading();
    try {
      final credential = await _authRepository.signUp(email, password);
      
      if (credential.user != null) {
        final newUser = UserModel(
          id: credential.user!.uid,
          email: email,
          name: name,
          createdAt: DateTime.now(),
        );
        await _userRepository.createUser(newUser);
      }
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> selectRole(UserRole role) async {
    state = const AsyncValue.loading();
    try {
      final user = _authRepository.currentUser;
      if (user != null) {
        await _userRepository.updateUserRole(user.uid, role);
        // Refresh user provider
        _ref.invalidate(currentUserProvider);
      }
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> completeOnboarding() async {
    state = const AsyncValue.loading();
    try {
      final user = _authRepository.currentUser;
      if (user != null) {
        await _userRepository.markOnboardingComplete(user.uid);
        _ref.invalidate(currentUserProvider);
      }
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> logout() async {
    await _authRepository.signOut();
    _ref.invalidate(currentUserProvider);
  }
}
