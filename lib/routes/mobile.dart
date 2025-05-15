import 'package:englifyar/features/home/screens/home_screen.dart';
import 'package:go_router/go_router.dart';

final GoRouter routes = GoRouter(initialLocation: '/', routes: [
  GoRoute(
    path: '/',
    builder: (context, state) => const HomeScreen(),
  ),
]);
