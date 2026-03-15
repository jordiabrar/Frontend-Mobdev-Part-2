// lib/main.dart
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive for Flutter
  await Hive.initFlutter();

  // Register manual adapter for User
  Hive.registerAdapter(UserAdapter());

  // Open main users box (contains User objects)
  await Hive.openBox<User>('usersBox');

  // Open messages lazy box (simulate big dataset)
  await Hive.openLazyBox<String>('messagesLazyBox');

  runApp(const MyApp());
}

/// Example data class that we will persist in Hive.
/// We implement a manual TypeAdapter (no build_runner).
class User {
  final String id;
  final String name;
  final int age;
  final String email;

  User({
    required this.id,
    required this.name,
    required this.age,
    required this.email,
  });

  @override
  String toString() => 'User(id: $id, name: $name, age: $age, email: $email)';
}

/// Manual TypeAdapter for User.
/// typeId must be unique across your app. Use small ints (0,1,2...)
class UserAdapter extends TypeAdapter<User> {
  @override
  final int typeId = 0;

  @override
  User read(BinaryReader reader) {
    // read in same order as written
    final id = reader.readString();
    final name = reader.readString();
    final age = reader.readInt();
    final email = reader.readString();
    return User(id: id, name: name, age: age, email: email);
  }

  @override
  void write(BinaryWriter writer, User obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.name);
    writer.writeInt(obj.age);
    writer.writeString(obj.email);
  }
}

/// Repository pattern for Hive operations on User objects.
/// Keeps UI separate from data layer and makes testing easier.
class HiveUserRepository {
  final String boxName = 'usersBox';

  Box<User> get _box => Hive.box<User>(boxName);

  Future<void> saveUser(User user) async {
    // Use user's id as key for easy CRUD
    await _box.put(user.id, user);
  }

  List<User> getAllUsers() {
    return _box.values.toList();
  }

  User? getUser(String id) {
    return _box.get(id);
  }

  Future<void> deleteUser(String id) async {
    await _box.delete(id);
  }

  Future<void> clearAll() async {
    await _box.clear();
  }

  Future<void> compactBox() async {
    // Hive supports compaction; API availability depends on Hive version.
    // This will attempt to compact the box to reclaim space.
    try {
      await _box.compact();
    } catch (e) {
      // If compact not available in the Hive version, just ignore or log.
      debugPrint('Box.compact() failed or unsupported: $e');
    }
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hive Demo (single file)',
      theme: ThemeData(primarySwatch: Colors.teal),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final HiveUserRepository repo = HiveUserRepository();

  // controllers for add user form
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _ageCtrl = TextEditingController();
  final TextEditingController _emailCtrl = TextEditingController();

  // lazy box reference
  late LazyBox<String> _messagesBox;

  // secure box key example (not persisted securely in this demo)
  // In real apps, persist the encryption key securely (flutter_secure_storage).
  Uint8List? _encryptionKey;
  Box<dynamic>? _secureBox;

  @override
  void initState() {
    super.initState();
    // get lazy box
    _messagesBox = Hive.lazyBox<String>('messagesLazyBox');

    // Pre-fill with some data if empty
    _ensureSampleData();
  }

  Future<void> _ensureSampleData() async {
    final box = Hive.box<User>('usersBox');
    if (box.isEmpty) {
      // add some sample users
      final samples = List.generate(3, (i) {
        final id = 'u${i + 1}';
        return User(
            id: id,
            name: 'User $id',
            age: 20 + i,
            email: 'user${i + 1}@example.com');
      });
      for (var u in samples) {
        await box.put(u.id, u);
      }
      setState(() {});
    }

    // populate lazy box with many messages if empty
    if (await _messagesBox.length == 0) {
      // Simulate large dataset - add 200 entries
      for (int i = 0; i < 200; i++) {
        await _messagesBox.add('Message number ${i + 1}');
      }
    }
  }

  Future<void> _addUser() async {
    final name = _nameCtrl.text.trim();
    final age = int.tryParse(_ageCtrl.text.trim()) ?? 0;
    final email = _emailCtrl.text.trim();

    if (name.isEmpty || age <= 0 || email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Isi semua field dengan benar')));
      return;
    }

    final id = 'u${DateTime.now().millisecondsSinceEpoch}';
    final user = User(id: id, name: name, age: age, email: email);

    await repo.saveUser(user);

    _nameCtrl.clear();
    _ageCtrl.clear();
    _emailCtrl.clear();

    setState(() {});
  }

  Future<void> _deleteUser(String id) async {
    await repo.deleteUser(id);
    setState(() {});
  }

  Future<void> _clearUsers() async {
    await repo.clearAll();
    setState(() {});
  }

  Future<void> _compactUsersBox() async {
    await repo.compactBox();
    ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Attempted box compaction (see logs)')));
  }

  // LazyBox demo: fetch one item by index
  Future<void> _showMessageAt(int index) async {
    try {
      final msg = await _messagesBox.get(index);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Message[$index]: $msg')));
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error reading lazy box: $e')));
    }
  }

  // encryption demo: open encrypted box with generated key
  Future<void> _openEncryptedBox() async {
    if (_secureBox != null && _secureBox!.isOpen) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Secure box already open')));
      return;
    }

    // Generate key - in production, generate once and store securely, do not hardcode.
    final key = Hive.generateSecureKey(); // 32 bytes
    _encryptionKey = Uint8List.fromList(key);

    try {
      // open box with encryption cipher
      _secureBox = await Hive.openBox('secureBox',
          encryptionCipher: HiveAesCipher(_encryptionKey!));
      // Put some demo value
      await _secureBox!.put('secret', 'This is top secret data (encrypted)');
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Secure box opened (demo)')));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to open secure box: $e')));
    }
  }

  Future<void> _readSecureBox() async {
    if (_secureBox == null || !_secureBox!.isOpen) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Secure box not opened')));
      return;
    }
    final v = _secureBox!.get('secret');
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('secureBox.secret: $v')));
  }

  Future<void> _closeSecureBox() async {
    if (_secureBox != null && _secureBox!.isOpen) {
      await _secureBox!.close();
      _secureBox = null;
      _encryptionKey = null;
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Secure box closed (demo)')));
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Secure box not open')));
    }
  }

  // Add many items to lazy box to simulate big dataset
  Future<void> _appendManyMessages(int count) async {
    for (int i = 0; i < count; i++) {
      await _messagesBox.add(
          'Appended message ${DateTime.now().toIso8601String()} - ${Random().nextInt(9999)}');
    }
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Appended $count messages to lazy box')));
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _ageCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final users = repo.getAllUsers();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hive Demo'),
        actions: [
          IconButton(
            tooltip: 'Reload state',
            icon: const Icon(Icons.refresh),
            onPressed: () => setState(() {}),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Users (stored as User objects)',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),

              // list users
              if (users.isEmpty)
                const Text('No users yet')
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: users.length,
                  itemBuilder: (context, idx) {
                    final u = users[idx];
                    return Card(
                      child: ListTile(
                        title: Text(u.name),
                        subtitle: Text('${u.email}  •  age ${u.age}'),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _deleteUser(u.id),
                        ),
                      ),
                    );
                  },
                ),
              const SizedBox(height: 12),

              // add user form
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      const Text('Add new user',
                          style: TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _nameCtrl,
                        decoration: const InputDecoration(labelText: 'Name'),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _ageCtrl,
                        decoration: const InputDecoration(
                            labelText: 'Age', hintText: 'e.g. 25'),
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _emailCtrl,
                        decoration: const InputDecoration(labelText: 'Email'),
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          ElevatedButton(
                              onPressed: _addUser, child: const Text('Save')),
                          const SizedBox(width: 8),
                          OutlinedButton(
                              onPressed: _clearUsers,
                              child: const Text('Clear all users')),
                          const SizedBox(width: 8),
                          OutlinedButton(
                              onPressed: _compactUsersBox,
                              child: const Text('Compact box')),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Lazy box demo
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('LazyBox demo (messagesLazyBox)',
                          style: TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      FutureBuilder<int>(
                        future: Future.value(_messagesBox.length),
                        builder: (context, snap) {
                          final len = snap.data ?? 0;
                          return Text('Messages count: $len');
                        },
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [
                          ElevatedButton(
                              onPressed: () async {
                                // show a random message by index
                                final len = await _messagesBox.length;
                                if (len == 0) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                          content: Text('No messages')));
                                  return;
                                }
                                final idx = Random().nextInt(len);
                                await _showMessageAt(idx);
                              },
                              child: const Text('Show random message')),
                          OutlinedButton(
                              onPressed: () async {
                                await _appendManyMessages(20);
                                setState(() {});
                              },
                              child: const Text('Append 20 messages')),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Secure box demo
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Encrypted box demo (secureBox)',
                          style: TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      Text(
                          'Secure box open: ${_secureBox != null && _secureBox!.isOpen}'),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [
                          ElevatedButton(
                              onPressed: _openEncryptedBox,
                              child: const Text('Open secure box')),
                          OutlinedButton(
                              onPressed: _readSecureBox,
                              child: const Text('Read secret')),
                          OutlinedButton(
                              onPressed: _closeSecureBox,
                              child: const Text('Close secure box')),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Note: The encryption key in this demo is generated at runtime and not stored securely. '
                        'In production, store the key securely (flutter_secure_storage or platform keystore).',
                        style: TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // footer: hints
              Card(
                color: Colors.grey.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text('Hints',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      SizedBox(height: 6),
                      Text(
                          '- Use LazyBox for very large datasets to avoid loading everything into memory.'),
                      Text(
                          '- Use Encrypted box for sensitive data, and store key securely.'),
                      Text(
                          '- Use TypeAdapter for custom objects. You can also annotate and generate adapters using build_runner.'),
                      Text(
                          '- Box compaction reclaims disk space; call box.compact() when needed or set auto-compact policies.'),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 60),
            ],
          ),
        ),
      ),
    );
  }
}
