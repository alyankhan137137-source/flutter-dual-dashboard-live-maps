import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/user_repository.dart';
import '../domain/models/user_model.dart';

// Provides the stream of Firebase User (Now Mock UID)
final authStateProvider = StreamProvider<String?>((ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  return authRepository.authStateChanges;
});

// Provides the current user model from Firestore (Now In-Memory)
final currentUserProvider = FutureProvider<UserModel?>((ref) async {
  final uid = ref.watch(authStateProvider).value;
  if (uid == null) return null;

  final userRepository = ref.watch(userRepositoryProvider);
  return await userRepository.getUser(uid);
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
      final uid = await _authRepository.signIn(email, password);
      // Auto-create mock user if logging in without registering (for seamless testing)
      final existingUser = await _userRepository.getUser(uid);
      if (existingUser == null) {
        await _userRepository.createUser(UserModel(
          id: uid,
          email: email,
          name: email.split('@')[0],
          createdAt: DateTime.now(),
        ));
      }
      _ref.invalidate(currentUserProvider);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> register(String name, String email, String password) async {
    state = const AsyncValue.loading();
    try {
      final uid = await _authRepository.signUp(email, password);
      final newUser = UserModel(
        id: uid,
        email: email,
        name: name,
        createdAt: DateTime.now(),
      );
      await _userRepository.createUser(newUser);
      _ref.invalidate(currentUserProvider);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> selectRole(UserRole role) async {
    state = const AsyncValue.loading();
    try {
      final uid = _authRepository.currentUserUid;
      if (uid != null) {
        await _userRepository.updateUserRole(uid, role);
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
      final uid = _authRepository.currentUserUid;
      if (uid != null) {
        await _userRepository.markOnboardingComplete(uid);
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
