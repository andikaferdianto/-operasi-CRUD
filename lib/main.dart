// main.dart
// NIM   : 20240801194
// Nama  : Andika Ferdianto
// N     : 149  (tiga digit terakhir 194 → tengah 9 digeser ke belakang → 149)
// ID User  : 1499 + 149 = 1648
// ID Admin : 792  + 149 = 941

import 'dart:convert';

import 'package:flutter/material.dart';

import 'models/admin.dart';
import 'models/user_model.dart';
import 'services/admin_service.dart';
import 'services/api_service.dart';

void main() {
  runApp(const MyApp());
}

// ============================================================
// MAIN APP
// ============================================================

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Praktikum 8 – User & Admin',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const MainTabScreen(),
    );
  }
}

// ============================================================
// MAIN TAB SCREEN (User | Admin)
// ============================================================

class MainTabScreen extends StatefulWidget {
  const MainTabScreen({super.key});

  @override
  State<MainTabScreen> createState() => _MainTabScreenState();
}

class _MainTabScreenState extends State<MainTabScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Praktikum 8'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(icon: Icon(Icons.people), text: 'User'),
            Tab(icon: Icon(Icons.admin_panel_settings), text: 'Admin'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          UserListScreen(),
          AdminListScreen(),
        ],
      ),
    );
  }
}

// ============================================================
// USER LIST SCREEN
// ============================================================

class UserListScreen extends StatefulWidget {
  const UserListScreen({super.key});

  @override
  State<UserListScreen> createState() => _UserListScreenState();
}

class _UserListScreenState extends State<UserListScreen> {
  late Future<List<dynamic>> futureUsers;

  @override
  void initState() {
    super.initState();
    futureUsers = ApiService.getUsers();
  }

  void _refresh() {
    setState(() {
      futureUsers = ApiService.getUsers();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const UserApiTesterScreen()),
          ).then((_) => _refresh());
        },
        icon: const Icon(Icons.api),
        label: const Text('Test API User'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<List<dynamic>>(
        future: futureUsers,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, color: Colors.red, size: 48),
                  const SizedBox(height: 12),
                  Text('Error: ${snapshot.error}'),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: _refresh,
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            );
          }

          final rawUsers = snapshot.data ?? [];
          final users = rawUsers
              .map((u) => User.fromJson(u as Map<String, dynamic>))
              .toList();

          if (users.isEmpty) {
            return const Center(child: Text('Tidak ada data pengguna.'));
          }

          return RefreshIndicator(
            onRefresh: () async => _refresh(),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: users.length,
              itemBuilder: (context, index) {
                final user = users[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.indigo.shade100,
                      child: Text(
                        user.name.isNotEmpty ? user.name[0] : '?',
                        style: const TextStyle(
                          color: Colors.indigo,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    title: Text(
                      user.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user.email),
                        Text(
                          'Kota: ${user.city}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => UserDetailScreen(userId: user.id),
                        ),
                      ).then((_) => _refresh());
                    },
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

// ============================================================
// USER DETAIL SCREEN
// ============================================================

class UserDetailScreen extends StatefulWidget {
  final int userId;
  const UserDetailScreen({super.key, required this.userId});

  @override
  State<UserDetailScreen> createState() => _UserDetailScreenState();
}

class _UserDetailScreenState extends State<UserDetailScreen> {
  late Future<Map<String, dynamic>> futureUser;

  @override
  void initState() {
    super.initState();
    futureUser = ApiService.getUser(widget.userId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail User'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: futureUser,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final raw = snapshot.data!;
          final user = User.fromJson(raw);

          return Padding(
            padding: const EdgeInsets.all(20),
            child: Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Center(
                      child: CircleAvatar(
                        radius: 36,
                        backgroundColor: Colors.indigo.shade100,
                        child: Text(
                          user.name.isNotEmpty ? user.name[0] : '?',
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.indigo,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    _detailRow(Icons.badge, 'ID', user.id.toString()),
                    const Divider(),
                    _detailRow(Icons.person, 'Nama', user.name),
                    const Divider(),
                    _detailRow(Icons.email, 'Email', user.email),
                    const Divider(),
                    _detailRow(Icons.location_city, 'Kota', user.city),
                    const SizedBox(height: 20),
                    // Raw JSON
                    const Text(
                      'Raw JSON Response:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: SelectableText(
                        const JsonEncoder.withIndent('  ').convert(raw),
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.indigo),
          const SizedBox(width: 10),
          Text(
            '$label: ',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}

// ============================================================
// USER API TESTER SCREEN (GET, POST, PUT, PATCH, DELETE)
// ============================================================

class UserApiTesterScreen extends StatefulWidget {
  final int? initialId;
  const UserApiTesterScreen({super.key, this.initialId});

  @override
  State<UserApiTesterScreen> createState() => _UserApiTesterScreenState();
}

class _UserApiTesterScreenState extends State<UserApiTesterScreen> {
  String selectedMethod = 'GET';

  final idController = TextEditingController();
  final nameController = TextEditingController();
  final emailController = TextEditingController();

  bool isLoading = false;
  dynamic result;
  String? errorMessage;

  // NIM: 20240801194 → N = 149 → ID User = 1499 + 149 = 1648
  static const int nimUserId = 1648;

  @override
  void initState() {
    super.initState();
    if (widget.initialId != null) {
      idController.text = widget.initialId.toString();
    }
  }

  @override
  void dispose() {
    idController.dispose();
    nameController.dispose();
    emailController.dispose();
    super.dispose();
  }

  Future<void> sendRequest() async {
    final id = int.tryParse(idController.text);

    if (selectedMethod != 'POST' && id == null) {
      _showMessage('Masukkan ID pengguna yang valid');
      return;
    }
    if (selectedMethod != 'GET' &&
        selectedMethod != 'DELETE' &&
        nameController.text.trim().isEmpty) {
      _showMessage('Nama tidak boleh kosong');
      return;
    }
    if ((selectedMethod == 'POST' || selectedMethod == 'PUT') &&
        emailController.text.trim().isEmpty) {
      _showMessage('Email tidak boleh kosong');
      return;
    }

    setState(() {
      isLoading = true;
      result = null;
      errorMessage = null;
    });

    try {
      dynamic response;
      switch (selectedMethod) {
        case 'GET':
          response = await ApiService.getUser(id!);
          break;
        case 'POST':
          // POST: Menambahkan User baru berdasarkan ID dari NIM (1648)
          response = await ApiService.createUserWithId(
            nimUserId,
            nameController.text.trim(),
            emailController.text.trim(),
          );
          break;
        case 'PUT':
          response = await ApiService.updateUser(
            id!,
            nameController.text.trim(),
            emailController.text.trim(),
          );
          break;
        case 'PATCH':
          // PATCH: memperbarui nama dengan menambahkan " - Flutter Developer"
          final patchedName =
              '${nameController.text.trim()} - Flutter Developer';
          response = await ApiService.patchUser(id!, patchedName);
          break;
        case 'DELETE':
          final success = await ApiService.deleteUser(id!);
          response = {
            'success': success,
            'message': success
                ? 'Pengguna berhasil dihapus'
                : 'Gagal menghapus pengguna',
          };
          break;
      }

      setState(() => result = response);
    } catch (e) {
      setState(() => errorMessage = e.toString());
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final isGet = selectedMethod == 'GET';
    final isPost = selectedMethod == 'POST';
    final isPut = selectedMethod == 'PUT';
    final isPatch = selectedMethod == 'PATCH';
    final isDelete = selectedMethod == 'DELETE';

    return Scaffold(
      appBar: AppBar(
        title: const Text('API Tester – User'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Info NIM
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.indigo.withOpacity(0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'NIM: 20240801194  •  N = 149\n'
                'ID User (POST) = 1499 + 149 = 1648\n'
                'PATCH otomatis menambahkan " - Flutter Developer"',
                style: TextStyle(fontSize: 12, color: Colors.indigo),
              ),
            ),
            const SizedBox(height: 20),

            const Text(
              'HTTP Method',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            DropdownButtonFormField<String>(
              value: selectedMethod,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.api),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'GET',
                  child: Text('GET – Ambil data User'),
                ),
                DropdownMenuItem(
                  value: 'POST',
                  child: Text('POST – Tambah User baru (ID NIM)'),
                ),
                DropdownMenuItem(
                  value: 'PUT',
                  child: Text('PUT – Update nama & email'),
                ),
                DropdownMenuItem(
                  value: 'PATCH',
                  child: Text('PATCH – Tambah " - Flutter Developer"'),
                ),
                DropdownMenuItem(
                  value: 'DELETE',
                  child: Text('DELETE – Hapus User'),
                ),
              ],
              onChanged: (v) {
                setState(() {
                  selectedMethod = v!;
                  result = null;
                  errorMessage = null;
                });
              },
            ),
            const SizedBox(height: 20),

            if (!isPost) ...[
              const Text('User ID', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextField(
                controller: idController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Contoh: 1',
                  prefixIcon: Icon(Icons.numbers),
                ),
              ),
              const SizedBox(height: 20),
            ],

            if (!isGet && !isDelete) ...[
              Text(
                isPatch ? 'Nama (akan ditambahkan " - Flutter Developer")' : 'Nama',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Masukkan nama pengguna',
                  prefixIcon: Icon(Icons.person),
                ),
              ),
              const SizedBox(height: 20),
            ],

            if (isPost || isPut) ...[
              const Text('Email', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Masukkan email pengguna',
                  prefixIcon: Icon(Icons.email),
                ),
              ),
              const SizedBox(height: 20),
            ],

            // Info box
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.07),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                isGet
                    ? 'GET: Mengambil data User berdasarkan ID.'
                    : isPost
                    ? 'POST: Menambahkan User baru dengan ID NIM ($nimUserId).'
                    : isPut
                    ? 'PUT: Memperbarui nama dan email User.'
                    : isPatch
                    ? 'PATCH: Menambahkan teks " - Flutter Developer" pada nama User.'
                    : 'DELETE: Menghapus User berdasarkan ID.',
                style: const TextStyle(fontSize: 13),
              ),
            ),
            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: isLoading ? null : sendRequest,
                icon: isLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.send),
                label: Text(isLoading ? 'Memproses...' : 'Kirim Request'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 30),

            if (result != null || errorMessage != null) ...[
              const Text(
                'Response Result',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: errorMessage != null
                      ? Colors.red.withOpacity(0.07)
                      : Colors.green.withOpacity(0.07),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: errorMessage != null ? Colors.red : Colors.green,
                  ),
                ),
                child: SelectableText(
                  errorMessage != null
                      ? errorMessage!
                      : const JsonEncoder.withIndent('  ').convert(result),
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ============================================================
// ADMIN LIST SCREEN
// ============================================================

class AdminListScreen extends StatefulWidget {
  const AdminListScreen({super.key});

  @override
  State<AdminListScreen> createState() => _AdminListScreenState();
}

class _AdminListScreenState extends State<AdminListScreen> {
  late Future<List<Admin>> futureAdmins;

  @override
  void initState() {
    super.initState();
    futureAdmins = AdminService.getAdmins();
  }

  void _refresh() {
    setState(() {
      futureAdmins = AdminService.getAdmins();
    });
  }

  Future<void> _deleteAdmin(int id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Admin?'),
        content: Text('Yakin ingin menghapus Admin dengan ID $id?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final success = await AdminService.deleteAdmin(id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              success
                  ? 'Admin ID $id berhasil dihapus'
                  : 'Gagal menghapus Admin ID $id',
            ),
            backgroundColor: success ? Colors.green : Colors.red,
          ),
        );
        if (success) _refresh();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AdminApiTesterScreen()),
          ).then((_) => _refresh());
        },
        icon: const Icon(Icons.manage_accounts),
        label: const Text('Test API Admin'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<List<Admin>>(
        future: futureAdmins,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, color: Colors.red, size: 48),
                  const SizedBox(height: 12),
                  Text('Error: ${snapshot.error}'),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: _refresh,
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            );
          }

          final admins = snapshot.data ?? [];
          if (admins.isEmpty) {
            return const Center(child: Text('Tidak ada data admin.'));
          }

          return RefreshIndicator(
            onRefresh: () async => _refresh(),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: admins.length,
              itemBuilder: (context, index) {
                final admin = admins[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.deepPurple.shade100,
                      child: Text(
                        admin.name.isNotEmpty ? admin.name[0] : '?',
                        style: const TextStyle(
                          color: Colors.deepPurple,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    title: Text(
                      admin.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(admin.email),
                        Text(
                          'Dept: ${admin.department}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.info_outline,
                              color: Colors.deepPurple),
                          tooltip: 'Detail',
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    AdminDetailScreen(adminId: admin.id),
                              ),
                            );
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          tooltip: 'Hapus',
                          onPressed: () => _deleteAdmin(admin.id),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

// ============================================================
// ADMIN DETAIL SCREEN
// ============================================================

class AdminDetailScreen extends StatefulWidget {
  final int adminId;
  const AdminDetailScreen({super.key, required this.adminId});

  @override
  State<AdminDetailScreen> createState() => _AdminDetailScreenState();
}

class _AdminDetailScreenState extends State<AdminDetailScreen> {
  late Future<Admin> futureAdmin;

  @override
  void initState() {
    super.initState();
    futureAdmin = AdminService.getAdmin(widget.adminId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Admin'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<Admin>(
        future: futureAdmin,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final admin = snapshot.data!;

          return Padding(
            padding: const EdgeInsets.all(20),
            child: Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Center(
                      child: CircleAvatar(
                        radius: 36,
                        backgroundColor: Colors.deepPurple.shade100,
                        child: Text(
                          admin.name.isNotEmpty ? admin.name[0] : '?',
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.deepPurple,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    _detailRow(Icons.badge, 'ID', admin.id.toString()),
                    const Divider(),
                    _detailRow(Icons.person, 'Nama', admin.name),
                    const Divider(),
                    _detailRow(Icons.email, 'Email', admin.email),
                    const Divider(),
                    _detailRow(
                        Icons.business, 'Departemen', admin.department),
                    const SizedBox(height: 20),
                    const Text(
                      'Raw JSON Response:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: SelectableText(
                        const JsonEncoder.withIndent('  ')
                            .convert(admin.toJson()),
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.deepPurple),
          const SizedBox(width: 10),
          Text(
            '$label: ',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}

// ============================================================
// ADMIN API TESTER SCREEN (GET all, GET by ID, DELETE)
// ============================================================

class AdminApiTesterScreen extends StatefulWidget {
  const AdminApiTesterScreen({super.key});

  @override
  State<AdminApiTesterScreen> createState() => _AdminApiTesterScreenState();
}

class _AdminApiTesterScreenState extends State<AdminApiTesterScreen> {
  String selectedMethod = 'GET_ALL';

  final idController = TextEditingController();
  bool isLoading = false;
  dynamic result;
  String? errorMessage;

  @override
  void dispose() {
    idController.dispose();
    super.dispose();
  }

  Future<void> sendRequest() async {
    final id = int.tryParse(idController.text);

    if (selectedMethod != 'GET_ALL' && id == null) {
      _showMessage('Masukkan ID admin yang valid');
      return;
    }

    setState(() {
      isLoading = true;
      result = null;
      errorMessage = null;
    });

    try {
      dynamic response;
      switch (selectedMethod) {
        case 'GET_ALL':
          final admins = await AdminService.getAdmins();
          response = admins.map((a) => a.toJson()).toList();
          break;
        case 'GET_BY_ID':
          final admin = await AdminService.getAdmin(id!);
          response = admin.toJson();
          break;
        case 'DELETE':
          final success = await AdminService.deleteAdmin(id!);
          response = {
            'success': success,
            'message': success
                ? 'Admin berhasil dihapus'
                : 'Gagal menghapus admin',
          };
          break;
      }
      setState(() => result = response);
    } catch (e) {
      setState(() => errorMessage = e.toString());
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final needsId = selectedMethod != 'GET_ALL';

    return Scaffold(
      appBar: AppBar(
        title: const Text('API Tester – Admin'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Info NIM
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.deepPurple.withOpacity(0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'NIM: 20240801194  •  N = 149\n'
                'ID Admin = 792 + 149 = 941',
                style: TextStyle(fontSize: 12, color: Colors.deepPurple),
              ),
            ),
            const SizedBox(height: 20),

            const Text(
              'Operasi Admin',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            DropdownButtonFormField<String>(
              value: selectedMethod,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.admin_panel_settings),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'GET_ALL',
                  child: Text('GET – Ambil semua Admin'),
                ),
                DropdownMenuItem(
                  value: 'GET_BY_ID',
                  child: Text('GET by ID – Ambil satu Admin'),
                ),
                DropdownMenuItem(
                  value: 'DELETE',
                  child: Text('DELETE – Hapus Admin berdasarkan ID'),
                ),
              ],
              onChanged: (v) {
                setState(() {
                  selectedMethod = v!;
                  result = null;
                  errorMessage = null;
                });
              },
            ),
            const SizedBox(height: 20),

            if (needsId) ...[
              const Text(
                'Admin ID',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: idController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  border: const OutlineInputBorder(),
                  hintText: 'Contoh: ${AdminService.adminId}',
                  prefixIcon: const Icon(Icons.numbers),
                ),
              ),
              const SizedBox(height: 20),
            ],

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.purple.withOpacity(0.07),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                selectedMethod == 'GET_ALL'
                    ? 'getAdmins(): Mengambil seluruh data Admin.'
                    : selectedMethod == 'GET_BY_ID'
                    ? 'getAdmin(id): Mengambil satu Admin berdasarkan ID.'
                    : 'deleteAdmin(id): Menghapus Admin berdasarkan ID.',
                style: const TextStyle(fontSize: 13),
              ),
            ),
            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: isLoading ? null : sendRequest,
                icon: isLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.send),
                label: Text(isLoading ? 'Memproses...' : 'Kirim Request'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 30),

            if (result != null || errorMessage != null) ...[
              const Text(
                'Response Result',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: errorMessage != null
                      ? Colors.red.withOpacity(0.07)
                      : Colors.green.withOpacity(0.07),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: errorMessage != null ? Colors.red : Colors.green,
                  ),
                ),
                child: SelectableText(
                  errorMessage != null
                      ? errorMessage!
                      : const JsonEncoder.withIndent('  ').convert(result),
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
