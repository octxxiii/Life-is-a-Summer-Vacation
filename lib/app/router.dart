import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/evolution/presentation/pokedex_screen.dart';
import '../features/safari_zone/presentation/safari_zone_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/timer/presentation/timer_screen.dart';

final GoRouter lisvRouter = GoRouter(
  initialLocation: '/',
  routes: <RouteBase>[
    GoRoute(
      path: '/',
      builder: (context, state) => TimerScreen(
        resumeOnOpen: state.uri.queryParameters['resume'] == 'true',
      ),
    ),
    GoRoute(
      path: '/timer',
      builder: (context, state) => TimerScreen(
        resumeOnOpen: state.uri.queryParameters['resume'] == 'true',
      ),
    ),
    GoRoute(
      path: '/safari',
      builder: (context, state) => const SafariZoneScreen(),
    ),
    GoRoute(
      path: '/dex',
      builder: (context, state) => const PokedexScreen(),
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsScreen(),
    ),
  ],
);

void navigateFromIndex(BuildContext context, int index) {
  switch (index) {
    case 0:
      context.go('/');
      return;
    case 1:
      context.go('/safari');
      return;
    case 2:
      context.go('/dex');
      return;
    case 3:
      context.go('/settings');
      return;
    default:
      context.go('/');
  }
}
