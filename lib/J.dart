// lib/main.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const MyApp());
}

/// Simple wrapper around SharedPreferences to keep code tidy and testable.
class StorageService {
  StorageService._();

  /// Save string
  static Future<bool> setString(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.setString(key, value);
  }

  /// Get string with default fallback
  static Future<String?> getString(String key, {String? fallback}) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(key) ?? fallback;
  }

  /// Save bool
  static Future<bool> setBool(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.setBool(key, value);
  }

  /// Get bool with default fallback
  static Future<bool> getBool(String key, {bool fallback = false}) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(key) ?? fallback;
  }

  /// Save int
  static Future<bool> setInt(String key, int value) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.setInt(key, value);
  }

  /// Get int with default fallback
  static Future<int> getInt(String key, {int fallback = 0}) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(key) ?? fallback;
  }

  /// Save double
  static Future<bool> setDouble(String key, double value) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.setDouble(key, value);
  }

  /// Get double with default fallback
  static Future<double> getDouble(String key, {double fallback = 0.0}) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(key) ?? fallback;
  }

  /// Save string list
  static Future<bool> setStringList(String key, List<String> value) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.setStringList(key, value);
  }

  /// Get string list with fallback
  static Future<List<String>> getStringList(String key,
      {List<String> fallback = const []}) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(key) ?? fallback;
  }

  /// Remove single key
  static Future<bool> remove(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.remove(key);
  }

  /// Clear all keys
  static Future<bool> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.clear();
  }

  /// Helper: return map of commonly used keys for debugging or display
  static Future<Map<String, Object?>> getDebugValues() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'username': prefs.getString('username'),
      'is_logged_in': prefs.getBool('is_logged_in'),
      'launch_count': prefs.getInt('launch_count'),
      'last_score': prefs.getDouble('last_score'),
      'favorites': prefs.getStringList('favorites'),
    };
  }
}

/// Demo app UI that exercises the StorageService.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SharedPreferences Demo',
      theme: ThemeData(primarySwatch: Colors.indigo),
      home: const PrefsDemoPage(),
    );
  }
}

class PrefsDemoPage extends StatefulWidget {
  const PrefsDemoPage({super.key});

  @override
  State<PrefsDemoPage> createState() => _PrefsDemoPageState();
}

class _PrefsDemoPageState extends State<PrefsDemoPage> {
  final TextEditingController _usernameCtrl = TextEditingController();
  final TextEditingController _doubleCtrl = TextEditingController();
  final TextEditingController _newFavoriteCtrl = TextEditingController();

  bool _isLoggedIn = false;
  int _launchCount = 0;
  double _lastScore = 0.0;
  List<String> _favorites = [];

  // keys used in StorageService/getDebugValues
  static const _kUsername = 'username';
  static const _kIsLoggedIn = 'is_logged_in';
  static const _kLaunchCount = 'launch_count';
  static const _kLastScore = 'last_score';
  static const _kFavorites = 'favorites';

  // for UI feedback while loading
  bool _loading = true;
  Map<String, Object?> _debug = {};

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    setState(() => _loading = true);

    final username = await StorageService.getString(_kUsername);
    final isLoggedIn =
        await StorageService.getBool(_kIsLoggedIn, fallback: false);
    final launchCount = await StorageService.getInt(_kLaunchCount, fallback: 0);
    final lastScore =
        await StorageService.getDouble(_kLastScore, fallback: 0.0);
    final favorites =
        await StorageService.getStringList(_kFavorites, fallback: []);

    _usernameCtrl.text = username ?? '';
    _isLoggedIn = isLoggedIn;
    _launchCount = launchCount;
    _lastScore = lastScore;
    _favorites = List.from(favorites);

    _debug = await StorageService.getDebugValues();

    setState(() => _loading = false);
  }

  Future<void> _saveUsername() async {
    await StorageService.setString(_kUsername, _usernameCtrl.text);
    await _loadAll();
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Username disimpan')));
  }

  Future<void> _toggleLogin(bool val) async {
    await StorageService.setBool(_kIsLoggedIn, val);
    await _loadAll();
  }

  Future<void> _incrementLaunch() async {
    _launchCount += 1;
    await StorageService.setInt(_kLaunchCount, _launchCount);
    await _loadAll();
  }

  Future<void> _saveDouble() async {
    final parsed = double.tryParse(_doubleCtrl.text);
    if (parsed == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Masukkan angka valid untuk last score')));
      return;
    }
    await StorageService.setDouble(_kLastScore, parsed);
    await _loadAll();
  }

  Future<void> _addFavorite() async {
    final text = _newFavoriteCtrl.text.trim();
    if (text.isEmpty) return;
    _favorites.add(text);
    await StorageService.setStringList(_kFavorites, _favorites);
    _newFavoriteCtrl.clear();
    await _loadAll();
  }

  Future<void> _removeFavoriteAt(int index) async {
    if (index < 0 || index >= _favorites.length) return;
    _favorites.removeAt(index);
    await StorageService.setStringList(_kFavorites, _favorites);
    await _loadAll();
  }

  Future<void> _removeKey(String key) async {
    await StorageService.remove(key);
    await _loadAll();
  }

  Future<void> _clearAll() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Konfirmasi'),
        content: const Text('Hapus semua data SharedPreferences?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Batal')),
          TextButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Hapus')),
        ],
      ),
    );
    if (confirmed != true) return;
    await StorageService.clearAll();
    await _loadAll();
  }

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _doubleCtrl.dispose();
    _newFavoriteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // UI: simple, explanatory, and interactive
    return Scaffold(
      appBar: AppBar(
        title: const Text('SharedPreferences Demo'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
            onPressed: _loadAll,
          ),
          IconButton(
            tooltip: 'Clear all',
            icon: const Icon(Icons.delete_forever),
            onPressed: _clearAll,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('Contoh menyimpan dan membaca SharedPreferences',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 12),

                    // Username field
                    TextField(
                      controller: _usernameCtrl,
                      decoration: const InputDecoration(
                          labelText: 'Username', hintText: 'contoh: budi123'),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        ElevatedButton(
                            onPressed: _saveUsername,
                            child: const Text('Simpan Username')),
                        const SizedBox(width: 8),
                        OutlinedButton(
                          onPressed: () => _removeKey(_kUsername),
                          child: const Text('Hapus Username'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Login switch
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Status Login'),
                        Switch(
                          value: _isLoggedIn,
                          onChanged: (v) => _toggleLogin(v),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Launch counter
                    Row(
                      children: [
                        ElevatedButton(
                            onPressed: _incrementLaunch,
                            child: const Text('Naikkan Launch Count')),
                        const SizedBox(width: 12),
                        Text('Launch count: $_launchCount'),
                        const SizedBox(width: 12),
                        OutlinedButton(
                            onPressed: () => _removeKey(_kLaunchCount),
                            child: const Text('Reset count')),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Double (last score)
                    TextField(
                      controller: _doubleCtrl,
                      decoration: const InputDecoration(
                          labelText: 'Last score (double)',
                          hintText: 'e.g. 12.5'),
                      keyboardType:
                          TextInputType.numberWithOptions(decimal: true),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        ElevatedButton(
                            onPressed: _saveDouble,
                            child: const Text('Simpan Last Score')),
                        const SizedBox(width: 8),
                        OutlinedButton(
                            onPressed: () => _removeKey(_kLastScore),
                            child: const Text('Hapus Last Score')),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Favorites list
                    const Text('Favorites (StringList)'),
                    Wrap(
                      spacing: 8,
                      children: _favorites.isEmpty
                          ? [const Chip(label: Text('Kosong'))]
                          : List<Widget>.generate(_favorites.length, (i) {
                              return Chip(
                                label: Text(_favorites[i]),
                                onDeleted: () => _removeFavoriteAt(i),
                              );
                            }),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                            child: TextField(
                                controller: _newFavoriteCtrl,
                                decoration: const InputDecoration(
                                    hintText: 'Tambah favorite'))),
                        const SizedBox(width: 8),
                        ElevatedButton(
                            onPressed: _addFavorite,
                            child: const Text('Tambah')),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Debug view of stored keys
                    Card(
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Debug Stored Values',
                                style: TextStyle(fontWeight: FontWeight.bold)),
                            const SizedBox(height: 8),
                            ..._debug.entries.map((e) {
                              return Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 4),
                                child: Row(
                                  children: [
                                    SizedBox(
                                        width: 140,
                                        child: Text('${e.key}:',
                                            style: const TextStyle(
                                                fontWeight: FontWeight.w600))),
                                    Expanded(child: Text('${e.value}')),
                                    IconButton(
                                      icon: const Icon(Icons.close),
                                      tooltip: 'Remove ${e.key}',
                                      onPressed: () => _removeKey(e.key),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    const Text('Notes',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    const Text(
                        '- SharedPreferences cocok untuk data kecil seperti flag, setting, last-used values.'),
                    const Text(
                        '- Jangan simpan data sensitif seperti password atau PIN disini. Gunakan flutter_secure_storage untuk itu.'),
                    const Text(
                        '- I/O SharedPreferences bersifat async, jadi selalu await saat membaca/menulis.'),
                    const SizedBox(height: 50),
                  ],
                ),
              ),
            ),
    );
  }
}