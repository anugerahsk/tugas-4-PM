import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';

class UserProvider extends ChangeNotifier {
  User user = User(name: '', email: '');
  bool isLoading = true;
  bool isDark = false;
  int visitCount = 0;
  List<String> favorites = [];

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    user = User(
      name: prefs.getString('user_name') ?? '',
      email: prefs.getString('user_email') ?? '',
      isLoggedIn: prefs.getBool('is_logged_in') ?? false,
    );
    isDark = prefs.getBool('is_dark_mode') ?? false; // Latihan 1
    visitCount = (prefs.getInt('visit_count') ?? 0) + 1; // Latihan 2
    await prefs.setInt('visit_count', visitCount);
    favorites = prefs.getStringList('favorites') ?? []; // Latihan 3
    isLoading = false;
    notifyListeners();
  }

  // Mengembalikan pesan error, atau null jika berhasil (Latihan 5)
  Future<String?> saveProfile(String name, String email) async {
    if (RegExp(r'[<>{};]').hasMatch(name)) {
      return 'Nama mengandung karakter berbahaya';
    }
    final prefs = await SharedPreferences.getInstance();
    // Simulasi: email tersimpan dianggap sudah terdaftar
    if (!user.isLoggedIn &&
        prefs.getString('user_email')?.toLowerCase() == email.toLowerCase()) {
      return 'Email sudah digunakan';
    }
    await prefs.setString('user_name', name);
    await prefs.setString('user_email', email);
    await prefs.setBool('is_logged_in', true);
    user = User(name: name, email: email, isLoggedIn: true);
    notifyListeners();
    return null;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_name');
    await prefs.setBool('is_logged_in', false);
    user = user.copyWith(name: '', isLoggedIn: false);
    notifyListeners();
  }

  Future<void> toggleTheme() async {
    isDark = !isDark;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_dark_mode', isDark);
  }

  Future<void> addFavorite(String item) async {
    if (item.isEmpty || favorites.contains(item)) return;
    await _saveFavorites([...favorites, item]);
  }

  Future<void> removeFavorite(String item) async {
    await _saveFavorites(favorites.where((f) => f != item).toList());
  }

  Future<void> _saveFavorites(List<String> list) async {
    favorites = list;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('favorites', list);
  }
}
