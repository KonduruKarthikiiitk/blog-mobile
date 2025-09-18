import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../providers/auth_provider.dart';

class NavigationDrawer extends StatelessWidget {
  const NavigationDrawer({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          // Header
          Consumer<AuthProvider>(
            builder: (context, authProvider, _) {
              return UserAccountsDrawerHeader(
                accountName: Text(
                  authProvider.isAuthenticated 
                      ? '${authProvider.user?['firstName'] ?? ''} ${authProvider.user?['lastName'] ?? ''}'
                      : 'Guest User',
                ),
                accountEmail: Text(
                  authProvider.isAuthenticated 
                      ? (authProvider.user?['email'] ?? '')
                      : 'Not logged in',
                ),
                currentAccountPicture: CircleAvatar(
                  backgroundColor: Colors.white,
                  child: Text(
                    authProvider.isAuthenticated 
                        ? '${authProvider.user?['firstName']?[0] ?? 'U'}${authProvider.user?['lastName']?[0] ?? 'U'}'
                        : 'G',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1976D2),
                    ),
                  ),
                ),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF1976D2),
                      Color(0xFF1565C0),
                    ],
                  ),
                ),
              );
            },
          ),

          // Menu Items
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                ListTile(
                  leading: const Icon(Icons.home),
                  title: const Text('Home'),
                  onTap: () {
                    Navigator.pop(context);
                    context.go('/');
                  },
                ),
                Consumer<AuthProvider>(
                  builder: (context, authProvider, _) {
                    if (authProvider.isAuthenticated) {
                      return Column(
                        children: [
                          ListTile(
                            leading: const Icon(Icons.dashboard),
                            title: const Text('Dashboard'),
                            onTap: () {
                              Navigator.pop(context);
                              context.go('/dashboard');
                            },
                          ),
                          ListTile(
                            leading: const Icon(Icons.add),
                            title: const Text('Create Post'),
                            onTap: () {
                              Navigator.pop(context);
                              context.go('/create');
                            },
                          ),
                          ListTile(
                            leading: const Icon(Icons.person),
                            title: const Text('Profile'),
                            onTap: () {
                              Navigator.pop(context);
                              context.go('/profile');
                            },
                          ),
                          const Divider(),
                          ListTile(
                            leading: const Icon(Icons.logout),
                            title: const Text('Logout'),
                            onTap: () async {
                              Navigator.pop(context);
                              await authProvider.logout();
                              if (context.mounted) {
                                context.go('/');
                              }
                            },
                          ),
                        ],
                      );
                    } else {
                      return Column(
                        children: [
                          ListTile(
                            leading: const Icon(Icons.login),
                            title: const Text('Login'),
                            onTap: () {
                              Navigator.pop(context);
                              context.go('/login');
                            },
                          ),
                          ListTile(
                            leading: const Icon(Icons.person_add),
                            title: const Text('Register'),
                            onTap: () {
                              Navigator.pop(context);
                              context.go('/register');
                            },
                          ),
                        ],
                      );
                    }
                  },
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.info),
                  title: const Text('About'),
                  onTap: () {
                    Navigator.pop(context);
                    _showAboutDialog(context);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'Blog Platform',
      applicationVersion: '1.0.0',
      applicationIcon: const Icon(
        Icons.article_outlined,
        size: 48,
        color: Color(0xFF1976D2),
      ),
      children: [
        const Text('A modern blog platform built with Flutter.'),
        const SizedBox(height: 16),
        const Text('Features:'),
        const Text('• Create and edit posts'),
        const Text('• AI-powered content generation'),
        const Text('• User authentication'),
        const Text('• Responsive design'),
      ],
    );
  }
}
