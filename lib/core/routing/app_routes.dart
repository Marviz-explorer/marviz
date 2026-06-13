/// All route paths in MARVIZ AI.
///
/// Routes are organized in two groups:
/// 1. Standalone routes (splash, login, signup, etc.) — full-screen, no bottom nav
/// 2. Main app routes (home, trips, etc.) — inside the bottom nav shell
class AppRoutes {
  AppRoutes._();

  // -------- Standalone routes (no bottom nav) --------
  static const String splash = '/';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String forgotPassword = '/forgot-password';
  static const String otpVerification = '/otp-verification';

  // -------- Main app routes (inside MainShell with bottom nav) --------
  static const String home = '/home';
  static const String trips = '/trips';
  static const String community = '/community';
  static const String rewards = '/rewards';
  static const String profile = '/profile';
  static const String editProfile = '/edit-profile';
  static const String emergencyContacts = '/emergency-contacts';
  static const String tripPlanner= '/trip-planner';
  static const String tripResults = '/trip-results';
}