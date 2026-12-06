import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'models/library_state.dart';
import 'screens/book_screen.dart';
import 'screens/catalog_screen.dart';
import 'screens/login_screen.dart';
import 'screens/my_books_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/profile_edit_screen.dart';
import 'screens/reserve_screen.dart';
import 'screens/return_date_screen.dart';

final libraryState = LibraryState();
final rootKey = GlobalKey<NavigatorState>();

final appRouter = GoRouter(
  navigatorKey: rootKey,
  initialLocation: '/catalog',
  refreshListenable: libraryState,
  redirect: (context, state) {
    final path = state.uri.path;
    final protectedRoute = path.startsWith('/catalog/book/') &&
        (path.endsWith('/reserve') || path.endsWith('/reserve/date'));
    if (protectedRoute && !libraryState.loggedIn) {
      return Uri(path: '/login', queryParameters: {
        'from': state.uri.toString(),
      }).toString();
    }
    if (path == '/login' && libraryState.loggedIn) {
      final from = state.uri.queryParameters['from'];
      if (from != null && from.startsWith('/') &&
          !from.startsWith('//') && !from.startsWith('/login')) {
        return from;
      }
      return '/catalog';
    }
    return null;
  },
  errorBuilder: (context, state) => Scaffold(
    appBar: AppBar(title: const Text('Сторінку не знайдено')),
    body: Center(
      child: FilledButton(
        onPressed: () => context.go('/catalog'),
        child: const Text('До бібліотеки'),
      ),
    ),
  ),
  routes: [
    GoRoute(
      path: '/login',
      builder: (context, state) => LoginScreen(libraryState: libraryState),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) => _LibraryShell(
        navigationShell: navigationShell,
        isCatalogRoot: state.uri.path == '/catalog',
      ),
      branches: [
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/catalog',
            builder: (context, state) => CatalogScreen(
              genre: state.uri.queryParameters['genre'],
            ),
            routes: [
              GoRoute(
                path: 'book/:bookId',
                builder: (context, state) => BookScreen(
                  bookId: state.pathParameters['bookId']!,
                  libraryState: libraryState,
                ),
                routes: [
                  GoRoute(
                    path: 'reserve',
                    parentNavigatorKey: rootKey,
                    builder: (context, state) => ReserveScreen(
                      bookId: state.pathParameters['bookId']!,
                      libraryState: libraryState,
                    ),
                    routes: [
                      GoRoute(
                        path: 'date',
                        parentNavigatorKey: rootKey,
                        builder: (context, state) => const ReturnDateScreen(),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/my-books',
            builder: (context, state) => MyBooksScreen(libraryState: libraryState),
          ),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/profile',
            builder: (context, state) => ProfileScreen(libraryState: libraryState),
            routes: [
              GoRoute(
                path: 'edit',
                parentNavigatorKey: rootKey,
                builder: (context, state) => ProfileEditScreen(
                  libraryState: libraryState,
                ),
              ),
            ],
          ),
        ]),
      ],
    ),
  ],
);

class _LibraryShell extends StatelessWidget {
  const _LibraryShell({required this.navigationShell, required this.isCatalogRoot});
  final StatefulNavigationShell navigationShell;
  final bool isCatalogRoot;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, bounds) {
      final desktop = bounds.maxWidth >= 950;
      return Scaffold(
        backgroundColor: const Color(0xFF110B1B),
        body: Row(children: [
          if (desktop && !isCatalogRoot)
            SizedBox(width: 220, child: _LibrarySidebar(shell: navigationShell)),
          Expanded(child: navigationShell),
        ]),
        bottomNavigationBar: desktop ? null : NavigationBar(
          selectedIndex: navigationShell.currentIndex,
          onDestinationSelected: (index) => navigationShell.goBranch(index),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.menu_book), label: 'Каталог'),
            NavigationDestination(icon: Icon(Icons.bookmark), label: 'Мої книги'),
            NavigationDestination(icon: Icon(Icons.person), label: 'Профіль'),
          ],
        ),
      );
    });
  }
}

class _LibrarySidebar extends StatelessWidget {
  const _LibrarySidebar({required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF21142E),
        border: Border(right: BorderSide(color: Color(0xFFB99150), width: 2)),
      ),
      child: SafeArea(child: Column(children: [
        const SizedBox(height: 22),
        const Icon(Icons.auto_stories, size: 58, color: Color(0xFFFFDB91)),
        const SizedBox(height: 12),
        const Text('Бібліотека\nколеджу', textAlign: TextAlign.center,
          style: TextStyle(fontSize: 22, color: Color(0xFFFFDB91), fontWeight: FontWeight.bold)),
        const SizedBox(height: 24),
        for (var i = 0; i < 3; i++)
          ListTile(
            selected: shell.currentIndex == i,
            leading: Icon([Icons.menu_book, Icons.bookmark, Icons.person][i]),
            title: Text(['Каталог', 'Мої книги', 'Профіль'][i]),
            onTap: () => shell.goBranch(i),
          ),
      ])),
    );
  }
}
