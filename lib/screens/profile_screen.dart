import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../widgets/custom_text_field.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _email;
  final _favorite = TextEditingController();

  @override
  void initState() {
    super.initState();
    final user = context.read<UserProvider>().user;
    _name = TextEditingController(text: user.name);
    _email = TextEditingController(
      text: user.isLoggedIn ? user.email : '',
    );
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _favorite.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    final error = await context
        .read<UserProvider>()
        .saveProfile(_name.text.trim(), _email.text.trim());
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(error ?? 'Profil berhasil disimpan'),
      backgroundColor: error == null ? Colors.green : Colors.red,
    ));
  }

  Future<void> _logout() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Apakah Anda yakin ingin logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    await context.read<UserProvider>().logout();
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<UserProvider>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          if (p.user.isLoggedIn)
            IconButton(icon: const Icon(Icons.logout), onPressed: _logout),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const CircleAvatar(
              radius: 50,
              backgroundColor: Colors.deepPurple,
              child: Icon(Icons.person, size: 60, color: Colors.white),
            ),
            const SizedBox(height: 16),
            Form(
              key: _formKey,
              child: Column(children: [
                CustomTextField(
                  controller: _name,
                  label: 'Nama',
                  icon: Icons.person,
                  validator: (v) => (v ?? '').trim().isEmpty
                      ? 'Nama tidak boleh kosong'
                      : null,
                ),
                CustomTextField(
                  controller: _email,
                  label: 'Email',
                  icon: Icons.email,
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) {
                    final email = (v ?? '').trim();
                    if (email.isEmpty) return 'Email tidak boleh kosong';
                    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(email)) {
                      return 'Format email tidak valid';
                    }
                    return null;
                  },
                ),
              ]),
            ),
            ElevatedButton(
              onPressed: _saveProfile,
              child: const Text('Simpan Profil'),
            ),
            const SizedBox(height: 24),
            const Text('Hobi Favorit', style: TextStyle(fontSize: 18)),
            CustomTextField(
              controller: _favorite,
              label: 'Hobi baru',
              icon: Icons.favorite,
            ),
            OutlinedButton(
              onPressed: () {
                p.addFavorite(_favorite.text.trim());
                _favorite.clear();
              },
              child: const Text('Tambah'),
            ),
            for (final item in p.favorites)
              ListTile(
                title: Text(item),
                trailing: IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () => p.removeFavorite(item),
                ),
              ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.info, color: Colors.amber),
                title: const Text('Catatan Keamanan'),
                subtitle: const Text(
                  'Data disimpan di SharedPreferences (plaintext). '
                  'Jangan simpan password atau data sensitif di sini. '
                  'Gunakan secure storage untuk data sensitif.',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
