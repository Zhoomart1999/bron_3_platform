import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../features/customer/home_screen.dart';
import '../features/customer/search_screen.dart';
import '../features/customer/business_page_screen.dart';
import '../features/customer/booking_screen.dart';
import '../features/customer/my_bookings_screen.dart';
import '../features/business/dashboard_screen.dart';
import '../features/business/layout_editor_screen.dart';
import '../features/business/profile_settings_screen.dart';
import '../features/business/menu_editor_screen.dart';
import '../features/business/booking_board_screen.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/register_screen.dart';
import '../features/business/pricing_plans_screen.dart';
import '../features/business/analytics_screen.dart';
import '../features/business/staff_management_screen.dart';
import '../features/business/sessions_screen.dart';
// ── New vertical dashboards ──
import '../features/business/dashboards/restaurant_dashboard.dart';
import '../features/business/dashboards/cinema_dashboard.dart';
import '../features/business/dashboards/hotel_dashboard.dart';
import '../features/business/dashboards/event_dashboard.dart';
import '../features/business/hotel/hotel_chessboard_screen.dart';
import '../features/business/notifications_screen.dart';

final goRouter = GoRouter(
  initialLocation: '/',
  routes: [
    // ── Customer routes ──
    GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
    GoRoute(path: '/search', builder: (context, state) => const SearchScreen()),
    GoRoute(path: '/my-bookings', builder: (context, state) => const MyBookingsScreen()),
    GoRoute(path: '/business/:slug', builder: (context, state) => BusinessPageScreen(slug: state.pathParameters['slug']!)),
    GoRoute(path: '/booking/:id', builder: (context, state) => BookingScreen(businessId: state.pathParameters['id']!)),

    // ── Auth routes ──
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    GoRoute(path: '/register', builder: (context, state) => const RegisterScreen()),

    // ── Original dashboard (fallback) ──
    GoRoute(path: '/dashboard', builder: (context, state) => const BusinessDashboardScreen()),

    // ── Vertical-specific dashboards ──
    GoRoute(path: '/dashboard/restaurant', builder: (context, state) => const RestaurantDashboard()),
    GoRoute(path: '/dashboard/cinema', builder: (context, state) => const CinemaDashboard()),
    GoRoute(path: '/dashboard/hotel', builder: (context, state) => const HotelDashboard()),
    GoRoute(path: '/dashboard/event', builder: (context, state) => const EventDashboard()),

    // ── Shared business tools ──
    GoRoute(path: '/dashboard/layout', builder: (context, state) => const SeatLayoutEditorScreen()),
    GoRoute(path: '/dashboard/profile', builder: (context, state) => const ProfileSettingsScreen()),
    GoRoute(path: '/dashboard/menu', builder: (context, state) => const MenuEditorScreen()),
    GoRoute(path: '/dashboard/bookings', builder: (context, state) => const BookingBoardScreen()),
    GoRoute(path: '/dashboard/plans', builder: (context, state) => const PricingPlansScreen()),
    GoRoute(path: '/dashboard/analytics', builder: (context, state) => const AnalyticsScreen()),
    GoRoute(path: '/dashboard/staff', builder: (context, state) => const StaffManagementScreen()),
    GoRoute(path: '/dashboard/hotel/chessboard', builder: (context, state) => const HotelChessboardScreen()),
    GoRoute(path: '/dashboard/notifications', builder: (context, state) => const BusinessNotificationsScreen()),
    GoRoute(path: '/dashboard/sessions', builder: (context, state) => const SessionsScreen()),
  ],
);
