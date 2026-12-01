import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:myanime_1/services/auth_service.dart';

enum AppPage { home, favourites }

/// The side menu: move between Home and Favourites, or log out.
class AppDrawer extends StatelessWidget {
  final AppPage current;

  const AppDrawer({super.key, required this.current});

  void _go(BuildContext context, AppPage page) {
    Navigator.of(context).pop(); // close the drawer first
    if (page == current) return;
    context.go(page == AppPage.home ? '/home' : '/fav');
  }

  Future<void> _logout(BuildContext context) async {
    Navigator.of(context).pop();
    await AuthService.instance.logout(); // the router sends us to /login
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final username = AuthService.instance.currentUser ?? '';

    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            DrawerHeader(
              decoration: BoxDecoration(color: scheme.primary),
              child: Align(
                alignment: Alignment.bottomLeft,
                child: Text(
                  username,
                  style: TextStyle(color: scheme.onPrimary, fontSize: 20),
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Home'),
              selected: current == AppPage.home,
              onTap: () => _go(context, AppPage.home),
            ),
            ListTile(
              leading: const Icon(Icons.favorite),
              title: const Text('Favourites'),
              selected: current == AppPage.favourites,
              onTap: () => _go(context, AppPage.favourites),
            ),
            const Spacer(),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Log out'),
              onTap: () => _logout(context),
            ),
          ],
        ),
      ),
    );
  }
}
