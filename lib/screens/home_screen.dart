import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import 'profile_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<UserProvider>(
      builder: (context, p, _) {
        final loggedIn = p.user.isLoggedIn;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Home'),
            backgroundColor: Colors.deepPurple,
            foregroundColor: Colors.white,
            actions: [
              IconButton(
                tooltip: 'Ganti tema',
                icon: Icon(p.isDark ? Icons.light_mode : Icons.dark_mode),
                onPressed: p.toggleTheme,
              ),
            ],
          ),
          body: Center(
            child: p.isLoading
                ? const CircularProgressIndicator()
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.home, size: 80),
                      Text(
                        'Selamat datang, ${loggedIn ? p.user.name : 'Tamu'}!',
                        style: const TextStyle(fontSize: 20),
                      ),
                      if (loggedIn) Text('Email: ${p.user.email}'),
                      Text('Aplikasi dibuka ${p.visitCount} kali'),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ProfileScreen(),
                          ),
                        ),
                        child: Text(loggedIn ? 'Lihat Profil' : 'Login / Daftar'),
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }
}
