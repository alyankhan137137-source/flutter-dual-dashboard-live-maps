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
import '../../features/customer/presentation/screens/customer_main_screen.dart';
import '../../features/provider/presentation/screens/provider_main_screen.dart';
import '../../features/checkout/presentation/screens/checkout_screen.dart';
import '../../features/bookings/domain/models/booking_model.dart';

// Helper to provide smooth crossfade transitions for primary screens
CustomTransitionPage buildPageWithDefaultTransition({
  required BuildContext context, 
  required GoRouterState state, 
  required Widget child,
}) {
  return CustomTransitionPage(
    key: state.pageKey,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(opacity: animation, child: child);
    },
  );
}

class RouterNotifier extends ChangeNotifier {
  final Ref _ref;

  RouterNotifier(this._ref) {
    _ref.listen(authStateProvider, (prev, next) => notifyListeners());
    _ref.listen(currentUserProvider, (prev, next) => notifyListeners());
  }
}

final goRouterProvider = Provider<GoRouter>((ref) {
  final notifier = RouterNotifier(ref);

  return GoRouter(
    initialLocation: '/',
    refreshListenable: notifier,
    redirect: (context, state) {
      // Read state directly without watching so GoRouter is not recreated
      final authState = ref.read(authStateProvider);
      final userState = ref.read(currentUserProvider);

      // Only show splash if we have NO data yet (initial app load). 
      final isInitialAuthLoad = authState.isLoading && !authState.hasValue;
      final isInitialUserLoad = userState.isLoading && !userState.hasValue && authState.value != null;
      
      if (isInitialAuthLoad || isInitialUserLoad) return '/';
      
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

      // If user is fully setup and trying to access auth or onboarding screens, redirect to their home
      final isAuthOrOnboarding = isLoggingIn || 
                                 isSplash || 
                                 state.uri.toString() == '/role-selection' ||
                                 state.uri.toString() == '/customer-onboarding' ||
                                 state.uri.toString() == '/provider-onboarding';
                                 
      if (isAuthOrOnboarding) {
        if (user.role == UserRole.customer) return '/customer-home';
        if (user.role == UserRole.provider) return '/provider-home';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        pageBuilder: (context, state) => buildPageWithDefaultTransition(
          context: context, state: state, child: const SplashScreen(),
        ),
      ),
      GoRoute(
        path: '/welcome',
        pageBuilder: (context, state) => buildPageWithDefaultTransition(
          context: context, state: state, child: const WelcomeScreen(),
        ),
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
        pageBuilder: (context, state) => buildPageWithDefaultTransition(
          context: context, state: state, child: const RoleSelectionScreen(),
        ),
      ),
      GoRoute(
        path: '/customer-onboarding',
        pageBuilder: (context, state) => buildPageWithDefaultTransition(
          context: context, state: state, child: const CustomerOnboardingScreen(),
        ),
      ),
      GoRoute(
        path: '/provider-onboarding',
        pageBuilder: (context, state) => buildPageWithDefaultTransition(
          context: context, state: state, child: const ProviderOnboardingScreen(),
        ),
      ),
      GoRoute(
        path: '/customer-home',
        pageBuilder: (context, state) => buildPageWithDefaultTransition(
          context: context, state: state, child: const CustomerMainScreen(),
        ),
      ),
      GoRoute(
        path: '/provider-home',
        pageBuilder: (context, state) => buildPageWithDefaultTransition(
          context: context, state: state, child: const ProviderMainScreen(),
        ),
      ),
      GoRoute(
        path: '/checkout',
        pageBuilder: (context, state) => buildPageWithDefaultTransition(
          context: context, state: state, child: CheckoutScreen(booking: state.extra as BookingModel),
        ),
      ),
    ],
  );
});
