import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../../features/auth/domain/models/user_model.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/auth/presentation/screens/welcome_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/role_selection_screen.dart';
import '../../features/auth/presentation/screens/customer_onboarding_screen.dart';
import '../../features/auth/presentation/screens/provider_onboarding_screen.dart';

final goRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);
  final userState = ref.watch(currentUserProvider);

  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      final isAuthLoading = authState.isLoading || userState.isLoading;
      
      // Still loading, stay on splash
      if (isAuthLoading) return '/';
      
      final isAuth = authState.value != null;
      final user = userState.value;
      
      final isSplash = state.uri.toString() == '/';
      final isLoggingIn = state.uri.toString() == '/login' || 
                          state.uri.toString() == '/register' || 
                          state.uri.toString() == '/welcome';

      // Not authenticated
      if (!isAuth) {
        if (!isLoggingIn) return '/welcome';
        return null;
      }

      // Authenticated but waiting for user data from Firestore
      if (user == null) {
        return isSplash ? null : '/';
      }

      // User authenticated and data loaded. Enforce role-based navigation.
      if (user.role == UserRole.unassigned) {
        if (state.uri.toString() != '/role-selection') return '/role-selection';
        return null;
      }

      if (!user.isOnboardingComplete) {
        if (user.role == UserRole.customer && state.uri.toString() != '/customer-onboarding') {
          return '/customer-onboarding';
        }
        if (user.role == UserRole.provider && state.uri.toString() != '/provider-onboarding') {
          return '/provider-onboarding';
        }
        return null;
      }

      // If user is fully setup and trying to access auth screens, redirect to their home
      if (isLoggingIn || isSplash || state.uri.toString() == '/role-selection') {
        if (user.role == UserRole.customer) return '/customer-home';
        if (user.role == UserRole.provider) return '/provider-home';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/welcome',
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/role-selection',
        builder: (context, state) => const RoleSelectionScreen(),
      ),
      GoRoute(
        path: '/customer-onboarding',
        builder: (context, state) => const CustomerOnboardingScreen(),
      ),
      GoRoute(
        path: '/provider-onboarding',
        builder: (context, state) => const ProviderOnboardingScreen(),
      ),
      GoRoute(
        path: '/customer-home',
        builder: (context, state) => const PlaceholderScreen(title: 'Customer Dashboard'),
      ),
      GoRoute(
        path: '/provider-home',
        builder: (context, state) => const PlaceholderScreen(title: 'Provider Dashboard'),
      ),
    ],
  );
});

// Temporary placeholder for Phase 3
class PlaceholderScreen extends ConsumerWidget {
  final String title;
  const PlaceholderScreen({super.key, required this.title});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              ref.read(authNotifierProvider.notifier).logout();
            },
          )
        ],
      ),
      body: Center(child: Text('Welcome to $title')),
    );
  }
}
